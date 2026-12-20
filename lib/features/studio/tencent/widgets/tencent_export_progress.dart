import 'package:flutter/material.dart';

import '../models/tencent_export_state.dart';

/// Shows the export progress, or the export error with retry / close buttons.
/// Renders nothing while idle or done.
class TencentExportProgress extends StatelessWidget {
  const TencentExportProgress({
    super.key,
    required this.state,
    required this.onCancel,
    required this.onRetry,
    required this.onDismiss,
  });

  final TencentExportState state;
  final VoidCallback onCancel;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    if (state.phase == TencentExportPhase.exporting) {
      return _buildExporting(context);
    }
    if (state.phase == TencentExportPhase.failed) {
      return _buildFailed(context);
    }
    return const SizedBox.shrink();
  }

  Widget _buildExporting(BuildContext context) {
    final hasProgress = state.progress > 0;
    final percent = (state.progress * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hasProgress ? 'Exporting video… $percent%' : 'Exporting video…',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: hasProgress ? state.progress : null),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onCancel, child: const Text('Cancel')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailed(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export failed',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(state.errorMessage ?? 'Unknown error'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onDismiss, child: const Text('Close')),
                const SizedBox(width: 8),
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
