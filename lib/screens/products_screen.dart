import 'package:material_ui/material_ui.dart';

import '../data/product_api.dart';
import '../models/product.dart';
import '../state/cart_store.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.api, required this.cart});

  final ProductApi api;
  final CartStore cart;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> _future = widget.api.fetchProducts();

  void _reload() {
    setState(() {
      _future = widget.api.fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المتجر'),
        actions: [
          AnimatedBuilder(
            animation: widget.cart,
            builder: (context, _) => IconButton(
              tooltip: 'السلة',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CartScreen(cart: widget.cart),
                ),
              ),
              icon: Badge(
                isLabelVisible: widget.cart.totalQuantity > 0,
                label: Text('${widget.cart.totalQuantity}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      error is ApiException
                          ? 'تعذّر تحميل المنتجات: ${error.message}'
                          : 'تعذّر تحميل المنتجات',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('أعد المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }
          final products = snapshot.data ?? const <Product>[];
          if (products.isEmpty) {
            return const Center(child: Text('لا منتجات في المتجر بعد'));
          }
          return ListView.separated(
            itemCount: products.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product.title),
                subtitle: Text('${product.category} · ${product.price} ر.س'),
                trailing: IconButton(
                  tooltip: 'أضف إلى السلة',
                  onPressed: () {
                    widget.cart.add(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('أُضيف ${product.title} إلى السلة'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart});

  final CartStore cart;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('السلة'),
          actions: [
            if (!cart.isEmpty)
              IconButton(
                tooltip: 'أفرغ السلة',
                onPressed: cart.clear,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        ),
        body: cart.isEmpty
            ? const Center(child: Text('السلة فارغة'))
            : ListView(
                children: [
                  for (final item in cart.items)
                    ListTile(
                      title: Text(item.product.title),
                      subtitle: Text(
                        '${item.quantity} × ${item.product.price} = ${item.lineTotal}',
                      ),
                      trailing: IconButton(
                        tooltip: 'أنقص واحدًا',
                        onPressed: () => cart.removeOne(item.product.id),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                    ),
                  const Divider(),
                  ListTile(
                    title: const Text('الإجمالي'),
                    trailing: Text(
                      '${cart.totalPrice}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
