import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/order_repository.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void _showCheckoutBottomSheet(BuildContext context, CartProvider cart) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      builder: (ctx) => CheckoutForm(cart: cart),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(title: const Text("Giỏ hàng")),
      body: Column(children: [
        Expanded(child: cart.items.isEmpty ? const Center(child: Text("Trống")) : ListView.builder(
          itemCount: cart.items.length,
          itemBuilder: (ctx, i) {
            var item = cart.items.values.toList()[i];
            var mockProduct = ProductModel(id: item.productId, name: item.name, price: item.price, category: '', brand: '', stock: 999, imageUrl: '', rating: 0, description: '');
            return Card(
              child: ListTile(
                title: Text(item.name),
                subtitle: Text("Tổng: ${fmt.format(item.price * item.quantity)}"),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.remove_circle), onPressed: () => cart.decreaseItem(item.productId)),
                  Text("${item.quantity}"),
                  IconButton(icon: const Icon(Icons.add_circle), onPressed: () => cart.addItem(mockProduct)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => cart.removeItem(item.productId)),
                ]),
              ),
            );
          },
        )),
        Padding(padding: const EdgeInsets.all(16.0), child: ElevatedButton(
          onPressed: cart.items.isEmpty ? null : () => _showCheckoutBottomSheet(context, cart),
          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
          child: Text("ĐẶT HÀNG (${fmt.format(cart.totalAmount)})"),
        ))
      ]),
    );
  }
}

class CheckoutForm extends StatefulWidget {
  final CartProvider cart;
  const CheckoutForm({super.key, required this.cart});
  @override
  State<CheckoutForm> createState() => _CheckoutFormState();
}

class _CheckoutFormState extends State<CheckoutForm> {
  final _addressController = TextEditingController(text: "Đại học Công nghiệp Hà Nội");
  String _paymentMethod = "Tiền mặt";
  bool _isLoading = false;

  Future<void> _submitOrder() async {
    final user = Provider.of<AuthProvider>(context, listen: false).userId;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng đăng nhập lại!")));
      return;
    }
    setState(() => _isLoading = true);
    try {
      double subtotal = widget.cart.totalAmount;
      double shipping = 30000;
      final order = OrderModel(
        id: '', customerId: user, items: widget.cart.items.values.map((e) => e.toMap()).toList(),
        subtotal: subtotal, shippingFee: shipping, total: subtotal + shipping,
        orderDate: DateTime.now(), status: 'pending', shippingAddress: _addressController.text,
        paymentMethod: _paymentMethod, paymentStatus: 'pending',
      );
      await OrderRepository().createOrder(order);
      widget.cart.clear();
      if(mounted) {
        Navigator.pop(context); Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đặt hàng thành công!"), backgroundColor: Colors.green));
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red));
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text("Xác nhận đơn hàng", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextField(controller: _addressController, decoration: const InputDecoration(labelText: "Địa chỉ")),
        DropdownButtonFormField(value: _paymentMethod, items: ["Tiền mặt", "Thẻ", "CK"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => _paymentMethod = v!),
        const SizedBox(height: 20),
        if(_isLoading) const CircularProgressIndicator() else ElevatedButton(onPressed: _submitOrder, child: const Text("HOÀN TẤT"))
      ]),
    );
  }
}