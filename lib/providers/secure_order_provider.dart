import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/services/api/secure_order_services.dart';

class SecureOrderProvider extends ChangeNotifier {
  final SecureOrderServices _services = SecureOrderServices();

  List<dynamic> _allOrders = []; // অরিজিনাল ডাটা
  List<dynamic> _filteredOrders = []; // সার্চ বা ফিল্টার করা ডাটা
  bool _isLoading = false;

  List<dynamic> get orders => _filteredOrders; // UI সবসময় এটি দেখবে
  bool get isLoading => _isLoading;

  // ================= GET ALL ORDERS =================
  Future<void> getAllOrders(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _services.getAllOrders(token);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _allOrders = data['data'] ?? [];
        _filteredOrders = _allOrders; // শুরুতে ফিল্টার লিস্ট এবং মেইন লিস্ট সমান
      } else {
        debugPrint("❌ ORDER ERROR: ${res.body}");
      }
    } catch (e) {
      debugPrint("🔥 ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= SEARCH ORDERS =================
  void searchOrders(String query) {

    final q = query.toLowerCase();

    if (q.isEmpty) {
      _filteredOrders = _allOrders;
    } else {

      _filteredOrders = _allOrders.where((order) {

        return

          // ===== BASIC INFO =====
          (order['id'] ?? "").toString().contains(q) ||
              (order['status'] ?? "").toString().toLowerCase().contains(q) ||

              // ===== USER INFO =====
              (order['name'] ?? "").toString().toLowerCase().contains(q) ||
              (order['phone'] ?? "").toString().toLowerCase().contains(q) ||
              (order['order_phone'] ?? "").toString().toLowerCase().contains(q) ||

              // ===== ADDRESS INFO =====
              (order['district'] ?? "").toString().toLowerCase().contains(q) ||
              (order['upazila'] ?? "").toString().toLowerCase().contains(q) ||
              (order['address'] ?? "").toString().toLowerCase().contains(q) ||

              // ===== INSTRUCTION =====
              (order['instruction'] ?? "").toString().toLowerCase().contains(q) ||

              // ===== DELIVERY CHARGE =====
              (order['delivery_charge'] ?? "").toString().contains(q);

      }).toList();
    }

    notifyListeners();
  }


  // ================= UPDATE STATUS =================
  Future<void> updateStatus(String token, int id, String status) async {
    try {
      final res = await _services.updateOrderStatus(token, id, status);

      if (res.statusCode == 200) {
        // মেইন লিস্ট আপডেট
        int allIndex = _allOrders.indexWhere((e) => e['id'] == id);
        if (allIndex != -1) {
          _allOrders[allIndex]['status'] = status;
        }

        // ফিল্টার লিস্ট আপডেট (UI এ দেখানোর জন্য)
        int filterIndex = _filteredOrders.indexWhere((e) => e['id'] == id);
        if (filterIndex != -1) {
          _filteredOrders[filterIndex]['status'] = status;
          notifyListeners();
        }
        debugPrint("✅ STATUS UPDATED");
      }
    } catch (e) {
      debugPrint("🔥 UPDATE ERROR: $e");
    }
  }
}