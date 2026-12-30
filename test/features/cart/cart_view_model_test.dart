import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/core/storage/local_storage.dart';
import 'package:my_app/features/cart/data/cart_repository_impl.dart';
import 'package:my_app/features/cart/presentation/cart_view_model.dart';
import 'package:my_app/features/products/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'adding the same product increases quantity and survives reload',
    () async {
      final viewModel = await _createViewModel();

      expect(await viewModel.addToCart(_product), isTrue);
      expect(await viewModel.addToCart(_product), isTrue);
      expect(viewModel.items.single.quantity, 2);

      final restoredViewModel = await _createViewModel();
      expect(restoredViewModel.items.single.quantity, 2);
    },
  );

  test('quantity changes and item removal are persisted', () async {
    final viewModel = await _createViewModel();
    await viewModel.addToCart(_product);

    expect(await viewModel.updateQuantity(_product.id, 3), isTrue);
    expect(viewModel.items.single.quantity, 3);
    expect(await viewModel.removeItem(_product.id), isTrue);

    final restoredViewModel = await _createViewModel();
    expect(restoredViewModel.items, isEmpty);
  });
}

const _product = Product(
  id: 1,
  title: 'Test product',
  description: 'A product for cart tests.',
  category: 'test',
  price: 12.5,
  discountPercentage: 0,
  rating: 4.5,
  stock: 10,
  thumbnail: 'https://example.com/product.png',
  images: ['https://example.com/product.png'],
);

Future<CartViewModel> _createViewModel() async {
  final preferences = await SharedPreferences.getInstance();
  final repository = CartRepositoryImpl(storage: LocalStorage(preferences));
  final viewModel = CartViewModel(repository);
  await viewModel.initialize();
  return viewModel;
}
