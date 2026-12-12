import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PriceAlertScreen extends StatefulWidget {
  final double currentPrice;
  const PriceAlertScreen({super.key, required this.currentPrice});

  @override
  State<PriceAlertScreen> createState() => _PriceAlertScreenState();
}

class _PriceAlertScreenState extends State<PriceAlertScreen> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.text = (widget.currentPrice * 0.8).toStringAsFixed(0);
  }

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
              Text('السعر الحالي: \$${widget.currentPrice}', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18)),
              const SizedBox(height: 12),
              TextField(
                controller: _ctrl,
                keyboardType: TextInputType.number,
                style: TextStyle(color: context.shopColors.textPrimary),
                decoration: InputDecoration(labelText: 'السعر المطلوب', labelStyle: TextStyle(color: context.shopColors.textSecondary), filled: true, fillColor: context.shopColors.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () { Navigator.pop(context); },
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تفعيل التنبيه', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('تنبيه السعر', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
