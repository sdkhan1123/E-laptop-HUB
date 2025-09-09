import 'package:flutter/material.dart';

class CartCode extends ChangeNotifier {
  final List<Map<String, dynamic>> _cartItems = [];

  List<Map<String, dynamic>> get cartItems => _cartItems;

  void addItem(Map<String, dynamic> product) {
    final index =
        _cartItems.indexWhere((item) => item['name'] == product['name']);
    if (index >= 0) {
      _cartItems[index]['quantity']++;
    } else {
      _cartItems.add({
        ...product,
        'quantity': 1,
      });
    }
    notifyListeners();
  }

  void increaseQuantity(int index) {
    _cartItems[index]['quantity']++;
    notifyListeners();
  }

  void decreaseQuantity(int index) {
    if (_cartItems[index]['quantity'] > 1) {
      _cartItems[index]['quantity']--;
      notifyListeners();
    }
  }

  void removeItem(int index) {
    _cartItems.removeAt(index);
    notifyListeners();
  }

  double get totalPrice {
    return _cartItems.fold(0.0, (sum, item) {
      return sum + (item['price'] * item['quantity']);
    });
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
