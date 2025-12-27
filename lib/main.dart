import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// --- IMPORTS CÁC MÀN HÌNH VÀ PROVIDER ---
import './providers/auth_provider.dart';
import './providers/cart_provider.dart';
import './screens/auth/login_screen.dart';
import './screens/home/home_screen.dart';

void main() async {
  // 1. Khởi tạo Flutter Binding
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Khởi tạo Firebase (Bắt buộc phải có file google-services.json trong android/app)
  await Firebase.initializeApp();

  // 3. Chạy ứng dụng
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Sử dụng MultiProvider để quản lý nhiều State cùng lúc
    return MultiProvider(
      providers: [
        // Provider quản lý xác thực (Login/Logout)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Provider quản lý giỏ hàng
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // Tắt chữ Debug ở góc
        title: 'Flutter Shop 2151061234', // Tên App (chứa MSV)
        
        // Cấu hình Theme (Màu sắc chủ đạo)
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),

        // Logic điều hướng màn hình khởi động (Home hay Login?)
        home: const AuthWrapper(),
      ),
    );
  }
}

// Widget trung gian để kiểm tra trạng thái đăng nhập
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      // Gọi hàm kiểm tra đăng nhập tự động từ SharedPreferences
      future: Provider.of<AuthProvider>(context, listen: false).tryAutoLogin(),
      builder: (ctx, snapshot) {
        // 1. Đang chờ kiểm tra -> Hiện vòng xoay loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Kiểm tra xong -> Dựa vào userId để điều hướng
        return Consumer<AuthProvider>(
          builder: (ctx, auth, _) {
            // Nếu có userId -> Vào Home
            if (auth.userId != null) {
              return const HomeScreen();
            } 
            // Chưa có userId -> Vào Login
            else {
              return LoginScreen();
            }
          },
        );
      },
    );
  }
}