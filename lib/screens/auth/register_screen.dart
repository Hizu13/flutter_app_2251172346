import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/customer_model.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers cho các trường nhập liệu
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();

  // Hàm xử lý Đăng ký
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return; // Validate thất bại thì dừng

    setState(() => _isLoading = true);
    
    try {
      // Tạo đối tượng CustomerModel từ dữ liệu nhập
      final newCustomer = CustomerModel(
        id: _emailController.text.trim(), // Dùng email làm ID
        email: _emailController.text.trim(),
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        postalCode: _postalController.text.trim(),
        isActive: true,
        createdAt: DateTime.now(),
      );

      // Gọi Provider để lưu vào Firestore
      await Provider.of<AuthProvider>(context, listen: false).register(newCustomer);

      if (mounted) {
        // Chuyển đến màn hình chính
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng ký tài khoản")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // 1. Email
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email", icon: Icon(Icons.email)),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) return 'Email không hợp lệ';
                    return null;
                  },
                ),
                // 2. Full Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Họ tên", icon: Icon(Icons.person)),
                  validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập họ tên' : null,
                ),
                // 3. Phone Number
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: "Số điện thoại", icon: Icon(Icons.phone)),
                  keyboardType: TextInputType.phone,
                  validator: (value) => (value == null || value.length < 9) ? 'SĐT không hợp lệ' : null,
                ),
                // 4. Address
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: "Địa chỉ", icon: Icon(Icons.home)),
                  validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập địa chỉ' : null,
                ),
                // 5. City & Postal Code (Cùng 1 hàng cho đẹp)
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(labelText: "Thành phố"),
                        validator: (val) => val!.isEmpty ? 'Nhập TP' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _postalController,
                        decoration: const InputDecoration(labelText: "Mã bưu điện"),
                        keyboardType: TextInputType.number,
                        validator: (val) => val!.isEmpty ? 'Nhập mã' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                
                // Nút Đăng ký
                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text("ĐĂNG KÝ", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}