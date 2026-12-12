import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../models/auction_model.dart';

class AuctionBidScreen extends StatefulWidget {
  final AuctionModel auction;
  const AuctionBidScreen({super.key, required this.auction});

  @override
  State<AuctionBidScreen> createState() => _AuctionBidScreenState();
}

class _AuctionBidScreenState extends State<AuctionBidScreen> {
  final _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = (widget.auction.currentBid + 5).toString();
  }

  void _placeBid() {
    HapticFeedback.mediumImpact();
    final amount = double.tryParse(_amountCtrl.text) ?? widget.auction.currentBid + 5;
    if (amount > widget.auction.currentBid) {
      setState(() {
        widget.auction.currentBid = amount;
        widget.auction.highestBidderId = 'me';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تمت المزايدة! السعر الجديد: \$$amount'), backgroundColor: context.shopColors.brandViolet),
      );
    }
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
              Text(widget.auction.productName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text('السعر الحالي: \$${widget.auction.currentBid}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24),
                decoration: InputDecoration(
                  labelText: 'قيمة المزايدة',
                  labelStyle: TextStyle(color: context.shopColors.textSecondary),
                  filled: true, fillColor: context.shopColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _placeBid,
                child: Container(
                  width: double.infinity, height: 56,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(16)),
                  child: Center(child: Text('تقديم المزايدة', style: TextStyle(color: context.shopColors.onBrandViolet, fontSize: 18, fontWeight: FontWeight.w800))),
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
    Text('المزايدة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
