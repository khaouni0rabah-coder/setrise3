import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shop/data/mock_products.dart';
import '../../shop/widgets/product_card.dart';
import '../../user/screens/user_preview_sheet.dart';
import '../models/live_room_model.dart';
import '../theme/app_colors.dart';

/// متجر صاحب البث الخاص: منتجاته هو، لا متجر التطبيق العام.
/// المنتجات وهمية حالياً حتى يتصل السيرفر ومتجر البائع الحقيقي.
class HostStoreScreen extends StatefulWidget {
  final LiveRoomModel room;
  const HostStoreScreen({super.key, required this.room});

  @override
  State<HostStoreScreen> createState() => _HostStoreScreenState();
}

class _HostStoreScreenState extends State<HostStoreScreen> {
  bool _followingStore = false;

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    return Scaffold(
      backgroundColor: LiveColors.bg,
      appBar: AppBar(
        backgroundColor: LiveColors.bg,
        foregroundColor: Colors.white,
        title: Text('متجر ${room.hostName}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => showUserPreviewSheet(
                      context,
                      userId: room.hostId,
                      userName: room.hostName,
                      username: '@${room.hostName}',
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white12,
                      child: Text(room.hostAvatar,
                          style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.hostName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${mockProducts.length} منتج • يبيع في البث المباشر',
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          _followingStore ? Colors.white24 : Colors.white,
                      foregroundColor:
                          _followingStore ? Colors.white : Colors.black,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _followingStore = !_followingStore);
                    },
                    child: Text(_followingStore ? 'متابَع' : 'تابع المتجر'),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'منتجات تجريبية من متجر صاحب البث؛ الشراء والدفع غير متصلين بعد.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.75,
                ),
                itemCount: mockProducts.length,
                itemBuilder: (_, i) =>
                    ProductCard(product: mockProducts[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
