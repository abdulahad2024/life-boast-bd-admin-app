import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/services/api/deposit_service.dart';

class DepositProvider extends ChangeNotifier {

  final DepositService _service = DepositService();

  List<dynamic> _allDeposits = [];
  List<dynamic> _filteredDeposits = [];
  bool _isLoading = false;

  List<dynamic> get deposits => _filteredDeposits;
  bool get isLoading => _isLoading;

  // ================= GET ALL =================
  Future<void> getAllDeposits() async {

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _service.getAllDeposits();

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        _allDeposits = data['data'] ?? [];
        _filteredDeposits = _allDeposits;
      }

    } catch (e) {
      debugPrint("DEPOSIT ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= SEARCH =================
  void searchDeposits(String query) {

    final q = query.toLowerCase();

    if (q.isEmpty) {
      _filteredDeposits = _allDeposits;
    } else {

      _filteredDeposits = _allDeposits.where((d) {

        final name = (d['user']?['name'] ?? '').toString().toLowerCase();
        final phone = (d['user']?['phone'] ?? '').toString();
        final amount = (d['amount'] ?? '').toString();
        final status = (d['status'] ?? '').toString().toLowerCase();
        final id = (d['id'] ?? '').toString();

        return name.contains(q) ||
            phone.contains(q) ||
            amount.contains(q) ||
            status.contains(q) ||
            id.contains(q);
      }).toList();
    }

    notifyListeners();
  }

  // ================= UPDATE STATUS =================
  Future<void> updateDepositStatus(int id, String status) async {

    try {
      final res = await _service.updateStatus(id, status);

      if (res.statusCode == 200) {

        final index = _allDeposits.indexWhere((e) => e['id'] == id);

        if (index != -1) {
          _allDeposits[index]['status'] = status;
          _filteredDeposits = _allDeposits;
          notifyListeners();
        }
      }

    } catch (e) {
      debugPrint("DEPOSIT STATUS ERROR: $e");
    }
  }
}