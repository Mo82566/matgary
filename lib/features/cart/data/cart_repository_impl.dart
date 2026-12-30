import 'dart:convert';

import '../../../core/storage/local_storage.dart';
import '../cart_item.dart';
import '../cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required this.storage});

  static const _cartKey = 'cart_items';

  final LocalStorage storage;

  @override
  Future<List<CartItem>> loadCart() async {
    final savedCart = await storage.readString(_cartKey);
    if (savedCart == null || savedCart.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(savedCart);
    if (decoded is! List) {
      throw const FormatException('The saved cart was invalid.');
    }

    return decoded
        .map((json) {
          if (json is! Map<String, dynamic>) {
            throw const FormatException('A saved cart item was invalid.');
          }
          return CartItem.fromJson(json);
        })
        .toList(growable: false);
  }

  @override
  Future<void> saveCart(List<CartItem> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await storage.writeString(_cartKey, encoded);
  }
}
