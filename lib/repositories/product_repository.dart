import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'products';

  // ===========================================================================
  // 1. LẤY TẤT CẢ SẢN PHẨM (Real-time Stream)
  // Điểm cộng: Xử lý lỗi từng item để không crash cả list nếu 1 item bị lỗi
  // ===========================================================================
  Stream<List<ProductModel>> getAllProducts() {
    return _firestore.collection(collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        try {
          return ProductModel.fromSnapshot(doc);
        } catch (e) {
          // Log lỗi để debug nhưng không throw ra ngoài UI
          print("Lỗi parse data sản phẩm ${doc.id}: $e");
          return null; 
        }
      })
      // Lọc bỏ những item bị null (do lỗi parse ở trên)
      .where((item) => item != null)
      .cast<ProductModel>()
      .toList();
    });
  }

  // ===========================================================================
  // 2. LẤY SẢN PHẨM THEO ID
  // ===========================================================================
  Future<ProductModel?> getProductById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return ProductModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      print("Error getting product by ID: $e");
      return null;
    }
  }

  // ===========================================================================
  // 3. TÌM KIẾM SẢN PHẨM (Search)
  // Logic: Lấy hết về và lọc tại Client (Do Firestore không hỗ trợ like %...%)
  // ===========================================================================
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      if (query.isEmpty) return [];

      String term = query.toLowerCase();
      
      // Lấy snapshot 1 lần (Future)
      QuerySnapshot snapshot = await _firestore.collection(collection).get();

      // Lọc
      return snapshot.docs.map((doc) {
        try {
          return ProductModel.fromSnapshot(doc);
        } catch (e) {
          return null;
        }
      })
      .where((item) => item != null)
      .cast<ProductModel>()
      .where((p) {
        // Tìm trong Tên OR Mô tả OR Thương hiệu
        return p.name.toLowerCase().contains(term) ||
               p.description.toLowerCase().contains(term) ||
               p.brand.toLowerCase().contains(term);
      }).toList();

    } catch (e) {
      print("Error searching products: $e");
      return [];
    }
  }

  // ===========================================================================
  // 4. LỌC THEO DANH MỤC (Filter Category)
  // ===========================================================================
  Stream<List<ProductModel>> getProductsByCategory(String? category) {
    // Nếu category null hoặc rỗng hoặc là "Tất cả" -> Trả về hàm lấy hết
    if (category == null || category.isEmpty || category == "Tất cả") {
      return getAllProducts();
    }

    return _firestore
        .collection(collection)
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            try {
              return ProductModel.fromSnapshot(doc);
            } catch (e) {
              return null;
            }
          })
          .where((item) => item != null)
          .cast<ProductModel>()
          .toList();
        });
  }

  // ===========================================================================
  // 5. THÊM SẢN PHẨM (Add)
  // ===========================================================================
  Future<void> addProduct(ProductModel product) async {
    try {
      if (product.id.isNotEmpty) {
        // Nếu đã có ID (tự định nghĩa) -> Set
        await _firestore.collection(collection).doc(product.id).set(product.toMap());
      } else {
        // Nếu chưa có ID -> Add (Firestore tự sinh ID)
        await _firestore.collection(collection).add(product.toMap());
      }
    } catch (e) {
      print("Error adding product: $e");
      throw Exception("Lỗi thêm sản phẩm: $e");
    }
  }

  // ===========================================================================
  // 6. CẬP NHẬT SẢN PHẨM (Update)
  // ===========================================================================
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firestore.collection(collection).doc(product.id).update(product.toMap());
    } catch (e) {
      print("Error updating product: $e");
      throw Exception("Lỗi cập nhật sản phẩm: $e");
    }
  }

  // ===========================================================================
  // 7. XÓA SẢN PHẨM (Delete) - (Optional - dùng cho Admin)
  // ===========================================================================
  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
    } catch (e) {
      print("Error deleting product: $e");
      throw Exception("Lỗi xóa sản phẩm: $e");
    }
  }
}