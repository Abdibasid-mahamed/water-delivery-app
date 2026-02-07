import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';
import 'order_success_screen.dart';

class OrderScreen extends StatefulWidget {
  final VoidCallback? onOrderPlaced;

  const OrderScreen({super.key, this.onOrderPlaced});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _selectedPaymentMethod = 'Cash on Delivery';

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final orders = orderProvider.orders;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text(
              "My Shopping Cart",
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: orders.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          ...orders.map((item) => _buildOrderTile(
                                context,
                                item,
                                orderProvider,
                              )),
                          const SizedBox(height: 10),
                          _buildPaymentSection(),
                        ],
                      ),
                    ),
                    _buildSummarySection(context, orderProvider),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_basket_outlined,
                size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              "Dambiishu waa maran tahay!",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );

  Widget _buildPaymentSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Payment Method",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(Icons.money, "Cash on Delivery"),
          _buildPaymentOption(Icons.phone_android, "EVC Plus / Mobile Money"),
          _buildPaymentOption(Icons.credit_card, "Credit / Debit Card"),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(IconData icon, String method) {
    bool isSelected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = method),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? const Color(0xFF006D5B) : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? const Color(0xFF006D5B).withOpacity(0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? const Color(0xFF006D5B) : Colors.grey),
            const SizedBox(width: 12),
            Text(
              method,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF006D5B) : Colors.black,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF006D5B)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTile(
      BuildContext context, OrderItemModel item, OrderProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: item.image.startsWith('uploads/')
                ? Image.network(
                    "${ApiService.hostUrl}${item.image}",
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.water_drop,
                      size: 40,
                      color: Color(0xFF006D5B),
                    ),
                  )
                : (item.image.startsWith('http')
                    ? Image.network(
                        item.image,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.water_drop,
                          size: 40,
                          color: Color(0xFF006D5B),
                        ),
                      )
                    : Image.asset(
                        item.image,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.water_drop,
                          size: 40,
                          color: Color(0xFF006D5B),
                        ),
                      )),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "\$${(item.price * item.quantity).toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: const Color(0xFF006D5B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () => provider.increaseQuantity(item.id),
                icon: const Icon(Icons.add_circle, color: Color(0xFF006D5B)),
              ),
              Text("${item.quantity}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                onPressed: () => provider.decreaseQuantity(item.id),
                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, OrderProvider provider) =>
      Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Payment",
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                  Text(
                    "\$${provider.totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF006D5B)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () async {
                    // Capture order details before placing order (since placeOrder might clear them)
                    final orderItems =
                        List<OrderItemModel>.from(provider.orders);
                    final totalAmount = provider.totalAmount;
                    final paymentMethod = _selectedPaymentMethod;

                    final success = await provider.placeOrder(context);
                    if (success) {
                      if (mounted) {
                        // Navigate to Success Receipt Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderSuccessScreen(
                              orderItems: orderItems,
                              totalAmount: totalAmount,
                              paymentMethod: paymentMethod,
                            ),
                          ),
                        );

                        // Callback to HomeScreen (to switch tab behind the success screen)
                        widget.onOrderPlaced?.call();
                      }
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to process payment"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006D5B),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: provider.loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Pay Now & Order",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
}
