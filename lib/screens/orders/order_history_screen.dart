import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/order_repository.dart';
import '../../models/order_model.dart';
import 'order_detail_screen.dart'; // Import màn hình chi tiết

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text("Lịch sử đơn hàng")),
      body: userId == null 
          ? const Center(child: Text("Vui lòng đăng nhập"))
          : StreamBuilder<List<OrderModel>>(
              stream: OrderRepository().getOrders(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Chưa có đơn hàng nào"));
                }

                final orders = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) {
                    final order = orders[i];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: InkWell(
                        onTap: () {
                          // Chuyển sang màn hình chi tiết
                          Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order))
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Mã: ...${order.id.substring(order.id.length > 6 ? order.id.length - 6 : 0)}", 
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                  _buildStatusBadge(order.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text("Ngày: ${dateFormat.format(order.orderDate)}"),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("${order.items.length} sản phẩm"),
                                  Text(fmt.format(order.total), 
                                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // Widget hiển thị màu sắc trạng thái
  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'pending':
        color = Colors.orange; text = "Chờ xử lý"; break;
      case 'confirmed':
        color = Colors.blue; text = "Đã xác nhận"; break;
      case 'shipping':
        color = Colors.blueAccent; text = "Đang giao"; break;
      case 'delivered':
        color = Colors.green; text = "Giao thành công"; break;
      case 'cancelled':
        color = Colors.red; text = "Đã hủy"; break;
      default:
        color = Colors.grey; text = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}