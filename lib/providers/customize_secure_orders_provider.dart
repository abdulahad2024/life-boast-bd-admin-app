import 'package:flutter/material.dart';
import '../data/services/api/customize_secure_orders_services.dart';

class CustomizeSecureOrdersProvider extends ChangeNotifier {
  final CustomizeSecureOrdersServices _services = CustomizeSecureOrdersServices();

  List<dynamic> _allOrders = [];          // ব্যাকএন্ড থেকে আসা মেইন ব্যাকআপ লিস্ট
  List<dynamic> _filteredOrdersList = []; // সার্চ রেজাল্ট দেখানোর জন্য মেইন লিস্ট
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get ordersList => _filteredOrdersList; // UI এখন এই লিস্টটি রিড করবে
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // এপিআই থেকে অল ডেটা ফেচ করা
  Future<void> fetchAllOrders(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _services.getAllOrders(token);

      if (response != null && response['success'] == true) {
        _allOrders = response['data'] ?? [];
        _filteredOrdersList = List.from(_allOrders); // শুরুতে সব ডেটা থাকবে

        print(_allOrders);
      } else {
        _errorMessage = response?['message'] ?? "ডেটা লোড করতে ব্যর্থ হয়েছে।";
      }
    } catch (e) {
      _errorMessage = "সার্ভার সংযোগে সমস্যা হয়েছে।";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // সর্বজনীন অল-ইন-ওয়ান সার্চ মেথড (আইডি, নাম, ফোন, ডিস্ট্রিক্ট, আইটেম ইত্যাদি)
  void searchOrders(String query) {
    if (query.isEmpty) {
      _filteredOrdersList = List.from(_allOrders); // সার্চ খালি থাকলে সব ডেটা ব্যাক আসবে
    } else {
      final lowercaseQuery = query.toLowerCase().trim();

      _filteredOrdersList = _allOrders.where((order) {
        final user = order['user'] ?? {};

        // ১. অর্ডারের নিজস্ব ডাটা এক্সট্রাক্ট
        final orderId = order['id']?.toString() ?? '';
        final district = order['district']?.toString().toLowerCase() ?? '';
        final upazila = order['upazila']?.toString().toLowerCase() ?? '';
        final requiredItems = order['required_items']?.toString().toLowerCase() ?? '';
        final status = order['status']?.toString().toLowerCase() ?? '';

        // ২. ইউজারের সমস্ত ডাটা এক্সট্রাক্ট
        final userName = user['name']?.toString().toLowerCase() ?? '';
        final userPhone = user['phone']?.toString() ?? '';
        final userEmail = user['email']?.toString().toLowerCase() ?? '';

        // ৩. যেকোনো একটি কন্ডিশন ম্যাচ করলেই সার্চে চলে আসবে
        return orderId.contains(lowercaseQuery) ||
            userName.contains(lowercaseQuery) ||
            userPhone.contains(lowercaseQuery) ||
            district.contains(lowercaseQuery) ||
            upazila.contains(lowercaseQuery) ||
            requiredItems.contains(lowercaseQuery) ||
            userEmail.contains(lowercaseQuery) ||
            status.contains(lowercaseQuery);
      }).toList();
    }
    notifyListeners(); // UI রিফ্রেশ করার জন্য
  }
}