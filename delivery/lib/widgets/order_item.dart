import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderItem extends StatelessWidget {
  final OrderItemModel order;

  const OrderItem({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.water_drop, color: Colors.blue),
      title: Text(order.name),
      subtitle: Text(
          "Qty: ${order.quantity}  |  \$${(order.price * order.quantity).toStringAsFixed(2)}"),
    );
  }
}
