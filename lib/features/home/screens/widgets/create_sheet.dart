// lib/features/home/screens/widgets/create_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:creator_studio/core/theme/aurora.dart';

class CreateSheet extends StatelessWidget {
  const CreateSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          decoration: BoxDecoration(
            color: Colors.white24, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        const Text('Create', style: TextStyle(color: Colors.white, fontSize: 20,
          fontWeight: FontWeight.w900, fontFamily: 'Inter')),
        const SizedBox(height: 20),
        _item(context, Icons.videocam_rounded,  'Video',      'Post a short video',    AuroraColors.ofContext(context).error),
        _item(context, Icons.image_rounded,      'Photo',      'Share a photo',         AuroraColors.ofContext(context).secondary),
        _item(context, Icons.mic_rounded,        'Voice Rize', 'Start a voice post',    AuroraColors.ofContext(context).success),
        _item(context, Icons.live_tv_rounded,    'Go Live',    'Start a live stream',   AuroraColors.ofContext(context).warning),
      ]),
    );
  }

  Widget _item(BuildContext ctx, IconData icon, String title, String sub, Color color) {
    return GestureDetector(
      onTap: () { HapticFeedback.lightImpact(); Navigator.pop(ctx); },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.22))),
        child: Row(children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 14,
              fontWeight: FontWeight.w700, fontFamily: 'Inter')),
            Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12,
              fontFamily: 'Inter')),
          ])),
          Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5), size: 20),
        ]),
      ),
    );
  }
}
