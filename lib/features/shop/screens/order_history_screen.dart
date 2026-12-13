// lib/features/shop/screens/order_history_screen.dart
//
// شاشة سجل الطلبات — تعرض طلبات المستخدم السابقة
//
// الإصلاحات:
//   - ربط القائمة بـ OrderController بدل mockOrders مباشرة
//   - استخدام StatefulWidget + استماع للتحديثات
//   - استدعاء loadOrders() في initState
//   - عرض مؤشر تحميل وحالة فارغة وخطأ

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/order_card.dart';
import '../controllers/order_controller.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _ctrl = OrderController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onChanged);
    _ctrl.loadOrders();
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'طلبات معاينة محلية؛ لا توجد طلبات مؤكدة أو مرتبطة ببوابة دفع.',
                  style: TextStyle(color: context.shopColors.textSecondary, fontSize: 11),
                ),
              ),
            ),
            if (_ctrl.isLoading)
              Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: context.shopColors.brandViolet),
                ),
              )
            else if (_ctrl.error != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_ctrl.error!,
                          style: TextStyle(color: context.shopColors.error),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => _ctrl.loadOrders(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: context.shopColors.brandViolet,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('إعادة المحاولة',
                              style: TextStyle(color: context.shopColors.onBrandViolet)),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_ctrl.orders.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long,
                          size: 64, color: context.shopColors.textSecondary),
                      SizedBox(height: 12),
                      Text('لا توجد طلبات بعد',
                          style: TextStyle(color: context.shopColors.textSecondary)),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  color: context.shopColors.brandViolet,
                  onRefresh: () => _ctrl.loadOrders(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _ctrl.orders.length,
                    itemBuilder: (_, i) => OrderCard(order: _ctrl.orders[i]),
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
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary),
            ),
            const SizedBox(width: 12),
            Text(
              'سجل الطلبات',
              style: TextStyle(
                color: context.shopColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            if (_ctrl.orders.isNotEmpty)
              Text(
                '${_ctrl.orders.length} طلب',
                style: TextStyle(color: context.shopColors.textSecondary, fontSize: 13),
              ),
          ],
        ),
      );
}
