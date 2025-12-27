import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartItem {
  final String productId;
  final String name;
  final double price;
  int quantity;

  CartItem({required this.productId, required this.name, required this.price, required this.quantity});

  Map<String, dynamic> toMap() => {
    'productId': productId, 'productName': name, 'quantity': quantity, 'price': price
  };
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, item) => total += item.price * item.quantity);
    return total;
  }

  void addItem(ProductModel product) {
    if (_items.containsKey(product.id)) {
      _items.update(product.id, (existing) => CartItem(
        productId: existing.productId, name: existing.name,
        price: existing.price, quantity: existing.quantity + 1,
      ));
    } else {
      _items.putIfAbsent(product.id, () => CartItem(
        productId: product.id, name: product.name,
        price: product.price, quantity: 1,
      ));
    }
    notifyListeners();
  }

void decreaseItem(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      // Nếu số lượng > 1 thì trừ đi 1
      _items.update(productId, (existing) => CartItem(
        productId: existing.productId,
        name: existing.name,
        price: existing.price,
        quantity: existing.quantity - 1,
      ));
    } else {
      // Nếu còn 1 mà bấm trừ thì xóa luôn (Tuỳ logic, ở đây mình chọn xóa luôn cho tiện)
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}