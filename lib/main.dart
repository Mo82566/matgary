import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/storage/local_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_loading_view.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/presentation/auth_view_model.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/cart/data/cart_repository_impl.dart';
import 'features/cart/presentation/cart_view_model.dart';
import 'features/checkout/data/checkout_repository_impl.dart';
import 'features/checkout/domain/calculate_checkout_total.dart';
import 'features/checkout/presentation/checkout_view_model.dart';
import 'features/products/data/products_repository_impl.dart';
import 'features/products/presentation/products_screen.dart';
import 'features/products/presentation/products_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final storage = LocalStorage(preferences);
  final apiClient = ApiClient();
  final repository = AuthRepositoryImpl(apiClient: apiClient, storage: storage);
  final viewModel = AuthViewModel(repository)..initialize();
  final cartRepository = CartRepositoryImpl(storage: storage);
  final cartViewModel = CartViewModel(cartRepository);
  await cartViewModel.initialize();
  final checkoutViewModel = CheckoutViewModel(
    cartRepository,
    CheckoutRepositoryImpl(),
    const CalculateCheckoutTotal(),
  );
  final productsViewModel = ProductsViewModel(
    ProductsRepositoryImpl(apiClient: apiClient),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: viewModel),
        ChangeNotifierProvider<CartViewModel>.value(value: cartViewModel),
        ChangeNotifierProvider<CheckoutViewModel>.value(
          value: checkoutViewModel,
        ),
        ChangeNotifierProvider<ProductsViewModel>.value(
          value: productsViewModel,
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matgary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Consumer<AuthViewModel>(
        builder: (context, authViewModel, _) {
          if (authViewModel.isCheckingSession) {
            return const Scaffold(
              body: AppLoadingView(message: 'Restoring your session...'),
            );
          }
          return authViewModel.isAuthenticated
              ? const ProductsScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}
