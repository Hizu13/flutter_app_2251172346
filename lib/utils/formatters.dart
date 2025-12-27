import 'package:intl/intl.dart';

class AppFormatters {
  // 1. Format tiền tệ (Ví dụ: 50.000 đ)
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    return formatter.format(amount);
  }

  // 2. Format ngày tháng ngắn (Ví dụ: 27/12/2025)
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // 3. Format ngày giờ đầy đủ (Ví dụ: 27/12/2025 14:30)
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}