import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveMapIntegrationScreen extends StatelessWidget {
  const LiveMapIntegrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LiveColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: LiveColors.surface, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LiveColors.border),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: LiveColors.accent, size: 48),
                      SizedBox(height: 12),
                      Text('الجزائر العاصمة', style: TextStyle(
                          color: LiveColors.text, fontSize: 18, fontWeight: FontWeight.w800)),
                      SizedBox(height: 6),
                      Text('36.7538, 3.0588', style: TextStyle(
                          color: LiveColors.text2, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: LiveColors.text)),
      const SizedBox(width: 12),
      const Text('خريطة البثوث', style: TextStyle(color: LiveColors.text, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
