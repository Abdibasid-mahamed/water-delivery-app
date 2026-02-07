import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin/product_management_provider.dart';
import '../../providers/admin/admin_auth_provider.dart';
import '../../widgets/admin/product_form_dialog.dart';
import '../../services/admin/admin_api_service.dart';
import 'admin_login_screen.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);

      // Try to restore session if not logged in (handle hot restart)
      if (!authProvider.isLoggedIn) {
        await authProvider.tryAutoLogin();
      }

      if (mounted) {
        Provider.of<AdminProductManagementProvider>(context, listen: false).fetchProducts(token: authProvider.currentAdmin?.token);
      }
    });
  }

  void _showProductDialog({String? productId, String? name, double? price, String? imageUrl}) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(
        productId: productId,
        initialName: name,
        initialPrice: price,
        initialImageUrl: imageUrl,
        onSave: (name, price, imageUrl, {imagePath, imageBytes, fileName}) async {
          final provider = Provider.of<AdminProductManagementProvider>(context, listen: false);
          final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
          final token = authProvider.currentAdmin?.token;
          bool success;

          if (productId == null) {
            success = await provider.addProduct(name, price, imageUrl, imagePath: imagePath, imageBytes: imageBytes, fileName: fileName, token: token);
          } else {
            success = await provider.updateProduct(productId, name, price, imageUrl, imagePath: imagePath, imageBytes: imageBytes, fileName: fileName, token: token);
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? (productId == null
                        ? 'Product added successfully'
                        : 'Product updated successfully')
                    : provider.errorMessage),
                backgroundColor: success ? Colors.green : Colors.red,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<AdminProductManagementProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Inventory', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)),
            onPressed: () {
              final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
              productProvider.fetchProducts(token: authProvider.currentAdmin?.token);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.green),
            onPressed: () {
              Provider.of<AdminAuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Item', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
      ),
      body: productProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () {
                final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                return productProvider.fetchProducts(token: authProvider.currentAdmin?.token);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      '${productProvider.products.length} Items Available',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: productProvider.errorMessage.isNotEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                                const SizedBox(height: 16),
                                Text('Error loading products', style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold)),
                                Text(productProvider.errorMessage, style: TextStyle(color: Colors.grey[600])),
                                ElevatedButton(
                                  onPressed: () {
                                     final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                                     productProvider.fetchProducts(token: authProvider.currentAdmin?.token);
                                  },
                                  child: const Text('Try Again'),
                                )
                              ],
                            ),
                          )
                        : productProvider.products.isEmpty
                            ? _buildEmptyState()
                            : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: productProvider.products.length,
                            itemBuilder: (context, index) {
                        final product = productProvider.products[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey[100],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: product.imageUrl != null
                                    ? (product.imageUrl!.replaceAll('\\', '/').startsWith('uploads/')
                                        ? Image.network(
                                            "${AdminApiService.hostUrl}${product.imageUrl!.replaceAll('\\', '/')}",
                                            fit: BoxFit.cover,
                                            errorBuilder: (ctx, err, stack) {
                                                debugPrint("Img Err: $err, URL: ${AdminApiService.hostUrl}${product.imageUrl}");
                                                return const Icon(Icons.broken_image, color: Colors.red);
                                            },
                                          )
                                        : Image.network(
                                            product.imageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (ctx, err, stack) {
                                                debugPrint("Img Err: $err, URL: ${product.imageUrl}");
                                                return const Icon(Icons.broken_image, color: Colors.red);
                                            },
                                          ))
                                    : const Icon(Icons.image, size: 30),
                                ),
                            ),
                            title: Text(
                              product.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _showProductDialog(
                                    productId: product.id,
                                    name: product.name,
                                    price: product.price,
                                    imageUrl: product.imageUrl,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete Product'),
                                        content: const Text(
                                            'Are you sure you want to delete this product?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true && mounted) {
                                      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                                      final success =
                                          await productProvider.deleteProduct(product.id, token: authProvider.currentAdmin?.token);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(success
                                                ? 'Product deleted'
                                                : 'Failed to delete product'),
                                            backgroundColor:
                                                success ? Colors.green : Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No products found',
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
