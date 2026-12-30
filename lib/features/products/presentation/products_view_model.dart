import 'package:flutter/foundation.dart';

import '../product.dart';
import '../products_repository.dart';

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel(this._repository);

  final ProductsRepository _repository;

  List<Product> _products = const [];
  String? _errorMessage;
  bool _isLoading = true;

  List<Product> get products => _products;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getProducts();
    } on Exception catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
