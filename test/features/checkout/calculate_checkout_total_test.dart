import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/core/storage/local_storage.dart';
import 'package:my_app/features/cart/cart_item.dart';
import 'package:my_app/features/cart/data/cart_repository_impl.dart';
import 'package:my_app/features/checkout/data/checkout_repository_impl.dart';
import 'package:my_app/features/checkout/domain/calculate_checkout_total.dart';
import 'package:my_app/features/checkout/presentation/checkout_view_model.dart';
import 'package:my_app/features/products/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const calculateTotal = CalculateCheckoutTotal();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('calculates the total from each product price and quantity', () {
    const items = [
      CartItem(product: _firstProduct, quantity: 2),
      CartItem(product: _secondProduct, quantity: 1),
    ];

    expect(calculateTotal(items), closeTo(40, 0.001));
  });

  test('returns zero for an empty cart', () {
    expect(calculateTotal(const []), 0);
  });

  test(
    'simulated order repository leaves cart management to cart feature',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final cartRepository = CartRepositoryImpl(
        storage: LocalStorage(preferences),
      );
      const items = [CartItem(product: _firstProduct, quantity: 1)];
      await cartRepository.saveCart(items);

      await CheckoutRepositoryImpl().placeOrder(items);

      expect(await cartRepository.loadCart(), hasLength(1));
    },
  );

  test('checkout clears the cart after a successful simulated order', () async {
    final preferences = await SharedPreferences.getInstance();
    final cartRepository = CartRepositoryImpl(
      storage: LocalStorage(preferences),
    );
    const items = [CartItem(product: _firstProduct, quantity: 1)];
    await cartRepository.saveCart(items);
    final viewModel = CheckoutViewModel(
      cartRepository,
      CheckoutRepositoryImpl(),
      calculateTotal,
    );
    await viewModel.loadOrderSummary();

    expect(await viewModel.placeOrder(), isTrue);

    expect(await cartRepository.loadCart(), isEmpty);
    expect(viewModel.isOrderPlaced, isTrue);
  });
}

const _firstProduct = Product(
  id: 1,
  title: 'First product',
  description: '',
  category: 'test',
  price: 15.25,
  discountPercentage: 0,
  rating: 4,
  stock: 5,
  thumbnail: '',
  images: [],
);

const _secondProduct = Product(
  id: 2,
  title: 'Second product',
  description: '',
  category: 'test',
  price: 9.5,
  discountPercentage: 0,
  rating: 4,
  stock: 5,
  thumbnail: '',
  images: [],
);
