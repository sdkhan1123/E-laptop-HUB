import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:document/laptopDetail.dart';
import 'package:flutter/material.dart';

class Lenovo extends StatefulWidget {
  const Lenovo({super.key});

  @override
  State<Lenovo> createState() => _LenovoState();
}

class _LenovoState extends State<Lenovo> {
  String selectedFilter = 'Lenovo';

  final List<String> filterOptions = [
    'Lenovo Laptops',
    'Price: Low to High',
    'Price: High to Low',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lenovo Laptops',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune, color: Colors.black),
            onSelected: (value) {
              setState(() {
                selectedFilter = value;
              });
            },
            color: Colors.black,
            elevation: 2,
            itemBuilder: (context) => filterOptions
                .map(
                  (option) => PopupMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection('Lenovo').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No products available.'));
                  }

                  var products = snapshot.data!.docs;

                  products = _applyFilter(products);

                  return ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product =
                          products[index].data() as Map<String, dynamic>;
                      final imageUrl = product['image'] ?? '';
                      final name = product['name'] ?? 'No name';
                      final price = product['price'] ?? 0.0;
                      final description =
                          product['description'] ?? 'No description available';
                      final ram = product['ram'] ?? 'No RAM info available';
                      final storage =
                          product['storage'] ?? 'No storage info available';
                      final processor =
                          product['processor'] ?? 'No processor info available';
                      final graphics =
                          product['graphics'] ?? 'No graphics info available';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Card(
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          color: Colors.white,
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.zero,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          top: 16.0, left: 16.0, right: 16.0),
                                      child: imageUrl.isNotEmpty
                                          ? Image.network(
                                              imageUrl,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            )
                                          : const Icon(Icons.image, size: 150),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.description,
                                              color: Colors.black54,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(
                                              width: 200,
                                              child: Text(
                                                description,
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 14,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '\$${price.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: const BoxDecoration(
                                    color: Colors.orange,
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.info,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LaptopDetail(
                                            name: name,
                                            price: price,
                                            description: description,
                                            ram: ram,
                                            storage: storage,
                                            processor: processor,
                                            graphics: graphics,
                                            imageUrl: imageUrl,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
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

  List<QueryDocumentSnapshot> _applyFilter(
      List<QueryDocumentSnapshot> products) {
    // Switch case to handle different filter selections
    switch (selectedFilter) {
      // If the selected filter is 'Price: Low to High'
      case 'Price: Low to High':
        // Sorting the products by price in ascending order (low to high)
        products
            .sort((a, b) => (a['price'] ?? 0.0).compareTo(b['price'] ?? 0.0));
        break;
      // If the selected filter is 'Price: High to Low'
      case 'Price: High to Low':
        // Sorting the products by price in descending order (high to low)
        products
            .sort((a, b) => (b['price'] ?? 0.0).compareTo(a['price'] ?? 0.0));
        break;
      // Default case when no filter is selected or an unrecognized filter is chosen
      default:
        break;
    }
    // Returning the sorted list of products
    return products;
  }
}
