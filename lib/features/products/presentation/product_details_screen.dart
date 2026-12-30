import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../cart/presentation/cart_screen.dart';
import '../../cart/presentation/cart_view_model.dart';
import '../product.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product details',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Cart',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CartScreen()),
              );
            },
            icon: Badge(
              label: Text('${context.watch<CartViewModel>().itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.15,
              child: Image.network(
                product.thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(product.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 18),
                label: Text(product.category),
              ),
              Chip(
                avatar: const Icon(Icons.star_outline, size: 18),
                label: Text(product.rating.toStringAsFixed(1)),
              ),
              Chip(
                avatar: const Icon(Icons.inventory_2_outlined, size: 18),
                label: Text('${product.stock} in stock'),
              ),
            ],
          ),
          if (product.brand case final brand? when brand.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Brand', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(brand, style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 20),
          Text('Description', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(product.description),
          if (product.discountPercentage > 0) ...[
            const SizedBox(height: 20),
            Text(
              '${product.discountPercentage.toStringAsFixed(0)}% off',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: product.stock > 0 ? () => _addToCart(context) : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(product.stock > 0 ? 'Add to cart' : 'Out of stock'),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCart(BuildContext context) async {
    final cartViewModel = context.read<CartViewModel>();
    final saved = await cartViewModel.addToCart(product);
    if (!context.mounted) {
      return;
    }

    final message = saved
        ? '${product.title} added to cart.'
        : cartViewModel.errorMessage ?? 'Could not save the cart.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
