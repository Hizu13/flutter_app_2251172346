import 'package:cloud_firestore/cloud_firestore.dart';

class DummyData {
  static Future<void> generateData() async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    // Tạo 15 Products
    for (int i = 1; i <= 15; i++) {
      var docRef = firestore.collection('products').doc();
      batch.set(docRef, {
        'name': 'Sản phẩm mẫu $i',
        'description': 'Mô tả chi tiết cho sản phẩm $i',
        'price': i * 10000 + 50000,
        'category': i % 2 == 0 ? 'Electronics' : 'Clothing',
        'brand': 'Brand $i',
        'stock': 100, // Stock mặc định
        'imageUrl': '',
        'rating': 4.5,
        'reviewCount': 10,
        'isAvailable': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // Tạo 5 Customers
    for (int i = 1; i <= 5; i++) {
      var docRef = firestore.collection('customers').doc('user$i@test.com');
      batch.set(docRef, {
        'email': 'user$i@test.com',
        'fullName': 'Khách hàng $i',
        'city': 'Hanoi',
      });
    }

    await batch.commit();
    print("Đã tạo xong dữ liệu mẫu!");
  }
  // Thêm vào trong class DummyData cũ
static Future<void> createAdminAccount() async {
  final firestore = FirebaseFirestore.instance;
  
  try {
    // Tạo tài khoản Admin cứng
    String adminEmail = "admin@shop.com";
    
    await firestore.collection('customers').doc(adminEmail).set({
      'email': adminEmail,
      'fullName': 'Super Admin',
      'phoneNumber': '0909000111',
      'address': 'Trụ sở chính',
      'city': 'Hà Nội',
      'postalCode': '10000',
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'role': 'admin', // QUAN TRỌNG: set là admin
    });

    print("--- ĐÃ TẠO TÀI KHOẢN ADMIN: $adminEmail ---");
  } catch (e) {
    print("Lỗi tạo admin: $e");
    throw e;
  }
}
}