import 'product.dart';

abstract interface class ProductsRepository {
  Future<List<Product>> getProducts();
}
