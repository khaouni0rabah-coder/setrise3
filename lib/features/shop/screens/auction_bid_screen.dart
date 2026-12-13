import 'package:flutter/material.dart';
import '../../../core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../models/auction_model.dart';

class AuctionBidScreen extends StatefulWidget {
  final AuctionModel auction;
  const AuctionBidScreen({super.key, required this.auction});

  @override
  State<AuctionBidScreen> createState() => _AuctionBidScreenState();
}

class _AuctionBidScreenState extends State<AuctionBidScreen> {
  final TextEditingController _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = (widget.auction.currentBid + 5).toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _placeBid() {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || !amount.isFinite || amount <= widget.auction.currentBid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغاً صحيحاً أعلى من السعر الحالي.')),
      );
      return;
    }
    FeatureNotice.unavailable(context, 'المزايدة');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shopColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(children: [
                IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                ),
                const SizedBox(width: 8),
                Text('المزايدة', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.warning.withOpacity(0.45)),
                ),
                child: Text(
                  'مزاد تجريبي للعرض فقط. لا يتم قبول عروض أو تحديث أسعار حقيقية حالياً.',
                  style: TextStyle(color: colors.textSecondary, height: 1.4),
                ),
              ),
              const SizedBox(height: 18),
              Text(widget.auction.productName, style: TextStyle(color: colors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text('السعر الحالي: \$${widget.auction.currentBid}', style: TextStyle(color: colors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: colors.textPrimary, fontSize: 22),
                decoration: InputDecoration(
                  labelText: 'قيمة المزايدة',
                  labelStyle: TextStyle(color: colors.textSecondary),
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _placeBid,
                  child: const Text('المزايدة غير متاحة حالياً'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
