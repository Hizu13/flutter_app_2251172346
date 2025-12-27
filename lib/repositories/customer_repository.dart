import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'customers';

  // 1. Thêm Customer (3 điểm)
  Future<void> addCustomer(CustomerModel customer) async {
    // Dùng set với ID tự chọn (thường là email hoặc uid)
    await _firestore.collection(collection).doc(customer.id).set(customer.toMap());
  }

  // 2. Lấy Customer theo ID (2 điểm)
  Future<CustomerModel?> getCustomerById(String id) async {
    DocumentSnapshot doc = await _firestore.collection(collection).doc(id).get();
    if (doc.exists) {
      return CustomerModel.fromSnapshot(doc);
    }
    return null;
  }

  // 3. Lấy tất cả Customers (2 điểm)
  Stream<List<CustomerModel>> getAllCustomers() {
    return _firestore.collection(collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => CustomerModel.fromSnapshot(doc)).toList();
    });
  }

  // 4. Cập nhật Customer (3 điểm)
  Future<void> updateCustomer(CustomerModel customer) async {
    await _firestore.collection(collection).doc(customer.id).update(customer.toMap());
  }

  // 5. Xóa Customer (2 điểm) - Logic quan trọng
  Future<void> deleteCustomer(String customerId) async {
    // Bước A: Kiểm tra xem user có đơn hàng đang xử lý không?
    // Các trạng thái coi là "đang xử lý": pending, confirmed, shipping, processing
    final activeOrders = await _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: ['pending', 'confirmed', 'shipping', 'processing'])
        .get();

    if (activeOrders.docs.isNotEmpty) {
      // Nếu tìm thấy đơn hàng -> Chặn xóa và báo lỗi
      throw Exception("Không thể xóa: Khách hàng đang có ${activeOrders.docs.length} đơn hàng chưa hoàn tất!");
    }

    // Bước B: Nếu an toàn thì xóa
    await _firestore.collection(collection).doc(customerId).delete();
  }
}