import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'data/auth_api.dart';
import 'data/product_api.dart';
import 'screens/login_screen.dart';
import 'screens/products_screen.dart';
import 'state/auth_store.dart';
import 'state/cart_store.dart';

void main() {
  // A stand-in endpoint: replace it with the real store URL.
  const baseUrl = 'https://shop.example/api';
  final client = http.Client();
  runApp(
    SouqApp(
      products: ProductApi(client: client, baseUrl: baseUrl),
      auth: AuthStore(
        api: AuthApi(client: client, baseUrl: baseUrl),
      ),
      cart: CartStore(),
    ),
  );
}

class SouqApp extends StatelessWidget {
  const SouqApp({
    super.key,
    required this.products,
    required this.auth,
    required this.cart,
  });

  final ProductApi products;
  final AuthStore auth;
  final CartStore cart;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المتجر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
      ),
      home: AnimatedBuilder(
        animation: auth,
        builder: (context, _) => auth.isSignedIn
            ? ProductsScreen(api: products, cart: cart)
            : LoginScreen(auth: auth),
      ),
    );
  }
}
