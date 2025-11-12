import 'package:flutter/material.dart';

class OrderCancelDialog extends StatelessWidget {
  final String orderId;
  final VoidCallback onConfirm;

  const OrderCancelDialog({
    super.key,
    required this.orderId,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel Order'),
      content: const Text(
        'Are you sure you want to cancel this order? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('No, Keep Order'),
        ),
        ElevatedButton(
          onPressed: () {
            onConfirm();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text('Yes, Cancel Order'),
        ),
      ],
    );
  }
}


