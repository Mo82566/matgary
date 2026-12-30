import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_loading_view.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../cart/presentation/cart_view_model.dart';
import 'checkout_view_model.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CheckoutViewModel>().loadOrderSummary();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CheckoutViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(CheckoutViewModel viewModel) {
    if (viewModel.isLoading) {
      return const AppLoadingView(message: 'Preparing your order...');
    }

    if (viewModel.isOrderPlaced) {
      return AppStateView(
        icon: Icons.check_circle_outline,
        title: 'Order placed successfully',
        message: 'Thanks for your order. Your cart is now clear.',
        actionLabel: 'Continue shopping',
        onAction: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        actionIcon: Icons.storefront_outlined,
      );
    }

    if (viewModel.errorMessage != null && viewModel.items.isEmpty) {
      return AppStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load checkout',
        message: viewModel.errorMessage!,
        actionLabel: 'Retry',
        actionIcon: Icons.refresh,
        onAction: viewModel.loadOrderSummary,
        isError: true,
      );
    }

    if (viewModel.items.isEmpty) {
      return const AppStateView(
        icon: Icons.shopping_bag_outlined,
        title: 'Your cart is empty',
        message: 'Add a product before checking out.',
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Review your items before placing the order.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final item in viewModel.items) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${item.quantity} × '
                          '\$${item.product.price.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (viewModel.errorMessage case final error?) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    '\$${viewModel.total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: viewModel.isPlacingOrder
                ? null
                : () => _placeOrder(viewModel),
            child: viewModel.isPlacingOrder
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onPrimary,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Place order'),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder(CheckoutViewModel viewModel) async {
    final placed = await viewModel.placeOrder();
    if (placed && mounted) {
      await context.read<CartViewModel>().initialize();
    }
  }
}
