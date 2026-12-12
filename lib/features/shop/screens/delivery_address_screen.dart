import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_delivery_addresses.dart';

class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  String _selected = 'add1';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: mockAddresses.length,
                itemBuilder: (_, i) {
                  final addr = mockAddresses[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selected = addr['id']!),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _selected == addr['id'] ? context.shopColors.brandViolet.withOpacity(0.1) : context.shopColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _selected == addr['id'] ? context.shopColors.brandViolet : context.shopColors.divider),
                      ),
                      child: Row(children: [
                        Icon(Icons.location_on, color: _selected == addr['id'] ? context.shopColors.brandViolet : context.shopColors.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(child: Text(addr['address']!, style: TextStyle(color: _selected == addr['id'] ? context.shopColors.brandViolet : context.shopColors.textPrimary))),
                        if (_selected == addr['id']) Icon(Icons.check_circle, color: context.shopColors.brandViolet),
                      ]),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تأكيد العنوان', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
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
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('عنوان التوصيل', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
