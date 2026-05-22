import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/services/api/withdraw_services.dart';

class WithdrawProvider extends ChangeNotifier {
  final WithdrawServices _services = WithdrawServices();

  List<dynamic> _allWithdraws = [];
  List<dynamic> _filteredWithdraws = [];

  bool _isLoading = false;

  List<dynamic> get withdraws => _filteredWithdraws;

  bool get isLoading => _isLoading;

  // ================= GET ALL =================
  Future<void> getAllWithdraws() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _services.getAllWithdraws();

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        _allWithdraws = data['data'] ?? [];
        _filteredWithdraws = _allWithdraws;
      }
    } catch (e) {
      debugPrint("WITHDRAW ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= SEARCH =================
  void searchWithdraws(String query) {
    final q = query.toLowerCase();

    if (q.isEmpty) {
      _filteredWithdraws = _allWithdraws;
    } else {
      _filteredWithdraws = _allWithdraws.where((w) {
        final name = (w['user']?['name'] ?? '').toString().toLowerCase();
        final phone = (w['user']?['phone'] ?? '').toString();
        final amount = (w['amount'] ?? '').toString();
        final status = (w['status'] ?? '').toString().toLowerCase();
        final id = (w['id'] ?? '').toString();

        return name.contains(q) ||
            phone.contains(q) ||
            amount.contains(q) ||
            status.contains(q) ||
            id.contains(q);
      }).toList();
    }

    notifyListeners();
  }

  Future<void> updateWithdrawStatus(int id, String status) async {
    try {
      print("🚀 WITHDRAW STATUS UPDATE START");
      print("🆔 ID: $id");
      print("📌 NEW STATUS: $status");

      final res = await _services.updateStatus(id, status);

      print("📡 RESPONSE STATUS CODE: ${res.statusCode}");
      print("📦 RESPONSE BODY: ${res.body}");

      if (res.statusCode == 200) {
        final index = _allWithdraws.indexWhere((e) => e['id'] == id);

        print("🔍 FOUND INDEX: $index");

        if (index != -1) {
          print("✏️ BEFORE UPDATE: ${_allWithdraws[index]['status']}");

          _allWithdraws[index]['status'] = status;

          print("✅ AFTER UPDATE: ${_allWithdraws[index]['status']}");

          _filteredWithdraws = _allWithdraws;

          notifyListeners();

          print("🎉 UI UPDATED SUCCESSFULLY");
        } else {
          print("❌ ITEM NOT FOUND IN LIST");
        }
      } else {
        print("❌ API FAILED WITH STATUS: ${res.statusCode}");
      }
    } catch (e) {
      print("🔥 STATUS UPDATE ERROR: $e");
    }
  }
}
