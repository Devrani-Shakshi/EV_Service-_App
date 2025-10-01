import 'package:flutter/material.dart';
import 'package:vehicalapp/Shopping.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String orderId;
  final double amount;
  final String status;
  final String method;
  final Product product;

  const PaymentSuccessScreen({
    super.key,
    required this.orderId,
    required this.amount,
    required this.status,
    required this.method,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              const Text(
                'Order Placed Successfully!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('Order ID: $orderId'),
              const SizedBox(height: 10),
              Text('Product: ${product.title}'),
              const SizedBox(height: 10),
              Text('Amount Paid: ₹${amount.toStringAsFixed(2)}'),
              const SizedBox(height: 10),
              Text('Payment Method: $method'),
              const SizedBox(height: 10),
              Text('Status: $status'),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
