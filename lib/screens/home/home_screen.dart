import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// --- IMPORTS ---
import '../../models/product_model.dart';
import '../../repositories/product_repository.dart'; // Import Repository
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/dummy_data.dart';
import '../cart/cart_screen.dart';
import '../orders/order_history_screen.dart';
import '../auth/login_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Trạng thái bộ lọc
  String _searchQuery = "";
  String? _selectedCategory;
  double? _minPrice;
  double? _maxPrice;

  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  
  // Khởi tạo Product Repository
  final ProductRepository _productRepo = ProductRepository();

  final List<String> _categories = ["Electronics", "Clothing", "Food", "Books", "Toys"];

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      // ---------------- APP BAR ----------------
      appBar: AppBar(
        title: const Text("Shop App - 2151061234"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Đăng xuất",
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Lịch sử",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
            ),
          ),
          // Badge Giỏ hàng
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
              ),
              Positioned(
                right: 5, top: 5,
                child: Consumer<CartProvider>(
                  builder: (_, cart, ch) => cart.items.isEmpty
                      ? Container()
                      : CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.red,
                          child: Text(
                            "${cart.items.length}",
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                ),
              )
            ],
          )
        ],
      ),

      // ---------------- BODY ----------------
      body: Column(
        children: [
          // KHU VỰC BỘ LỌC (Tìm kiếm, Giá, Danh mục)
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.blue[50],
            child: Column(
              children: [
                // Hàng 1: Search & Category
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: "Tìm tên, hãng...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          fillColor: Colors.white, filled: true,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: const Text("Loại"),
                            value: _selectedCategory,
                            items: [
                              const DropdownMenuItem(value: null, child: Text("Tất cả")),
                              ..._categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))),
                            ],
                            onChanged: (val) => setState(() => _selectedCategory = val),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Hàng 2: Lọc Giá & Nút Tạo Data
                Row(
                  children: [
                    const Text("Giá:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 5),
                    Expanded(
                      child: TextField(
                        controller: _minPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: "Min", isDense: true, border: OutlineInputBorder(),
                          fillColor: Colors.white, filled: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        onChanged: (val) => setState(() => _minPrice = double.tryParse(val)),
                      ),
                    ),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Text("-")),
                    Expanded(
                      child: TextField(
                        controller: _maxPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: "Max", isDense: true, border: OutlineInputBorder(),
                          fillColor: Colors.white, filled: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        onChanged: (val) => setState(() => _maxPrice = double.tryParse(val)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.red),
                      onPressed: () => setState(() {
                        _minPrice = null; _maxPrice = null;
                        _minPriceController.clear(); _maxPriceController.clear();
                      }),
                    ),
                    // Nút Test Data
                    TextButton(
                      onPressed: () async {
                        await DummyData.generateData();
                        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã reset data mẫu!")));
                      },
                      child: const Text("Tạo Data"),
                    )
                    
                  ],
                ),
              ],
            ),
          ),

          // KHU VỰC DANH SÁCH (STREAM BUILDER QUA REPOSITORY)
          Expanded(
            child: StreamBuilder<List<ProductModel>>(
              // GỌI REPOSITORY Ở ĐÂY
              stream: _productRepo.getAllProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Lỗi: ${snapshot.error}"));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Kho hàng trống. Hãy bấm 'Tạo Data'"));
                }

                // Dữ liệu thô từ Repository
                final allProducts = snapshot.data!;

                // --- XỬ LÝ LỌC (FILTERING) TẠI CLIENT ---
                final filteredProducts = allProducts.where((p) {
                  // 1. Tìm kiếm (Tên hoặc Hãng)
                  final matchesSearch = p.name.toLowerCase().contains(_searchQuery) || 
                                        p.brand.toLowerCase().contains(_searchQuery);
                  
                  // 2. Danh mục
                  final matchesCategory = _selectedCategory == null || p.category == _selectedCategory;

                  // 3. Khoảng giá
                  bool matchesPrice = true;
                  if (_minPrice != null && p.price < _minPrice!) matchesPrice = false;
                  if (_maxPrice != null && p.price > _maxPrice!) matchesPrice = false;

                  return matchesSearch && matchesCategory && matchesPrice;
                }).toList();

                if (filteredProducts.isEmpty) {
                  return const Center(child: Text("Không tìm thấy sản phẩm phù hợp."));
                }

                // --- HIỂN THỊ GRIDVIEW ---
                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.70,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    return _buildProductItem(context, filteredProducts[index], currencyFormat);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị từng thẻ sản phẩm
  Widget _buildProductItem(BuildContext context, ProductModel product, NumberFormat fmt) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
        );
      },
      child: Card(
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(product.imageUrl, fit: BoxFit.cover)
                        : const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
                  if (product.stock == 0)
                    Positioned(
                      top: 5, right: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: Colors.red,
                        child: const Text("HẾT HÀNG", style: TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    ),
                ],
              ),
            ),
            // Thông tin
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(fmt.format(product.price), style: const TextStyle(color: Colors.red)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Kho: ${product.stock}", style: const TextStyle(fontSize: 12)),
                      if (product.stock > 0)
                        InkWell(
                          onTap: () {
                            Provider.of<CartProvider>(context, listen: false).addItem(product);
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã thêm vào giỏ!"), duration: Duration(seconds: 1)));
                          },
                          child: const Icon(Icons.add_shopping_cart, color: Colors.blue, size: 20),
                        )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}