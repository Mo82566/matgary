import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/presentation/auth_view_model.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../cart/presentation/cart_view_model.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../../core/widgets/app_state_view.dart';
import 'product_card.dart';
import 'products_view_model.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductsViewModel>().loadProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Products',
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
          IconButton(
            tooltip: 'Log out',
            onPressed: () => context.read<AuthViewModel>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(ProductsViewModel viewModel) {
    if (viewModel.isLoading) {
      return const AppLoadingView(message: 'Loading products...');
    }

    if (viewModel.errorMessage case final error?) {
      return AppStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load products',
        message: error,
        actionLabel: 'Retry',
        actionIcon: Icons.refresh,
        onAction: viewModel.loadProducts,
        isError: true,
      );
    }

    if (viewModel.products.isEmpty) {
      return const AppStateView(
        icon: Icons.inventory_2_outlined,
        title: 'No products found',
        message: 'There are no products to show right now.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = viewModel.products[index];
        return ProductCard(product: product);
      },
    );
  }
}
