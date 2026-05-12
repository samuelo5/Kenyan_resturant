import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/cart_provider.dart';
import '../../models/order_model.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:uuid/uuid.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/mpesa_service.dart';

class CartScreen extends HookConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final isCheckingOut = useState(false);

    Future<void> placeOrder(String paymentMethod) async {
      final newOrder = Order(
        id: const Uuid().v4(),
        tableId: 'Table 1',
        items: ref.read(cartProvider),
        timestamp: DateTime.now(),
        paymentMethod: paymentMethod,
      );
      debugPrint('Mock order placed: ${newOrder.id} via $paymentMethod');
      ref.read(cartProvider.notifier).clearCart();
      if (context.mounted) {
        isCheckingOut.value = false;
        context.push('/receipt', extra: newOrder);
      }
    }

    void showPaymentSheet() {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (ctx) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Select Payment Method',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'KSh ${ref.read(cartProvider.notifier).total.toInt()} total',
                  style: TextStyle(color: Theme.of(ctx).primaryColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // M-Pesa
                _PaymentTile(
                  icon: Icons.phone_android,
                  color: const Color(0xFF4CAF50),
                  label: 'M-Pesa',
                  subtitle: 'Pay via Safaricom M-Pesa STK Push',
                  onTap: () async {
                    Navigator.pop(ctx);
                    final phoneController = TextEditingController(text: '07');
                    showDialog(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        title: const Text('Enter M-Pesa Number'),
                        content: TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(hintText: 'e.g. 0712345678'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
                          ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(dCtx);
                              isCheckingOut.value = true;
                              final phone = phoneController.text;
                              final amount = ref.read(cartProvider.notifier).total;
                              final success = await MpesaService.performStkPush(phone: phone, amount: amount);
                              if (success) {
                                await placeOrder('M-Pesa');
                              } else {
                                if (context.mounted) {
                                  isCheckingOut.value = false;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('M-Pesa payment failed. Try again.')),
                                  );
                                }
                              }
                            },
                            child: const Text('Pay'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Debit/Credit Card
                _PaymentTile(
                  icon: Icons.credit_card,
                  color: const Color(0xFF2196F3),
                  label: 'Debit / Credit Card',
                  subtitle: 'Visa, Mastercard, or bank card',
                  onTap: () async {
                    Navigator.pop(ctx);
                    isCheckingOut.value = true;
                    await Future.delayed(const Duration(seconds: 2)); // simulate card processing
                    await placeOrder('Debit Card');
                  },
                ),
                const SizedBox(height: 12),

                // Cash
                _PaymentTile(
                  icon: Icons.payments_outlined,
                  color: const Color(0xFFFF9800),
                  label: 'Cash at Counter',
                  subtitle: 'Pay with cash when served',
                  onTap: () async {
                    Navigator.pop(ctx);
                    isCheckingOut.value = true;
                    await Future.delayed(const Duration(milliseconds: 500));
                    await placeOrder('Cash');
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('Your cart is empty', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 8),
                  Text('Browse the menu and add something delicious!', style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: item.menuItem.imageUrl,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 70,
                                    height: 70,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.restaurant, color: Colors.grey),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    width: 70,
                                    height: 70,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.broken_image, color: Colors.grey),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.menuItem.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text('KSh ${item.totalPrice.toInt()}', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () => ref.read(cartProvider.notifier).removeItem(item.menuItem.id),
                                  ),
                                  Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                  IconButton(
                                    icon: Icon(Icons.add_circle, color: Theme.of(context).primaryColor),
                                    onPressed: () => ref.read(cartProvider.notifier).addItem(item.menuItem),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, -4))],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total:', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            Text(
                              'KSh ${ref.watch(cartProvider.notifier).total.toInt()}',
                              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        isCheckingOut.value
                            ? const Center(child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: CircularProgressIndicator(),
                              ))
                            : ElevatedButton.icon(
                                onPressed: showPaymentSheet,
                                icon: const Icon(Icons.payment),
                                label: const Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          borderRadius: BorderRadius.circular(16),
          color: color.withOpacity(0.05),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
