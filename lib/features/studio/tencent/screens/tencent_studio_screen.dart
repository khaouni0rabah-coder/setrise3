import 'dart:async';

import 'package:flutter/material.dart';

import '../models/tencent_export_state.dart';
import '../services/tencent_license_service.dart';
import '../services/tencent_ugsv_service.dart';
import '../widgets/tencent_export_progress.dart';

/// Entry screen of the Tencent editor. Pops with a TencentMediaResult once the
/// user published a video and the export finished.
class TencentStudioScreen extends StatefulWidget {
  const TencentStudioScreen({super.key});

  @override
  State<TencentStudioScreen> createState() => _TencentStudioScreenState();
}

class _TencentStudioScreenState extends State<TencentStudioScreen> {
  final TencentLicenseService _license = TencentLicenseService.instance;
  final TencentUgsvService _ugsv = TencentUgsvService.instance;
  bool _returned = false;

  @override
  void initState() {
    super.initState();
    if (_ugsv.exportState.value.phase == TencentExportPhase.done) {
      _ugsv.reset();
    }
    _ugsv.exportState.addListener(_onExportChanged);
    unawaited(_license.ensureActivated());
  }

  @override
  void dispose() {
    _ugsv.exportState.removeListener(_onExportChanged);
    super.dispose();
  }

  void _onExportChanged() {
    final state = _ugsv.exportState.value;
    if (state.phase != TencentExportPhase.done || _returned) return;
    _returned = true;
    final result = state.result;
    _ugsv.reset();
    if (mounted && result != null) {
      Navigator.of(context).pop(result);
    }
  }

  Future<void> _open(TencentEntry entry) async {
    try {
      await _ugsv.open(entry);
    } on TencentUgsvException catch (e) {
      _showMessage(e.message);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TencentExportState>(
      valueListenable: _ugsv.exportState,
      builder: (context, export, _) {
        return ValueListenableBuilder<TencentLicenseState>(
          valueListenable: _license.state,
          builder: (context, license, _) {
            final canOpen = license.isReady && !export.isExporting;
            return PopScope(
              canPop: !export.isExporting,
              child: Scaffold(
                appBar: AppBar(title: const Text('Tencent Studio')),
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _LicenseCard(
                      state: license,
                      onRetry: () => unawaited(_license.ensureActivated()),
                    ),
                    const SizedBox(height: 20),
                    _EntryButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Pick media and edit',
                      onPressed: canOpen ? () => _open(TencentEntry.select) : null,
                    ),
                    const SizedBox(height: 12),
                    _EntryButton(
                      icon: Icons.videocam_rounded,
                      label: 'Record and edit',
                      onPressed: canOpen ? () => _open(TencentEntry.record) : null,
                    ),
                    const SizedBox(height: 12),
                    _EntryButton(
                      icon: Icons.drafts_rounded,
                      label: 'Drafts',
                      onPressed: canOpen ? () => _open(TencentEntry.drafts) : null,
                    ),
                    const SizedBox(height: 20),
                    TencentExportProgress(
                      state: export,
                      onCancel: () => unawaited(_ugsv.cancelExport()),
                      onRetry: () => unawaited(_ugsv.retryExport()),
                      onDismiss: _ugsv.reset,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _LicenseCard extends StatelessWidget {
  const _LicenseCard({required this.state, required this.onRetry});

  final TencentLicenseState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Widget leading;
    final String text;
    final bool canRetry = state.status == TencentLicenseStatus.failed;

    if (state.status == TencentLicenseStatus.ready) {
      leading = const Icon(Icons.check_circle_rounded);
      text = 'Tencent license active';
    } else if (canRetry) {
      leading = const Icon(Icons.error_outline_rounded);
      text = '${state.message ?? 'License activation failed'} (${state.code})';
    } else {
      leading = const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
      text = 'Activating Tencent license…';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
            if (canRetry)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _EntryButton extends StatelessWidget {
  const _EntryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
