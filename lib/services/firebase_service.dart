import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/menu_item.dart';
import '../models/order_model.dart';
import 'dart:async';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Menu Management ---
  Stream<List<MenuItem>> streamMenuItems() {
    return _firestore.collection('menu').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => MenuItem.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addMenuItem(MenuItem item) async {
    await _firestore.collection('menu').doc(item.id).set(item.toMap());
  }

  Future<void> updateMenuItem(MenuItem item) async {
    await _firestore.collection('menu').doc(item.id).update(item.toMap());
  }

  Future<void> deleteMenuItem(String id) async {
    await _firestore.collection('menu').doc(id).delete();
  }

  // --- Order Management ---
  Stream<List<Order>> streamActiveOrders() {
    return _firestore
        .collection('orders')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) => Order.fromMap(doc.data(), doc.id)).toList();
      // Filter out delivered orders on the client to avoid needing composite indexes instantly
      return orders.where((o) => o.status != OrderStatus.delivered).toList();
    });
  }

  Future<void> placeOrder(Order order) async {
    await _firestore.collection('orders').doc(order.id).set(order.toMap());
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': status.name,
    });
  }
}

final firebaseService = FirebaseService();
