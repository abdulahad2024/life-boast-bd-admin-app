import 'package:flutter/material.dart';
import '../data/services/api/uddokta_order_services.dart';

class UddoktaOrderProvider extends ChangeNotifier {
  final UddoktaOrderServices _services = UddoktaOrderServices();

  List<dynamic> allOrders = [];
  List<dynamic> _filteredOrders = [];
  bool _isLoading = false;

  List<dynamic> get filteredOrders => _filteredOrders;
  bool get isLoading => _isLoading;

  // এপিআই থেকে ডাটা লোড করার মেথড
  Future<void> fetchAllOrders(String token) async {
    _isLoading = true;
    notifyListeners();

    allOrders = await _services.getAllOrders(token);
    _filteredOrders = allOrders;

    _isLoading = false;
    notifyListeners();
  }

  // আইডি, নাম, ফোন বা জেলা দিয়ে লোকাল সার্চ লজিক
  void searchOrders(String query) {
    if (query.isEmpty) {
      _filteredOrders = allOrders;
    } else {
      _filteredOrders = allOrders.where((order) {
        final id = order['id']?.toString() ?? "";
        final name = order['name']?.toString().toLowerCase() ?? "";
        final phone = order['phone']?.toString() ?? "";
        final district = order['district']?.toString().toLowerCase() ?? "";
        final searchLower = query.toLowerCase();

        return id.contains(searchLower) ||
            name.contains(searchLower) ||
            phone.contains(searchLower) ||
            district.contains(searchLower);
      }).toList();
    }
    notifyListeners();
  }
}