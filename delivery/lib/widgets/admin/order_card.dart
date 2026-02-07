import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/admin/order_model.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onUpdateStatus;

  const OrderCard({
    super.key,
    required this.order,
    this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.person, 'Customer', order.userName),
            _buildInfoRow(Icons.email, 'Email', order.userEmail),
            _buildInfoRow(Icons.phone, 'Phone', order.userPhone),
            _buildInfoRow(Icons.shopping_bag, 'Product', order.productName),
            _buildInfoRow(Icons.numbers, 'Quantity', order.quantity.toString()),
            _buildInfoRow(
              Icons.attach_money,
              'Total',
              '\$${order.totalPrice.toStringAsFixed(2)}',
              valueColor: Colors.green[700],
            ),
            _buildInfoRow(
              Icons.access_time,
              'Date',
              DateFormat('MMM dd, yyyy HH:mm').format(order.createdAt),
            ),
            if (order.status == 'Pending' && onUpdateStatus != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onUpdateStatus,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Mark as Delivered'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final bool isDelivered = order.status == 'Delivered';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDelivered ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDelivered ? Colors.green : Colors.orange,
        ),
      ),
      child: Text(
        order.status,
        style: TextStyle(
          color: isDelivered ? Colors.green[700] : Colors.orange[700],
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
