import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

class AuthProvider with ChangeNotifier {
  String? _userId; // Dùng email làm ID
  String? get userId => _userId;

  // Khởi tạo Repository
  final CustomerRepository _customerRepo = CustomerRepository();

  // 1. Đăng nhập
  Future<bool> login(String email) async {
    // Gọi Repository để kiểm tra xem khách hàng có tồn tại không
    CustomerModel? customer = await _customerRepo.getCustomerById(email);
    
    if (customer == null) {
      return false; // Email chưa đăng ký
    }

    _userId = email;
    
    // Lưu session vào máy
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', email);
    
    notifyListeners();
    return true;
  }

  // 2. Đăng ký
  Future<void> register(CustomerModel customer) async {
    // Gọi Repository để lưu thông tin khách hàng mới
    await _customerRepo.addCustomer(customer);

    // Tự động login sau khi đăng ký thành công
    _userId = customer.email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', customer.email);
    
    notifyListeners();
  }

  // 3. Tự động đăng nhập (Auto Login)
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userId')) return;

    _userId = prefs.getString('userId');
    notifyListeners();
  }

  // 4. Đăng xuất
  Future<void> logout() async {
    _userId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}