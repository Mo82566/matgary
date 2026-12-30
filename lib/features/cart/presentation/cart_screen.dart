import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_loading_view.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../checkout/presentation/checkout_screen.dart';
import 'cart_item_tile.dart';
import 'cart_view_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CartViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Cart (${viewModel.itemCount})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _buildBody(context, viewModel),
      bottomNavigationBar: viewModel.items.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  );
                },
                child: const Text('Proceed to checkout'),
              ),
            ),
    );
  }

  Widget _buildBody(BuildContext context, CartViewModel viewModel) {
    if (viewModel.isLoading) {
      return const AppLoadingView(message: 'Loading your cart...');
    }

    if (viewModel.errorMessage != null && viewModel.items.isEmpty) {
      return AppStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load your cart',
        message: viewModel.errorMessage!,
        actionLabel: 'Retry',
        actionIcon: Icons.refresh,
        onAction: viewModel.initialize,
        isError: true,
      );
    }

    if (viewModel.items.isEmpty) {
      return const AppStateView(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        message: 'Add something you like and it will show up here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (viewModel.errorMessage case final error?) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        for (final item in viewModel.items)
          CartItemTile(
            item: item,
            onQuantityChanged: (quantity) {
              viewModel.updateQuantity(item.product.id, quantity);
            },
            onRemove: () => viewModel.removeItem(item.product.id),
          ),
      ],
    );
  }
}
