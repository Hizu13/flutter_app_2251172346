import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../repositories/order_repository.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _isLoading = false;

  // Hàm xử lý hủy đơn
  Future<void> _cancelOrder() async {
    // Hiện hộp thoại xác nhận
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận hủy"),
        content: const Text("Bạn có chắc chắn muốn hủy đơn hàng này không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Không")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Có, Hủy đơn", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await OrderRepository().updateOrderStatus(widget.order.id, 'cancelled');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã hủy đơn hàng thành công!")));
        Navigator.pop(context); // Quay về màn hình danh sách
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text("Chi tiết đơn hàng")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thông tin chung
            _buildSectionTitle("Thông tin đơn hàng"),
            Text("Mã đơn: ${order.id}"),
            Text("Ngày đặt: ${dateFormat.format(order.orderDate)}"),
            const SizedBox(height: 5),
            Row(children: [
              const Text("Trạng thái: "),
              Text(order.status.toUpperCase(), 
                   style: TextStyle(fontWeight: FontWeight.bold, 
                   color: order.status == 'cancelled' ? Colors.red : Colors.green)),
            ]),
            const Divider(height: 30),

            // 2. Thông tin giao hàng
            _buildSectionTitle("Địa chỉ & Thanh toán"),
            Text("Người nhận: (Bạn)"), // Có thể lấy từ User info nếu cần
            Text("Địa chỉ: ${order.shippingAddress}"),
            Text("Thanh toán: ${order.paymentMethod}"),
            const Divider(height: 30),

            // 3. Danh sách sản phẩm
            _buildSectionTitle("Sản phẩm"),
            ...order.items.map((item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 50, height: 50, color: Colors.grey[200],
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              title: Text(item['productName']),
              subtitle: Text("${fmt.format(item['price'])} x ${item['quantity']}"),
              trailing: Text(fmt.format(item['price'] * item['quantity'])),
            )),
            const Divider(),

            // 4. Tổng tiền
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Tạm tính:"), Text(fmt.format(order.subtotal)),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Phí vận chuyển:"), Text(fmt.format(order.shippingFee)),
            ]),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("TỔNG CỘNG:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(fmt.format(order.total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
            ]),
            
            const SizedBox(height: 40),

            // 5. Nút Hủy đơn (Chỉ hiện khi pending)
            if (order.status == 'pending')
              SizedBox(
                width: double.infinity,
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _cancelOrder,
                      icon: const Icon(Icons.cancel),
                      label: const Text("HỦY ĐƠN HÀNG NÀY"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
    );
  }
}