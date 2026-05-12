import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/menu_item.dart';
import '../models/order_model.dart';
import 'mock_data.dart'; // Just using in memory for now

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(MenuItem item) {
    var newState = [...state];
    var existingIndex = newState.indexWhere((e) => e.menuItem.id == item.id);
    if (existingIndex >= 0) {
      newState[existingIndex] = CartItem(
        menuItem: item, 
        quantity: newState[existingIndex].quantity + 1
      );
    } else {
      newState.add(CartItem(menuItem: item, quantity: 1));
    }
    state = newState;
  }

  void removeItem(String itemId) {
    var newState = [...state];
    var existingIndex = newState.indexWhere((e) => e.menuItem.id == itemId);
    if (existingIndex >= 0) {
      if (newState[existingIndex].quantity > 1) {
        newState[existingIndex] = CartItem(
          menuItem: newState[existingIndex].menuItem, 
          quantity: newState[existingIndex].quantity - 1
        );
      } else {
        newState.removeAt(existingIndex);
      }
    }
    state = newState;
  }

  void clearCart() => state = [];
  
  double get total => state.fold(0, (sum, item) => sum + item.totalPrice);
}

// Kitchen Orders Provider (Mocking Realtime DB for now)
final kitchenOrdersProvider = StateNotifierProvider<KitchenOrdersNotifier, List<Order>>((ref) {
  return KitchenOrdersNotifier();
});

class KitchenOrdersNotifier extends StateNotifier<List<Order>> {
  KitchenOrdersNotifier() : super([]);

  void placeOrder(Order order) {
    state = [order, ...state];
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    state = [
      for (final o in state)
        if (o.id == orderId)
          Order(
            id: o.id,
            tableId: o.tableId,
            items: o.items,
            timestamp: o.timestamp,
            status: newStatus,
          )
        else
          o
    ];
  }
}
