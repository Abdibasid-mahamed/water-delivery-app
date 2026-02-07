import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin/order_management_provider.dart';
import '../../providers/admin/admin_auth_provider.dart';
import '../../widgets/admin/order_card.dart';
import 'admin_login_screen.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  String _selectedStatus = 'All';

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
        Provider.of<OrderManagementProvider>(context, listen: false).fetchOrders(token: authProvider.currentAdmin?.token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderManagementProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Orders', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)),
            onPressed: () {
              final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
              orderProvider.fetchOrders(token: authProvider.currentAdmin?.token);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF1E293B)),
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
      body: Column(
        children: [
          // Status Filter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                const Icon(Icons.tune, size: 20, color: Colors.indigo),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Pending', 'Delivered'].map((status) {
                        final isSelected = _selectedStatus == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() => _selectedStatus = status);
                            },
                            selectedColor: Colors.indigo.withOpacity(0.1),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.indigo : Colors.grey[600],
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            backgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: isSelected ? Colors.indigo : Colors.grey[300]!),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: orderProvider.loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () {
                      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                      return orderProvider.fetchOrders(token: authProvider.currentAdmin?.token);
                    },
                    child: Builder(
                      builder: (context) {
                        final filteredOrders = orderProvider.getOrdersByStatus(_selectedStatus);
                        
                        if (orderProvider.errorMessage.isNotEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                                const SizedBox(height: 16),
                                Text('Error loading orders', style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold)),
                                Text(orderProvider.errorMessage, style: TextStyle(color: Colors.grey[600])),
                                ElevatedButton(
                                  onPressed: () {
                                     final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                                     orderProvider.fetchOrders(token: authProvider.currentAdmin?.token);
                                  },
                                  child: const Text('Try Again'),
                                )
                              ],
                            ),
                          );
                        }

                        if (filteredOrders.isEmpty) {
                          return const Center(
                            child: Text('No orders found'),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return OrderCard(
                              order: order,
                              onUpdateStatus: order.status == 'Pending'
                                  ? () async {
                                      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                                      final success = await orderProvider.updateOrderStatus(
                                        order.id,
                                        'Delivered',
                                        token: authProvider.currentAdmin?.token,
                                      );
                                      if (success && mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Order marked as delivered'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
