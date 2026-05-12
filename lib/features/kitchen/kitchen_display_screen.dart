import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/firebase_service.dart';
import '../../models/order_model.dart';

final kitchenStreamProvider = StreamProvider<List<Order>>((ref) {
  return firebaseService.streamActiveOrders();
});

class KitchenDisplayScreen extends ConsumerWidget {
  const KitchenDisplayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(kitchenStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Display System \u{1F468}\u{200D}\u{1F373}'),
        backgroundColor: Theme.of(context).cardColor,
      ),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('No active orders. Kitchen is clear!', style: TextStyle(fontSize: 24, color: Colors.grey)));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : (MediaQuery.of(context).size.width > 500 ? 2 : 1),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildOrderTicket(context, ref, order);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildOrderTicket(BuildContext context, WidgetRef ref, Order order) {
    Color headerColor;
    switch (order.status) {
      case OrderStatus.pending: headerColor = Colors.orange; break;
      case OrderStatus.preparing: headerColor = Colors.blue; break;
      case OrderStatus.ready: headerColor = Colors.green; break;
      case OrderStatus.delivered: headerColor = Colors.grey; break;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: headerColor.withOpacity(0.2),
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.tableId,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: headerColor),
                ),
                Text(
                  timeago.format(order.timestamp),
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: order.items.length,
              itemBuilder: (context, idx) {
                final item = order.items[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(item.menuItem.name, style: const TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: _buildActionButtons(ref, order.id, order.status),
          )
        ],
      ),
    );
  }

  Widget _buildActionButtons(WidgetRef ref, String orderId, OrderStatus status) {
    if (status == OrderStatus.pending) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
        onPressed: () => firebaseService.updateOrderStatus(orderId, OrderStatus.preparing),
        child: const Text('Start Preparing'),
      );
    } else if (status == OrderStatus.preparing) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        onPressed: () => firebaseService.updateOrderStatus(orderId, OrderStatus.ready),
        child: const Text('Mark Ready'),
      );
    } else {
       return OutlinedButton(
        onPressed: () => firebaseService.updateOrderStatus(orderId, OrderStatus.delivered), // Clear order
        child: const Text('Mark Delivered'),
      );
    }
  }
}
