import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDetails extends StatelessWidget {
  final String orderId;

  const OrderDetails({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order Details',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.white,
      body: FutureBuilder<DocumentSnapshot>(
        future:
            FirebaseFirestore.instance.collection('Orders').doc(orderId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Order not found.'));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          List items = orderData['items'] ?? [];
          double totalPrice = orderData['totalPrice'] ?? 0.0;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order ID: $orderId',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Text('Shipping Address: ${orderData['address']}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Text(
                    'Payment Method: ************${orderData['cardNumber']?.substring(12)}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Text('Order Items',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      var item = items[index];
                      return ListTile(
                        title: Text(item['name']),
                        subtitle: Text(
                            'Price: \$${item['price']} x ${item['quantity']}'),
                        trailing: Text('\$${item['total']}'),
                      );
                    },
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total: ',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text('\$${totalPrice.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
