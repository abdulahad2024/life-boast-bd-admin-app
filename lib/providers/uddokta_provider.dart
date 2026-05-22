import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/services/api/uddokta_services.dart';

class UddoktaProvider extends ChangeNotifier {

  final UddoktaServices _services = UddoktaServices();

  List<dynamic> _applications = [];
  bool _isLoading = false;

  List<dynamic> get applications => _applications;
  bool get isLoading => _isLoading;

  // ================= GET ALL =================
  Future<void> getAllApplications(String token) async {

    _isLoading = true;
    notifyListeners();

    print("🚀 UDDOKTA APPLICATION LOADING STARTED");
    print("🔑 TOKEN: $token");

    try {

      final res = await _services.getAllApplications(token);

      print("📡 STATUS CODE: ${res.statusCode}");
      print("📦 RAW RESPONSE: ${res.body}");

      if (res.statusCode == 200) {

        final data = jsonDecode(res.body);

        _applications = data['data'];

        print("✅ SUCCESS: ${_applications.length} applications loaded");

        print("📋 FIRST ITEM (if exists): ${_applications.isNotEmpty ? _applications[0] : 'EMPTY'}");

      } else {

        print("❌ API ERROR RESPONSE: ${res.body}");
      }

    } catch (e) {

      print("🔥 CATCH ERROR: $e");
      debugPrint("ERROR: $e");

    } finally {

      _isLoading = false;
      notifyListeners();

      print("🏁 LOADING FINISHED");
    }
  }
  // ================= UPDATE STATUS =================
  Future<void> updateStatus(
      String token,
      int id,
      String status,
      ) async {

    try {

      final res = await _services.updateStatus(token, id, status);

      if (res.statusCode == 200) {

        int index = _applications.indexWhere((e) => e['id'] == id);

        if (index != -1) {
          _applications[index]['status'] = status;
          notifyListeners();
        }
      }

    } catch (e) {
      debugPrint("STATUS ERROR: $e");
    }
  }
}