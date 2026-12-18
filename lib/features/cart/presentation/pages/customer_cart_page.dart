import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/widgets/animated_empty_state.dart';
import 'package:fruti_express_jahr_admin/core/widgets/confirm_dialog.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/widgets/cart_checkout_bar.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';

class CustomerCartPage extends StatefulWidget {
  const CustomerCartPage({super.key});

  @override
  State<CustomerCartPage> createState() => _CustomerCartPageState();
}

class _CustomerCartPageState extends State<CustomerCartPage> {
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    // Un producto pudo desactivarse con la app abierta: la lista se recarga
    // al abrir el carrito. Se hace tras el primer frame para no emitir
    // estados mientras otras pantallas se están dibujando.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final branchId = _cartBranchId();
      if (branchId != null) {
        context.read<CustomerProductsCubit>().loadProductsByBranch(branchId);
      }
    });
  }

  String? _cartBranchId() {
    final cart = context.read<CartCubit>().state;
    final branchId = cart.branchId;
    if (branchId != null && branchId.isNotEmpty) return branchId;
    return cart.items.isEmpty ? null : cart.items.first.branchId;
  }

  bool _isAvailable(CartItem item, List<Product> products) =>
      products.any((p) => p.id == item.productId);

  bool _exceedsStock(CartItem item, List<Product> products) {
    final matches = products.where((p) => p.id == item.productId);
    return matches.isNotEmpty && item.quantity > matches.first.stock;
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// Revalida los productos justo antes de pasar al checkout.
  Future<void> _checkout() async {
    if (_isValidating) return;

    final productsCubit = context.read<CustomerProductsCubit>();
    final cartCubit = context.read<CartCubit>();
    final branchId = _cartBranchId();

    setState(() => _isValidating = true);
    try {
      if (branchId != null) {
        await productsCubit.loadProductsByBranch(branchId);
      }
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
    if (!mounted) return;

    final productsState = productsCubit.state;
    if (productsState.errorMessage != null) {
      _showMessage(productsState.errorMessage!);
      return;
    }

    final items = cartCubit.state.items;
    final products = productsState.products;
    if (!items.every((item) => _isAvailable(item, products))) {
      _showMessage(
        'Algunos productos ya no están disponibles. Quítalos para continuar.',
      );
      return;
    }
    if (items.any((item) => _exceedsStock(item, products))) {
      _showMessage(
        'Algunos productos superan el stock disponible. '
        'Ajusta las cantidades para continuar.',
      );
      return;
    }

    context.pushNamed(OrderRoutes.checkoutName);
  }

  @override
  Widget build(BuildContext context) {
    final productsState = context.watch<CustomerProductsCubit>().state;
    final availableProducts = productsState.products;
    final isLoadingProducts = productsState.isLoading;
    final colorTheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Carrito',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep, color: colorTheme.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => ConfirmDialog(
                  title: 'Vaciar carrito',
                  message:
                      '¿Estás seguro de que deseas eliminar todos los productos del carrito?',
                  confirmText: 'Vaciar',
                  confirmColor: colorTheme.error,
                  onConfirm: () {
                    context.read<CartCubit>().clearCart();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isLoading && state.items.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: colorTheme.secondaryContainer,
              ),
            );
          }

          if (state.errorMessage != null && state.items.isEmpty) {
            return Center(
              child: Text(
                state.errorMessage!,
                style: TextStyle(color: colorTheme.error),
              ),
            );
          }

          if (state.items.isEmpty) {
            return const AnimatedEmptyState(
              icon: Icon(Icons.shopping_cart_outlined),
              title: 'Carrito vacío',
              subtitle: 'Agrega productos al carrito para que aparezcan aquí.',
            );
          }

          final items = state.items;
          // Mientras cargan los productos no se marca nada como agotado.
          bool isProductAvailable(CartItem item) =>
              isLoadingProducts || _isAvailable(item, availableProducts);
          final hasUnavailableProducts = !items.every(isProductAvailable);
          // Con la lista cargando no se compara el stock: puede estar viejo.
          final exceedsStock =
              !isLoadingProducts &&
              items.any((i) => _exceedsStock(i, availableProducts));
          final String? blockedMessage = hasUnavailableProducts
              ? 'Elimina los productos no disponibles para continuar.'
              : exceedsStock
              ? 'Ajusta las cantidades marcadas para continuar.'
              : null;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Text(
                  '${items.length} items',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorTheme.primaryContainer,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    final productMatches = availableProducts.where(
                      (p) => p.id == item.productId,
                    );
                    final product = productMatches.isNotEmpty
                        ? productMatches.first
                        : null;

                    return CartItemTile(
                      item: item,
                      product: product,
                      isAvailable: isProductAvailable(item),
                      isProcessing: state.processingProductId == item.productId,
                    );
                  },
                ),
              ),

              CartCheckoutBar(
                total: state.total,
                blockedMessage: blockedMessage,
                isValidating: _isValidating,
                onCheckout: _checkout,
              ),
            ],
          );
        },
      ),
    );
  }
}
