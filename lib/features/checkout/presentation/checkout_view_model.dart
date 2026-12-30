import 'package:flutter/foundation.dart';

import '../../cart/cart_item.dart';
import '../../cart/cart_repository.dart';
import '../checkout_repository.dart';
import '../domain/calculate_checkout_total.dart';

class CheckoutViewModel extends ChangeNotifier {
  CheckoutViewModel(
    this._cartRepository,
    this._checkoutRepository,
    this._calculateCheckoutTotal,
  );

  final CartRepository _cartRepository;
  final CheckoutRepository _checkoutRepository;
  final CalculateCheckoutTotal _calculateCheckoutTotal;

  List<CartItem> _items = const [];
  double _total = 0;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isPlacingOrder = false;
  bool _isOrderPlaced = false;

  List<CartItem> get items => _items;
  double get total => _total;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;
  bool get isOrderPlaced => _isOrderPlaced;

  Future<void> loadOrderSummary() async {
    _isLoading = true;
    _isOrderPlaced = false;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = List.unmodifiable(await _cartRepository.loadCart());
      _total = _calculateCheckoutTotal(_items);
    } on Exception catch (error) {
      _errorMessage = 'Could not load the order summary: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> placeOrder() async {
    if (_items.isEmpty || _isPlacingOrder) {
      return false;
    }

    _isPlacingOrder = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _checkoutRepository.placeOrder(_items);
      await _cartRepository.saveCart(const []);
      _items = const [];
      _total = 0;
      _isOrderPlaced = true;
      return true;
    } on Exception catch (error) {
      _errorMessage = 'Could not place the order: $error';
      return false;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }
}
