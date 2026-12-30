import '../../cart/cart_item.dart';
import '../checkout_repository.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  CheckoutRepositoryImpl();

  @override
  Future<void> placeOrder(List<CartItem> items) async {
    if (items.isEmpty) {
      throw ArgumentError('Cannot place an order with an empty cart.');
    }

    await Future<void>.delayed(const Duration(seconds: 1));
  }
}
