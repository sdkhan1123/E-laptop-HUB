import 'dart:html' as html;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductHandle extends StatefulWidget {
  const ProductHandle({super.key});

  @override
  State<ProductHandle> createState() => _ProductHandleState();
}

class _ProductHandleState extends State<ProductHandle> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ramController = TextEditingController();
  final _storageController = TextEditingController();
  final _processorController = TextEditingController();
  final _graphicsController = TextEditingController();

  html.File? _imageFile;
  String? _uploadedImageUrl;
  bool _isUploading = false;
  String? _errorMessage;

  String _selectedCategory = 'Asus';
  final List<String> collections = [
    'Hp',
    'Asus',
    'Lenovo',
    'Dell',
  ];

  static const String cloudName = 'dqaslxro1';
  static const String uploadPreset = 'EPROJECT';

  Future<void> _pickImage() async {
    final html.FileUploadInputElement uploadInput =
        html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files.first;
        final previewUrl = html.Url.createObjectUrl(file);

        setState(() {
          _imageFile = file;
          _uploadedImageUrl = previewUrl;
          _errorMessage = null;
        });
      }
    });
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null) {
      setState(() {
        _errorMessage = "No image selected.";
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    final uri =
        Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final formData = html.FormData();
    formData.appendBlob('file', _imageFile!);
    formData.append('upload_preset', uploadPreset);
    formData.append('folder', 'E PROJECT');

    final response = await html.HttpRequest.request(uri.toString(),
        method: 'POST', sendData: formData);
    final responseJson = json.decode(response.responseText!);
    if (responseJson['secure_url'] != null) {
      setState(() {
        _uploadedImageUrl = responseJson['secure_url'];
      });
    } else {
      setState(() {
        _errorMessage = 'Upload failed: ${responseJson['error']}';
      });
    }

    setState(() {
      _isUploading = false;
    });
  }

  Future<void> _uploadData() async {
    if (_imageFile == null ||
        _nameController.text.isEmpty ||
        _priceController.text.isEmpty) {
      setState(() {
        _errorMessage = "Please fill in all fields and upload an image.";
      });
      return;
    }

    await _uploadImage();

    if (_uploadedImageUrl != null) {
      FirebaseFirestore.instance.collection(_selectedCategory).add({
        'name': _nameController.text,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'description': _descriptionController.text,
        'ram': _ramController.text,
        'storage': _storageController.text,
        'processor': _processorController.text,
        'graphics': _graphicsController.text,
        'image': _uploadedImageUrl,
      }).then((value) {
        _clearFields();
      }).catchError((error) {
        setState(() {
          _errorMessage = "Failed to upload data: $error";
        });
      });
    } else {
      setState(() {
        _errorMessage = "Image URL is missing.";
      });
    }
  }

  void _clearFields() {
    _nameController.clear();
    _priceController.clear();
    _descriptionController.clear();
    _ramController.clear();
    _storageController.clear();
    _processorController.clear();
    _graphicsController.clear();

    setState(() {
      _imageFile = null;
      _uploadedImageUrl = null;
    });
  }

  Stream<List<QueryDocumentSnapshot>> _fetchProducts(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  Future<void> _deleteProduct(String productId, String category) async {
    await FirebaseFirestore.instance
        .collection(category)
        .doc(productId)
        .delete()
        .then((_) {
      setState(() {
        _errorMessage = null;
      });
    }).catchError((error) {
      setState(() {
        _errorMessage = "Failed to delete product: $error";
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Product Handle',
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<String>(
              value: _selectedCategory,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
              ),
              dropdownColor: Colors.white,
              items: collections.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
              isExpanded: true,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                color: Colors.black87,
                child: _uploadedImageUrl == null
                    ? const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                color: Colors.white, size: 24),
                            SizedBox(width: 8),
                            Text(
                              "Tap to select an image",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Image.network(
                        _uploadedImageUrl!,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField(_nameController, 'Enter Laptop Name'),
            _buildTextField(_priceController, 'Enter Laptop Price',
                isNumeric: true),
            _buildTextField(_descriptionController, 'Enter Laptop Description'),
            _buildTextField(_ramController, 'Enter Ram'),
            _buildTextField(_storageController, 'Enter Storage'),
            _buildTextField(_processorController, 'Enter Processor'),
            _buildTextField(_graphicsController, 'Enter Graphics Card'),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _uploadData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.upload, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Upload Laptop',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.normal,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 20),
            StreamBuilder<List<QueryDocumentSnapshot>>(
              stream: _fetchProducts(_selectedCategory),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No products available.'));
                }
                final allProducts = snapshot.data!;
                return Column(
                  children: allProducts.map((product) {
                    return ListTile(
                      leading: product['image'] != null
                          ? Image.network(
                              product['image'],
                              width: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image_not_supported, size: 50),
                      title: Text(product['name']),
                      subtitle: Text('Price: \$${product['price']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _deleteProduct(product.id, _selectedCategory);
                        },
                      ),
                      onTap: () {},
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumeric = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
