// Product catalogue is currently local preview data, not a live store API.
import '../models/product_model.dart';
import '../data/mock_products.dart';

class ShopApiService {
  bool get isPreviewData => true;

  Future<List<ProductModel>> fetchProducts() async =>
      List<ProductModel>.unmodifiable(mockProducts);
}
