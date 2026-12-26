import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_viewers.dart';

/// قائمة انتظار المايك: طلبات انضمام مرتبة، المضيف يقبل أو يرفض.
/// معاينة محلية حتى يتصل السيرفر.
Future<void> showMicQueueSheet(
  BuildContext context, {
  required Set<String> seatedIds,
  required ValueChanged<ViewerModel> onAccept,
}) async {
  final queue = mockViewers.where((v) => !seatedIds.contains(v.id)).toList();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF171719),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => StatefulBuilder(
      builder: (sheetContext, setSheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.queue_outlined, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'قائمة انتظار المايك',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${queue.length}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'الأول في القائمة يصعد أولاً عند القبول',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
              const SizedBox(height: 10),
              if (queue.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'لا توجد طلبات انضمام',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: queue.length,
                    itemBuilder: (_, i) {
                      final v = queue[i];
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(v.id),
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 240 + i * 50),
                        curve: Curves.easeOutCubic,
                        builder: (_, t, child) => Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 12 * (1 - t)),
                            child: child,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Stack(
                            children: [
                              CircleAvatar(child: Text(v.avatar)),
                              PositionedDirectional(
                                end: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          title: Text(
                            v.userName,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            v.isVip
                                ? 'VIP • يريد الصعود للمايك'
                                : 'يريد الصعود للمايك',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'رفض',
                                icon: const Icon(Icons.close,
                                    color: Colors.white54),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  setSheet(() => queue.removeAt(i));
                                },
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  onAccept(v);
                                  setSheet(() => queue.removeAt(i));
                                },
                                child: const Text('قبول'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'معاينة محلية، الطلبات الحقيقية تحتاج سيرفر',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
