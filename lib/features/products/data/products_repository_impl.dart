import '../../../core/network/api_client.dart';
import '../product.dart';
import '../products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<List<Product>> getProducts() async {
    final response = await _apiClient.get('/products');
    final productsJson = response['products'];
    if (productsJson is! List) {
      throw const FormatException('The products response was invalid.');
    }

    return productsJson
        .map((json) {
          if (json is! Map<String, dynamic>) {
            throw const FormatException(
              'A product in the response was invalid.',
            );
          }
          return Product.fromJson(json);
        })
        .toList(growable: false);
  }
}
