import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_item.dart';

enum OrderStatus { pending, preparing, ready, delivered }

class CartItem {
  final MenuItem menuItem;
  int quantity;
  
  CartItem({required this.menuItem, this.quantity = 1});
  
  double get totalPrice => menuItem.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'menuItem': menuItem.toMap(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      menuItem: MenuItem.fromMap(map['menuItem'] as Map<String, dynamic>, map['menuItem']['id'] ?? ''),
      quantity: map['quantity']?.toInt() ?? 1,
    );
  }
}

class Order {
  final String id;
  final String tableId;
  final List<CartItem> items;
  final DateTime timestamp;
  final OrderStatus status;
  final String paymentMethod;

  Order({
    required this.id,
    required this.tableId,
    required this.items,
    required this.timestamp,
    this.status = OrderStatus.pending,
    this.paymentMethod = 'M-Pesa',
  });

  double get grandTotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  Map<String, dynamic> toMap() {
    return {
      'tableId': tableId,
      'items': items.map((x) => x.toMap()).toList(),
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status.name,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, String docId) {
    return Order(
      id: docId,
      tableId: map['tableId'] ?? '',
      items: List<CartItem>.from(
        (map['items'] as List<dynamic>? ?? []).map<CartItem>(
          (x) => CartItem.fromMap(x as Map<String, dynamic>),
        ),
      ),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
    );
  }
}
