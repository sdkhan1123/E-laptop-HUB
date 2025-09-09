import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageOrders extends StatefulWidget {
  const ManageOrders({super.key});

  @override
  State<ManageOrders> createState() => _ManageOrdersState();
}

class _ManageOrdersState extends State<ManageOrders> {
  late Stream<QuerySnapshot> _ordersStream;

  @override
  void initState() {
    super.initState();

    _ordersStream = FirebaseFirestore.instance.collection('Orders').snapshots();
  }

  void _deleteOrder(String orderId) {
    FirebaseFirestore.instance
        .collection('Orders')
        .doc(orderId)
        .delete()
        .then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order deleted successfully')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete order: $error')),
      );
    });
  }

  void _updateOrderStatus(String orderId, String newStatus) {
    FirebaseFirestore.instance
        .collection('Orders')
        .doc(orderId)
        .update({'status': newStatus}).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated successfully')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $error')),
      );
    });
  }

  void _showStatusUpdateDialog(String orderId, String currentStatus) {
    String newStatus = currentStatus;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Order Status'),
              content: DropdownButton<String>(
                value: newStatus,
                onChanged: (value) {
                  setDialogState(() {
                    newStatus = value!;
                  });
                },
                items: ['Pending', 'Shipped', 'Delivered', 'Cancelled']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (newStatus != currentStatus) {
                      _updateOrderStatus(orderId, newStatus);
                    }
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Order List',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _ordersStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error fetching orders'));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (ctx, index) {
              final order = orders[index];
              final orderId = order.id;
              final totalPrice = order['totalPrice'];
              final status = order['status'] ?? 'Pending';

              return ListTile(
                title: Text('Order ID: $orderId'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total: \$${totalPrice.toString()}'),
                    Text('Status: $status'),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'Delete') {
                      _deleteOrder(orderId);
                    } else if (value == 'Update Status') {
                      _showStatusUpdateDialog(orderId, status);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'Update Status',
                      child: Text('Update Status'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'Delete',
                      child: Text('Delete Order'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
