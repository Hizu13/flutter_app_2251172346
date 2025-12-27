import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // 1. TẠO ĐƠN HÀNG (Khắc phục lỗi "Reads must be before Writes")
  // ---------------------------------------------------------------------------
  Future<void> createOrder(OrderModel order) async {
    return _firestore.runTransaction((transaction) async {
      // --- GIAI ĐOẠN 1: ĐỌC TẤT CẢ DỮ LIỆU TRƯỚC (READS) ---
      // Firebase bắt buộc: Phải đọc xong hết mới được ghi.
      
      List<DocumentSnapshot> productSnapshots = [];
      
      for (var item in order.items) {
        DocumentReference productRef = _firestore.collection('products').doc(item['productId']);
        DocumentSnapshot snapshot = await transaction.get(productRef);
        productSnapshots.add(snapshot);
      }

      // --- GIAI ĐOẠN 2: KIỂM TRA VÀ GHI DỮ LIỆU (WRITES) ---
      // Bây giờ mới bắt đầu trừ kho và lưu đơn hàng
      
      for (int i = 0; i < productSnapshots.length; i++) {
        DocumentSnapshot snapshot = productSnapshots[i];
        Map<String, dynamic> item = order.items[i];
        String productName = item['productName'] ?? 'Sản phẩm';

        // A. Kiểm tra sản phẩm còn tồn tại không
        if (!snapshot.exists) {
          throw Exception("Sản phẩm '$productName' không còn tồn tại trên hệ thống!");
        }

        // B. Kiểm tra số lượng tồn kho
        // Ép kiểu dynamic sang int để tránh lỗi
        int currentStock = (snapshot.get('stock') as num).toInt();
        int quantityRequest = (item['quantity'] as num).toInt();

        if (currentStock < quantityRequest) {
          throw Exception("Sản phẩm '$productName' không đủ hàng (Chỉ còn: $currentStock)!");
        }

        // C. Trừ kho (Update)
        transaction.update(snapshot.reference, {'stock': currentStock - quantityRequest});
      }

      // D. Cuối cùng: Tạo đơn hàng mới
      DocumentReference orderRef = _firestore.collection('orders').doc();
      
      // Lưu orderModel thành Map
      transaction.set(orderRef, order.toMap());
    });
  }

  // ---------------------------------------------------------------------------
  // 2. CẬP NHẬT TRẠNG THÁI (Xử lý Hoàn kho khi Hủy đơn)
  // ---------------------------------------------------------------------------
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    // Nếu trạng thái mới là "cancelled" (Hủy) -> Phải cộng lại kho
    if (newStatus == 'cancelled') {
      return _firestore.runTransaction((transaction) async {
        DocumentReference orderRef = _firestore.collection('orders').doc(orderId);
        DocumentSnapshot orderSnap = await transaction.get(orderRef);

        if (!orderSnap.exists) throw Exception("Đơn hàng không tồn tại!");

        List<dynamic> items = orderSnap.get('items');

        // Cộng lại kho cho từng sản phẩm
        for (var item in items) {
          DocumentReference productRef = _firestore.collection('products').doc(item['productId']);
          
          // Dùng FieldValue.increment để cộng dồn an toàn, không cần đọc trước
          transaction.update(productRef, {
            'stock': FieldValue.increment(item['quantity'])
          });
        }

        // Cập nhật trạng thái đơn hàng thành 'cancelled'
        transaction.update(orderRef, {'status': newStatus});
      });
    } else {
      // Nếu là các trạng thái khác (đang giao, hoàn thành...) thì update bình thường
      await _firestore.collection('orders').doc(orderId).update({'status': newStatus});
    }
  }

  // ---------------------------------------------------------------------------
  // 3. LẤY DANH SÁCH ĐƠN HÀNG (Real-time Stream)
  // ---------------------------------------------------------------------------
 Stream<List<OrderModel>> getOrders(String customerId) {
  return _firestore
      .collection('orders')
      .where('customerId', isEqualTo: customerId)
      // .orderBy('orderDate', descending: true) <--- TẠM THỜI COMMENT DÒNG NÀY LẠI
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
      });
}
}