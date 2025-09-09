import 'package:document/ordersDetail.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DisplayOrder extends StatefulWidget {
  const DisplayOrder({super.key});

  @override
  State<DisplayOrder> createState() => _DisplayOrderState();
}

class _DisplayOrderState extends State<DisplayOrder> {
  List<DocumentSnapshot> _orders = [];

  @override
  void initState() {
    super.initState();
    _getUserOrders();
  }

  void _getUserOrders() async {
    User user = FirebaseAuth.instance.currentUser!;
    QuerySnapshot ordersSnapshot = await FirebaseFirestore.instance
        .collection('Orders')
        .where('userId', isEqualTo: user.uid)
        .get();

    setState(() {
      _orders = ordersSnapshot.docs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Your Orders', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _orders.isEmpty
              ? const Center(child: Text('No orders placed yet.'))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text('Order ${index + 1}'),
                        subtitle: Text('Order ID: ${order.id}'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  OrderDetails(orderId: order.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
