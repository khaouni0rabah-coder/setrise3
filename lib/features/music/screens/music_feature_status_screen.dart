import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Honest, polished state for Music capabilities that need a server or a
/// provider. It deliberately offers no fake start/create action.
class MusicFeatureStatusScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String requirement;

  const MusicFeatureStatusScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.requirement,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MusicColors.bg,
      appBar: AppBar(
        backgroundColor: MusicColors.bg,
        foregroundColor: MusicColors.text,
        title: Text(title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MusicColors.accent.withOpacity(0.14),
                  border: Border.all(color: MusicColors.accent.withOpacity(0.35)),
                ),
                child: Icon(icon, color: MusicColors.accent, size: 48),
              ),
              const SizedBox(height: 24),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MusicColors.text,
                      fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text(description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MusicColors.text2,
                      height: 1.6, fontSize: 14)),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: MusicColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MusicColors.border),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.info_outline, color: MusicColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Flexible(child: Text(requirement,
                      style: const TextStyle(color: MusicColors.text2, fontSize: 12))),
                ]),
              ),
              const SizedBox(height: 12),
              const Text('الميزة غير متصلة حالياً',
                  style: TextStyle(color: MusicColors.text2, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
