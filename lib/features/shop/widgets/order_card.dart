import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../models/order_model.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(order.productName, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
              Text('\$${order.amount} • ${order.status.name}', style: TextStyle(color: context.shopColors.textSecondary)),
            ]),
          ),
          if (order.trackingNumber != null)
            GestureDetector(
              onTap: () => FeatureNotice.unavailable(context, 'order card'),
              child: Icon(Icons.local_shipping, color: context.shopColors.brandViolet),
            ),
        ],
      ),
    );
  }
}
