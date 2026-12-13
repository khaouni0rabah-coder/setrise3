import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class ReturnOrderScreen extends StatefulWidget {
  const ReturnOrderScreen({super.key});

  @override
  State<ReturnOrderScreen> createState() => _ReturnOrderScreenState();
}

class _ReturnOrderScreenState extends State<ReturnOrderScreen> {
  String _reason = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              Text('سبب الإرجاع', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              _buildReason('تالف'),
              _buildReason('خاطئ'),
              _buildReason('غير مرغوب'),
              const Spacer(),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'return order screen'),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تقديم طلب الإرجاع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReason(String r) => GestureDetector(
    onTap: () => setState(() => _reason = r),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _reason == r ? context.shopColors.brandViolet.withOpacity(0.1) : context.shopColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _reason == r ? context.shopColors.brandViolet : context.shopColors.divider),
      ),
      child: Text(r, style: TextStyle(color: _reason == r ? context.shopColors.brandViolet : context.shopColors.textPrimary)),
    ),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('طلب إرجاع', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
