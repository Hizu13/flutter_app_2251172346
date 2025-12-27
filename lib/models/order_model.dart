import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String customerId;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double shippingFee;
  final double total;
  final DateTime orderDate;
  final String status;
  final String shippingAddress;
  final String paymentMethod;
  final String paymentStatus;

  OrderModel({
    required this.id, required this.customerId, required this.items,
    required this.subtotal, required this.shippingFee, required this.total,
    required this.orderDate, required this.status, required this.shippingAddress,
    required this.paymentMethod, required this.paymentStatus,
  });

  factory OrderModel.fromSnapshot(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      items: List<Map<String, dynamic>>.from(data['items'] ?? []),
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      shippingFee: (data['shippingFee'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      orderDate: (data['orderDate'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      shippingAddress: data['shippingAddress'] ?? '',
      paymentMethod: data['paymentMethod'] ?? 'Tiền mặt',
      paymentStatus: data['paymentStatus'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId, 'items': items,
      'subtotal': subtotal, 'shippingFee': shippingFee, 'total': total,
      'orderDate': Timestamp.fromDate(orderDate), 'status': status,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod, 'paymentStatus': paymentStatus,
    };
  }
}