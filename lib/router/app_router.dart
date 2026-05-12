import 'package:go_router/go_router.dart';
import '../features/owner/menu_management_screen.dart';
import '../features/owner/qr_generator_screen.dart';
import '../features/customer/main_customer_screen.dart';
import '../features/customer/cart_screen.dart';
import '../features/customer/customer_menu_screen.dart';
import '../features/customer/receipt_screen.dart';
import '../features/kitchen/kitchen_display_screen.dart';
import '../features/owner/add_edit_menu_item_screen.dart';
import '../models/menu_item.dart';
import '../models/order_model.dart';
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MainCustomerScreen(),
    ),
    GoRoute(
      path: '/menu',
      builder: (context, state) => const MenuManagementScreen(),
      routes: [
        GoRoute(
          path: 'edit',
          builder: (context, state) {
            final item = state.extra as MenuItem?;
            return AddEditMenuItemScreen(existingItem: item);
          },
        ),
      ]
    ),
    GoRoute(
      path: '/qr',
      builder: (context, state) => const QRGeneratorScreen(),
    ),
    GoRoute(
      path: '/customer',
      builder: (context, state) => const CustomerMenuScreen(),
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/kitchen',
      builder: (context, state) => const KitchenDisplayScreen(),
    ),
    GoRoute(
      path: '/receipt',
      builder: (context, state) {
        final order = state.extra as Order;
        return ReceiptScreen(order: order);
      },
    ),
  ],
);
