import 'dart:async';

import 'package:flutter/foundation.dart';

import '../cart_item.dart';
import '../cart_repository.dart';
import '../../products/product.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel(this._repository);

  final CartRepository _repository;

  final List<CartItem> _items = [];
  Future<void> _saveQueue = Future<void>.value();
  String? _errorMessage;
  bool _isLoading = true;

  List<CartItem> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items
        ..clear()
        ..addAll(await _repository.loadCart());
    } on Exception catch (error) {
      _errorMessage = 'Could not load your cart: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToCart(Product product) async {
    final itemIndex = _items.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (itemIndex == -1) {
      _items.add(CartItem(product: product, quantity: 1));
    } else {
      final item = _items[itemIndex];
      _items[itemIndex] = item.copyWith(quantity: item.quantity + 1);
    }
    notifyListeners();
    return _persistCart();
  }

  Future<bool> updateQuantity(int productId, int quantity) async {
    final itemIndex = _items.indexWhere((item) => item.product.id == productId);
    if (itemIndex == -1) {
      return false;
    }

    if (quantity < 1) {
      _items.removeAt(itemIndex);
    } else {
      _items[itemIndex] = _items[itemIndex].copyWith(quantity: quantity);
    }
    notifyListeners();
    return _persistCart();
  }

  Future<bool> removeItem(int productId) async {
    final itemCountBefore = _items.length;
    _items.removeWhere((item) => item.product.id == productId);
    if (_items.length == itemCountBefore) {
      return false;
    }
    notifyListeners();
    return _persistCart();
  }

  Future<bool> _persistCart() {
    final snapshot = List<CartItem>.unmodifiable(_items);
    final completer = Completer<bool>();
    _saveQueue = _saveQueue.then((_) async {
      try {
        await _repository.saveCart(snapshot);
        _errorMessage = null;
        completer.complete(true);
      } on Exception catch (error) {
        _errorMessage = 'Could not save your cart: $error';
        completer.complete(false);
      } finally {
        notifyListeners();
      }
    });
    return completer.future;
  }
}
