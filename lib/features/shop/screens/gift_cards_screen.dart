import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class GiftCardsScreen extends StatefulWidget {
  const GiftCardsScreen({super.key});

  @override
  State<GiftCardsScreen> createState() => _GiftCardsScreenState();
}

class _GiftCardsScreenState extends State<GiftCardsScreen> {
  final _emailCtrl = TextEditingController();
  int _amount = 50;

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
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                childAspectRatio: 2,
                children: [50, 100, 200, 500].map((v) => GestureDetector(
                  onTap: () => setState(() => _amount = v),
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _amount == v ? context.shopColors.brandViolet : context.shopColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _amount == v ? context.shopColors.brandViolet : context.shopColors.divider),
                    ),
                    child: Center(child: Text('\$$v', style: TextStyle(color: _amount == v ? context.shopColors.onBrandViolet : context.shopColors.textPrimary, fontWeight: FontWeight.w800))),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailCtrl,
                style: TextStyle(color: context.shopColors.textPrimary),
                decoration: InputDecoration(hintText: 'بريد المستلم', hintStyle: TextStyle(color: context.shopColors.textSecondary.withOpacity(0.5)), filled: true, fillColor: context.shopColors.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'gift cards screen'),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('شراء وإرسال', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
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
    Text('بطاقات الهدايا', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
