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
                backgroundColor: Colors.black,
                body: SafeArea(
                  child: Column(
                    children: [
                      _buildTopBar(context, license, export),
                      const Expanded(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'اضغط للتسجيل، أو اختر من المعرض',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TencentExportProgress(
                          state: export,
                          onCancel: () => unawaited(_ugsv.cancelExport()),
                          onRetry: () => unawaited(_ugsv.retryExport()),
                          onDismiss: _ugsv.reset,
                        ),
                      ),
                      _buildBottomBar(canOpen),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    TencentLicenseState license,
    TencentExportState export,
  ) {
    final failed = license.status == TencentLicenseStatus.failed;
    final checking = !license.isReady && !failed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: export.isExporting ? null : () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 4),
          if (checking)
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
                ),
                SizedBox(width: 8),
                Text('Activating license…', style: TextStyle(color: Colors.white70)),
              ],
            ),
          if (failed)
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${license.message ?? 'License activation failed'} (${license.code})',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: () => unawaited(_license.ensureActivated()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool canOpen) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SideButton(
            icon: Icons.photo_library_rounded,
            label: 'المعرض',
            onTap: canOpen ? () => _open(TencentEntry.select) : null,
          ),
          _RecordButton(
            onTap: canOpen ? () => _open(TencentEntry.record) : null,
          ),
          _SideButton(
            icon: Icons.drafts_rounded,
            label: 'المسودات',
            onTap: canOpen ? () => _open(TencentEntry.drafts) : null,
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 76,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white38, width: 1.5),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFE2C55),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'تسجيل',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
