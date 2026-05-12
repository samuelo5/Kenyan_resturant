import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../models/menu_item.dart';
import '../../services/firebase_service.dart';

class AddEditMenuItemScreen extends HookWidget {
  final MenuItem? existingItem;

  const AddEditMenuItemScreen({super.key, this.existingItem});

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController(text: existingItem?.name ?? '');
    final descController = useTextEditingController(text: existingItem?.description ?? '');
    final priceController = useTextEditingController(text: existingItem?.price.toString() ?? '');
    final categoryController = useTextEditingController(text: existingItem?.category ?? 'Mains');
    final imageUrlController = useTextEditingController(text: existingItem?.imageUrl ?? '');
    final isLoading = useState(false);

    return Scaffold(
      appBar: AppBar(
        title: Text(existingItem == null ? 'Add New Dish' : 'Edit Dish'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: imageUrlController,
              decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Dish Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (KSh)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category (e.g. Mains, Snacks, Drinks)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            isLoading.value 
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty || priceController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
                        return;
                      }

                      isLoading.value = true;
                      
                      final item = MenuItem(
                        id: existingItem?.id ?? const Uuid().v4(),
                        name: nameController.text,
                        description: descController.text,
                        price: double.tryParse(priceController.text) ?? 0.0,
                        category: categoryController.text,
                        imageUrl: imageUrlController.text.isEmpty ? 'https://via.placeholder.com/150' : imageUrlController.text,
                      );

                      try {
                        if (existingItem == null) {
                          await firebaseService.addMenuItem(item);
                        } else {
                          await firebaseService.updateMenuItem(item);
                        }
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved successfully!')));
                          context.pop();
                        }
                      } catch (e) {
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                         }
                      } finally {
                        if (context.mounted) {
                          isLoading.value = false;
                        }
                      }
                    },
                    child: Text(existingItem == null ? 'Save Dish' : 'Update Dish', style: const TextStyle(fontSize: 18)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
