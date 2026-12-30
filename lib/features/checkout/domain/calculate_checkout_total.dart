import '../../cart/cart_item.dart';

class CalculateCheckoutTotal {
  const CalculateCheckoutTotal();

  double call(List<CartItem> items) {
    return items.fold(
      0,
      (total, item) => total + item.product.price * item.quantity,
    );
  }
}
