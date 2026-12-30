import '../products/product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'];
    final quantity = json['quantity'];
    if (productJson is! Map<String, dynamic> ||
        quantity is! int ||
        quantity < 1) {
      throw const FormatException('A saved cart item was invalid.');
    }

    return CartItem(product: Product.fromJson(productJson), quantity: quantity);
  }

  final Product product;
  final int quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }

  Map<String, dynamic> toJson() {
    return {'product': product.toJson(), 'quantity': quantity};
  }
}
