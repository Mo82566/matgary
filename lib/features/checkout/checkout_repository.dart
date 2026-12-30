import '../cart/cart_item.dart';

abstract interface class CheckoutRepository {
  Future<void> placeOrder(List<CartItem> items);
}
