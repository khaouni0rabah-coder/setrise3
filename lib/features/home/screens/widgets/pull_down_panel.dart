// lib/features/home/screens/widgets/pull_down_panel.dart

import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

class PullDownPanel extends StatelessWidget {
  final List<String> labels;
  final int activeTab;
  final Function(int) onTabSelect;

  const PullDownPanel({
    super.key,
    required this.labels,
    required this.activeTab,
    required this.onTabSelect,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionDuration = reduceMotion ? Duration.zero : AuroraMotion.standard;

    return Container(
      color: Colors.black.withOpacity(0.92),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 44),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(labels.length, (i) {
                  final active = activeTab == i;
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: i < labels.length - 1 ? 10 : 0,
                    ),
                    child: Semantics(
                      button: true,
                      selected: active,
                      label: labels[i],
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onTabSelect(i),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: motionDuration,
                                  curve: AuroraMotion.standardCurve,
                                  style: TextStyle(
                                    color: active
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: active ? 16 : 15,
                                    fontWeight: active
                                        ? FontWeight.w800
                                        : FontWeight.w400,
                                    fontFamily: 'Inter',
                                    letterSpacing: 0.2,
                                  ),
                                  child: Text(labels[i]),
                                ),
                                const SizedBox(height: 3),
                                AnimatedContainer(
                                  duration: motionDuration,
                                  curve: AuroraMotion.standardCurve,
                                  height: 2,
                                  width: active ? 20 : 0,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 100), // مساحة الستوريات
            const SizedBox(height: 40),
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
