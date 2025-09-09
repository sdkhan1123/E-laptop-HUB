import 'package:document/addCart.dart';
import 'package:document/modelCart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LaptopDetail extends StatelessWidget {
  final String name;
  final double price;
  final String description;
  final String ram;
  final String storage;
  final String processor;
  final String graphics;
  final String imageUrl;

  const LaptopDetail({
    super.key,
    required this.name,
    required this.price,
    required this.description,
    required this.ram,
    required this.storage,
    required this.processor,
    required this.graphics,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          name,
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              _buildDetailSection(description, Icons.description, context),
              _buildDetailSection(ram, Icons.memory, context),
              _buildDetailSection(storage, Icons.storage, context),
              _buildDetailSection(processor, Icons.coffee, context),
              _buildDetailSection(graphics, Icons.computer, context),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  final product = {
                    'name': name,
                    'price': price,
                    'description': description,
                    'ram': ram,
                    'storage': storage,
                    'processor': processor,
                    'graphics': graphics,
                    'imageUrl': imageUrl,
                  };

                  Provider.of<CartCode>(context, listen: false)
                      .addItem(product);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddCart(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32.0, vertical: 14.0),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                icon: const Icon(
                  Icons.shopping_cart,
                  size: 24.0,
                  color: Colors.white,
                ),
                label: const Text(
                  'Add to Cart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(
      String value, IconData icon, BuildContext context) {
    final double containerWidth = MediaQuery.of(context).size.width * 0.85;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        width: containerWidth,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
