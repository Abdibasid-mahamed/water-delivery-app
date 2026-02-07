import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin/user_management_provider.dart';
import '../../providers/admin/admin_auth_provider.dart';
import '../../providers/admin/order_management_provider.dart';
import 'admin_login_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _searchController = TextEditingController();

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
        Provider.of<AdminUserManagementProvider>(context, listen: false).fetchUsers(token: authProvider.currentAdmin?.token);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<AdminUserManagementProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Users', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)),
            onPressed: () {
              final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
              userProvider.fetchUsers(token: authProvider.currentAdmin?.token);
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
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.indigo, width: 1),
                ),
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),

          // Users List
          Expanded(
            child: userProvider.loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () {
                      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                      return userProvider.fetchUsers(token: authProvider.currentAdmin?.token);
                    },
                    child: Builder(
                      builder: (context) {
                        final users = userProvider.searchUsers(_searchController.text);

                        if (userProvider.errorMessage.isNotEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                                const SizedBox(height: 16),
                                Text(
                                  'Error loading users',
                                  style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  userProvider.errorMessage,
                                  style: TextStyle(color: Colors.grey[600]),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                                    userProvider.fetchUsers(token: authProvider.currentAdmin?.token);
                                  },
                                  child: const Text('Try Again'),
                                ),
                              ],
                            ),
                          );
                        }

                        if (users.isEmpty) {
                          return const Center(child: Text('No users found'));
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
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
                                child: ExpansionTile(
                                  shape: const RoundedRectangleBorder(side: BorderSide.none),
                                  collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
                                  leading: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: user.role == 'admin' ? Colors.purple.withOpacity(0.1) : Colors.indigo.withOpacity(0.1),
                                    child: Text(
                                      user.fullname.isNotEmpty
                                          ? user.fullname[0].toUpperCase()
                                          : 'U',
                                      style: TextStyle(
                                        color: user.role == 'admin' ? Colors.purple : Colors.indigo, 
                                        fontWeight: FontWeight.bold
                                      ),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          user.fullname,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      if (user.role == 'admin')
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.purple.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: Colors.purple.withOpacity(0.2)),
                                          ),
                                          child: const Text(
                                            'ADMIN',
                                            style: TextStyle(color: Colors.purple, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                    ],
                                  ),
                                  subtitle: Text(user.email, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                  trailing: user.role == 'admin'
                                      ? null
                                      : IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                          onPressed: () => _confirmDelete(context, userProvider, user),
                                        ),
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50]?.withOpacity(0.5),
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(16),
                                          bottomRight: Radius.circular(16),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildInfoRow(Icons.phone_outlined, 'Phone', user.phone),
                                          _buildInfoRow(Icons.location_on_outlined, 'Address', user.address),
                                          _buildInfoRow(Icons.verified_user_outlined, 'Role', user.role.toUpperCase()),
                                          _buildInfoRow(
                                            Icons.calendar_today_outlined,
                                            'Joined',
                                            DateFormat('MMM dd, yyyy').format(user.createdAt),
                                          ),
                                          const SizedBox(height: 16),
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: () => _showUserOrders(context, user),
                                              icon: const Icon(Icons.history, size: 18),
                                              label: const Text('View Order History'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.indigo,
                                                side: const BorderSide(color: Colors.indigo),
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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

  void _confirmDelete(BuildContext context, AdminUserManagementProvider provider, dynamic user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User?'),
        content: Text('Are you sure you want to delete ${user.fullname}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
              final success = await provider.deleteUser(user.id, token: authProvider.currentAdmin?.token);
              
              if (!mounted) return;
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User deleted successfully'), backgroundColor: Colors.green),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.errorMessage), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.indigo[300]),
          const SizedBox(width: 12),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUserOrders(BuildContext context, dynamic user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: ChangeNotifierProvider(
            create: (_) => OrderManagementProvider(),
            child: Consumer<OrderManagementProvider>(
              builder: (context, orderProvider, _) {
                // Initial fetch
                if (!orderProvider.loading && orderProvider.orders.isEmpty && orderProvider.errorMessage.isEmpty) {
                   Future.microtask(() {
                    final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
                    orderProvider.fetchOrders(userId: user.id, token: authProvider.currentAdmin?.token);
                  });
                }

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        border: Border(bottom: BorderSide(color: Colors.black12)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.history, color: Colors.indigo),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${user.fullname}\'s Orders',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: orderProvider.loading
                          ? const Center(child: CircularProgressIndicator())
                          : orderProvider.orders.isEmpty
                              ? const Center(child: Text('No orders found'))
                              : ListView.builder(
                                  controller: scrollController,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: orderProvider.orders.length,
                                  itemBuilder: (context, index) {
                                  // Import OrderCard or redefine needed parts. 
                                  // Assuming OrderCard is available or I can import it.
                                  // Since I can't easily add imports in this tool without full file rewrite context, 
                                  // I will rely on the fact that I need to add the import at the top if it's missing.
                                  // To avoid import errors, I should check if OrderCard is imported. 
                                  // It is NOT imported in the current file.
                                  // So I will just use a simple Card for now or try to add import in a separate call.
                                  // Better: use simple UI here to be safe, or add import first.
                                  // Let's us simple UI for safety.
                                    final order = orderProvider.orders[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      child: ListTile(
                                        title: Text('Order #${order.id}'),
                                        subtitle: Text('${order.productName} (x${order.quantity}) - \$${order.totalPrice}'),
                                        trailing: Chip(
                                          label: Text(order.status, style: TextStyle(color: order.status == 'Delivered' ? Colors.white : Colors.black)),
                                          backgroundColor: order.status == 'Delivered' ? Colors.green : Colors.orange,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
