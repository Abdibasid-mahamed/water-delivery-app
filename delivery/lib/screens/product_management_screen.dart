import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_management_provider.dart';
import '../providers/order_provider.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductManagementProvider>(context, listen: false).fetchProducts();
    });
  }

  void _showProductDialog({Product? product}) {
    final nameController = TextEditingController(text: product?.name);
    final priceController = TextEditingController(text: product?.price.toString());
    XFile? pickedImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Add New Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Product Name')),
                TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
                const SizedBox(height: 20),
                if (pickedImage != null)
                  kIsWeb
                      ? Image.network(pickedImage!.path, height: 100, width: 100, fit: BoxFit.cover)
                      : Image.file(File(pickedImage!.path), height: 100, width: 100, fit: BoxFit.cover)
                else if (product?.imageUrl != null)
                   product!.imageUrl!.startsWith('uploads/') 
                    ? Image.network("${ApiService.hostUrl}${product.imageUrl}", height: 100, width: 100, fit: BoxFit.cover)
                    : product.imageUrl!.startsWith('http')
                      ? Image.network(product.imageUrl!, height: 100, width: 100, fit: BoxFit.cover)
                      : Image.asset(product.imageUrl!, height: 100, width: 100, fit: BoxFit.cover),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setDialogState(() {
                        pickedImage = image;
                      });
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: const Text('Pick Image from Device'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final newProduct = Product(
                  id: product?.id ?? '',
                  name: nameController.text,
                  price: double.tryParse(priceController.text) ?? 0.0,
                  imageUrl: product?.imageUrl ?? '',
                );

                final provider = Provider.of<ProductManagementProvider>(context, listen: false);
                bool success;
                
                Uint8List? imageBytes;
                String? fileName;
                
                if (kIsWeb && pickedImage != null) {
                  imageBytes = await pickedImage!.readAsBytes();
                  fileName = pickedImage!.name;
                }

                if (product == null) {
                  success = await provider.addProduct(
                    newProduct, 
                    auth.token!, 
                    imagePath: kIsWeb ? null : pickedImage?.path,
                    imageBytes: imageBytes,
                    fileName: fileName,
                  );
                } else {
                  success = await provider.updateProduct(
                    product.id, 
                    newProduct, 
                    auth.token!, 
                    imagePath: kIsWeb ? null : pickedImage?.path,
                    imageBytes: imageBytes,
                    fileName: fileName,
                  );
                }

                if (success && mounted) {
                  Provider.of<OrderProvider>(context, listen: false).fetchProducts();
                  Navigator.pop(context);
                }
              },
              child: Text(product == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductManagementProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showProductDialog(),
          ),
        ],
      ),
      body: productProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : productProvider.error != null
              ? Center(child: Text('Error: ${productProvider.error}'))
              : ListView.builder(
                  itemCount: productProvider.products.length,
                  itemBuilder: (context, index) {
                    final product = productProvider.products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: product.imageUrl != null 
                            ? (product.imageUrl!.startsWith('uploads/')
                                ? Image.network("${ApiService.hostUrl}${product.imageUrl}", width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported))
                                : (product.imageUrl!.startsWith('http') 
                                    ? Image.network(product.imageUrl!, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported))
                                    : Image.asset(product.imageUrl!, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))))
                            : const Icon(Icons.image),
                        title: Text(product.name),
                        subtitle: Text('\$${product.price}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showProductDialog(product: product),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Confirm Delete'),
                                    content: Text('Delete ${product.name}?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                );
                                if (confirm == true && auth.token != null) {
                                  await productProvider.deleteProduct(product.id, auth.token!);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
