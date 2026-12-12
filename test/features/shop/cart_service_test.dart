import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/shop/models/product_model.dart';
import 'package:setrise/features/shop/services/cart_service.dart';
import 'package:setrise/features/shop/widgets/shop_product_image.dart';
import 'package:setrise/features/shop/widgets/product_card.dart';
import 'package:setrise/core/theme/app_theme.dart';
import 'package:setrise/core/theme/app_colors.dart' as aurora;
import 'package:setrise/features/shop/theme/app_colors.dart';

void main() {
  final cart = CartService();

  setUp(() => cart.clear());
  tearDown(() => cart.clear());

  ProductModel sampleProduct({String id = 'product-1'}) => ProductModel(
        id: id,
        name: 'Test product',
        description: 'Test description',
        price: 25,
        images: const [],
        category: 'Electronics',
        sellerId: 'seller-1',
        sellerName: 'Test seller',
        stock: 5,
      );

  test('CartService.addItem adds a product and updates the shared count', () {
    cart.addItem(sampleProduct());

    expect(cart.totalItems, 1);
    expect(cart.itemsList, hasLength(1));
    expect(cart.items.value, hasLength(1));
    expect(cart.itemsList.single.product.id, 'product-1');
  });

  test('CartService.addItem increments an existing product instead of duplicating it', () {
    final product = sampleProduct();
    cart.addItem(product);
    cart.addItem(product, quantity: 2);

    expect(cart.totalItems, 3);
    expect(cart.itemsList, hasLength(1));
    expect(cart.itemsList.single.quantity, 3);
  });



  testWidgets('shop color bridge follows Aurora Light and Dark themes', (tester) async {
    aurora.AuroraColorTokens? resolved;

    await tester.pumpWidget(
      MaterialApp(
        theme: AuroraTheme.light(),
        home: Builder(
          builder: (context) {
            resolved = context.shopColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(resolved!.background, aurora.AuroraColors.light.background);

    await tester.pumpWidget(
      MaterialApp(
        theme: AuroraTheme.dark(),
        home: Builder(
          builder: (context) {
            resolved = context.shopColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(resolved!.background, aurora.AuroraColors.dark.background);
  });

  testWidgets('ProductCard quick-add action writes to CartService', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AuroraTheme.dark(),
        home: Scaffold(
          body: SizedBox(
            width: 190,
            child: ProductCard(product: sampleProduct()),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.shopping_cart_rounded));
    await tester.pump();

    expect(cart.totalItems, 1);
    expect(cart.itemsList.single.product.id, 'product-1');
  });

  test('product image resolver recognizes bundled images and web URLs', () {
    expect(
      ShopProductImage.providerFor('assets/images/shop/smartphone.jpg'),
      isA<AssetImage>(),
    );
    expect(
      ShopProductImage.providerFor('https://cdn.example.test/item.jpg'),
      isA<NetworkImage>(),
    );
    expect(ShopProductImage.providerFor('📱'), isNull);
  });
}
