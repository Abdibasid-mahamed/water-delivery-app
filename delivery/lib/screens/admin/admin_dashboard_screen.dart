import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/admin/admin_auth_provider.dart';
import '../../providers/admin/analytics_provider.dart';
import '../../providers/admin/order_management_provider.dart';
import '../../providers/admin/user_management_provider.dart';
import '../../widgets/admin/stat_card.dart';
import '../../widgets/admin/order_card.dart';
import 'order_management_screen.dart';
import 'product_management_screen.dart';
import 'user_management_screen.dart';
import 'admin_login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Function(int)? onTabSelected;
  const AdminDashboardScreen({super.key, this.onTabSelected});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {  
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    Future.microtask(() {
      final authProvider = Provider.of<AdminAuthProvider>(context, listen: false);
      final token = authProvider.currentAdmin?.token;
      Provider.of<AnalyticsProvider>(context, listen: false).fetchAnalytics(token: token);
      Provider.of<OrderManagementProvider>(context, listen: false).fetchOrders(token: token);
      Provider.of<AdminUserManagementProvider>(context, listen: false).fetchUsers(token: token);
    });
  }

  void _logout() {
    Provider.of<AdminAuthProvider>(context, listen: false).logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AdminAuthProvider>(context);
    final analyticsProvider = Provider.of<AnalyticsProvider>(context);
    final orderProvider = Provider.of<OrderManagementProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: analyticsProvider.loading && analyticsProvider.analytics == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _refreshData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Header
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          radius: 25,
                          child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'System Dashboard',
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                            ),
                            Text(
                              'Hello, ${authProvider.currentAdmin?.name ?? "Admin"}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    // Statistics Grid
                    if (analyticsProvider.analytics != null) ...[
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                        children: [
                          StatCard(
                            title: 'Total Revenue',
                            value: '\$${analyticsProvider.analytics!.totalRevenue.toStringAsFixed(2)}',
                            icon: Icons.account_balance_wallet,
                            color: Colors.indigo,
                          ),
                          StatCard(
                            title: 'Active Users',
                            value: analyticsProvider.analytics!.totalUsers.toString(),
                            icon: Icons.people_alt,
                            color: Colors.teal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Order Summary & Quick Chart
                    if (analyticsProvider.analytics != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Satisfaction',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                SizedBox(
                                  height: 120,
                                  width: 120,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 0,
                                      centerSpaceRadius: 35,
                                      sections: [
                                        PieChartSectionData(
                                          color: Colors.orange,
                                          value: analyticsProvider.analytics!.pendingOrders.toDouble(),
                                          title: '',
                                          radius: 12,
                                        ),
                                        PieChartSectionData(
                                          color: Colors.green,
                                          value: (analyticsProvider.analytics!.totalOrders - 
                                                  analyticsProvider.analytics!.pendingOrders).toDouble(),
                                          title: '',
                                          radius: 12,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 30),
                                Expanded(
                                  child: Column(
                                    children: [
                                      _buildChartLegend('Pending', Colors.orange, analyticsProvider.analytics!.pendingOrders),
                                      const SizedBox(height: 12),
                                      _buildChartLegend('Delivered', Colors.green, analyticsProvider.analytics!.totalOrders - analyticsProvider.analytics!.pendingOrders),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    
                    const SizedBox(height: 30),

                    // Quick Shortcuts
                    const Text(
                      'Management Tools',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildShortcut(context, 'Orders', Icons.shopping_basket, Colors.blue, 1),
                          _buildShortcut(context, 'Products', Icons.inventory_2, Colors.orange, 2),
                          _buildShortcut(context, 'Users', Icons.supervisor_account, Colors.purple, 3),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                    
                    // Recent Users Feed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Newly Joined Users',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        TextButton(
                          onPressed: () => widget.onTabSelected?.call(3),
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Consumer<AdminUserManagementProvider>(
                      builder: (context, provider, _) {
                        if (provider.loading && provider.users.isEmpty) {
                          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
                        }
                        
                        final users = provider.users.where((u) => u.role != 'admin').take(3).toList();
                        if (users.isEmpty) {
                          return const Card(child: ListTile(title: Text('No new users yet')));
                        }

                        return Column(
                          children: users.map((user) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.indigo.withOpacity(0.1),
                                child: Text(user.fullname[0].toUpperCase(), style: const TextStyle(color: Colors.indigo)),
                              ),
                              title: Text(user.fullname, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(user.email),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                              onTap: () => widget.onTabSelected?.call(3),
                            ),
                          )).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 30),
                    
                    // Recent Orders Feed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Orders',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        TextButton(
                          onPressed: () => widget.onTabSelected?.call(1),
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    Consumer<OrderManagementProvider>(
                      builder: (context, provider, _) {
                        if (provider.loading && provider.orders.isEmpty) {
                          return const Center(child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ));
                        }
                        
                        final orders = provider.orders.take(5).toList();
                        if (orders.isEmpty) {
                          return _buildEmptyOrders();
                        }

                        return Column(
                          children: orders.map((order) => OrderCard(
                            order: order,
                            onUpdateStatus: order.status == 'Pending' ? () async {
                              final token = Provider.of<AdminAuthProvider>(context, listen: false).currentAdmin?.token;
                              final success = await provider.updateOrderStatus(order.id, 'Delivered', token: token);
                              if (success) _refreshData();
                            } : null,
                          )).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildChartLegend(String label, Color color, int count) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        const Spacer(),
        Text(count.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildShortcut(BuildContext context, String label, IconData icon, Color color, int index) {
    return GestureDetector(
      onTap: () => widget.onTabSelected?.call(index),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text('No orders yet', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }
}
