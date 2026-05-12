import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QRGeneratorScreen extends HookConsumerWidget {
  const QRGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableController = useTextEditingController(text: 'Table 1');
    final tableState = useState('Table 1');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Table QR'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Dynamic QR for M-Pesa & Menu',
              style: TextStyle(fontSize: 20, color: Colors.grey.shade300),
            ),
            const SizedBox(height: 40),
            
            // Add Tween Animation for the QR Code to pop in
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, double val, child) {
                return Transform.scale(
                  scale: val,
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: 'kenyan-hub://table?id=${tableState.value}',
                  version: QrVersions.auto,
                  size: 250.0,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black87,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.circle,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 48),
            
            TextField(
              controller: tableController,
              onChanged: (val) {
                if (val.isNotEmpty) {
                  tableState.value = val;
                }
              },
              decoration: InputDecoration(
                labelText: 'Table Number / ID',
                prefixIcon: const Icon(Icons.table_restaurant),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('QR Code saved to gallery!')),
                  );
                },
                icon: const Icon(Icons.download),
                label: const Text('Download QR Code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
