import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shop/models/product_model.dart';

/// بطاقة منتج مثبّتة في البث: الضغط عليها يأخذ المشاهد لمتجر صاحب البث.
class LiveProductPin extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onOpenStore;
  final VoidCallback? onClose;

  const LiveProductPin({
    super.key,
    required this.product,
    required this.onOpenStore,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.bottomStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onOpenStore();
            },
            child: SizedBox(
              width: 228,
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    color: const Color(0xFF171719),
                    alignment: Alignment.center,
                    child: const Text('🛍️',
                        style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'يبيع الآن في البث',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${product.price.toStringAsFixed(0)} • متجر صاحب البث',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      tooltip: 'إخفاء المنتج',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close,
                          color: Colors.black54, size: 18),
                      onPressed: onClose,
                    )
                  else
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 8),
                      child: Icon(Icons.chevron_left, color: Colors.black54),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
