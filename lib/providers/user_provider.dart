import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/services/api/user_services.dart';

class UserProvider extends ChangeNotifier {

  final UserServices _services = UserServices();

  List<dynamic> _users = [];

  // SEARCH LIST
  List<dynamic> _filteredUsers = [];

  bool _isLoading = false;

  // RETURN FILTERED USERS
  List<dynamic> get users => _filteredUsers;

  bool get isLoading => _isLoading;

  // ============================ SEARCH USERS ============================

  void searchUsers(String query) {

    if (query.isEmpty) {
      _filteredUsers = _users;
    } else {

      final q = query.toLowerCase();

      _filteredUsers = _users.where((user) {

        return

          // BASIC INFO
          user['name'].toString().toLowerCase().contains(q) ||
              user['phone'].toString().toLowerCase().contains(q) ||
              user['email'].toString().toLowerCase().contains(q) ||

              // PROFILE INFO
              (user['address'] ?? '').toString().toLowerCase().contains(q) ||
              (user['country'] ?? '').toString().toLowerCase().contains(q) ||
              (user['gender'] ?? '').toString().toLowerCase().contains(q) ||

              // REFER SYSTEM
              (user['refer_code'] ?? '').toString().toLowerCase().contains(q) ||

              // STATUS / VERIFY
              (user['status'] ?? '').toString().toLowerCase().contains(q) ||
              (user['uddokta_verify'] ?? '').toString().toLowerCase().contains(q) ||

              // BALANCE SEARCH (optional)
              user['main_balance'].toString().contains(q) ||
              user['deposit_balance'].toString().contains(q) ||

              // ID SEARCH
              user['id'].toString().contains(q);
      }).toList();
    }

    notifyListeners();
  }


  // ============================ GET USERS ============================

  Future<void> getAllUsers(
      String token,
      ) async {

    _isLoading = true;

    notifyListeners();

    try {

      final res =
      await _services.fetchAllUsers(token);

      if (res.statusCode == 200) {

        final decoded =
        jsonDecode(res.body);

        _users = decoded['data'];

        // INITIAL DATA
        _filteredUsers = _users;

      } else {

        debugPrint(
          "FAILED: ${res.body}",
        );
      }

    } catch (e) {

      debugPrint(
        "ERROR GET USERS: $e",
      );

    } finally {

      _isLoading = false;

      notifyListeners();
    }
  }

  // ============================ UPDATE BALANCE ============================

  Future<void> updateBalance(
      String token,
      int userId,
      String type,
      double amount,
      ) async {

    try {

      final res =
      await _services.addBalance(
        token,
        userId,
        type,
        amount,
      );

      if (res.statusCode == 200) {

        final index =
        _users.indexWhere(
              (e) => e['id'] == userId,
        );

        if (index != -1) {

          if (type == "main") {

            double current =
                double.tryParse(
                  _users[index]['main_balance']
                      .toString(),
                ) ?? 0;

            _users[index]['main_balance'] =
                current + amount;

          } else {

            double current =
                double.tryParse(
                  _users[index]['deposit_balance']
                      .toString(),
                ) ?? 0;

            _users[index]['deposit_balance'] =
                current + amount;
          }

          _filteredUsers = _users;

          notifyListeners();
        }
      }

    } catch (e) {

      debugPrint(
        "UPDATE BALANCE ERROR: $e",
      );
    }
  }


  Future<void> toggleUserStatus(
      String token,
      int userId,
      String currentStatus,
      ) async {

    try {

      final newStatus =
      currentStatus == 'active'
          ? 'inactive'
          : 'active';

      final res = await _services.changeUserStatus(
        userId,
        newStatus,
      );

      if (res.statusCode == 200) {

        final index = _users.indexWhere(
              (u) => u['id'] == userId,
        );

        if (index != -1) {

          _users[index]['status'] = newStatus;
          _filteredUsers = _users;

          notifyListeners();
        }
      }

    } catch (e) {
      debugPrint("STATUS ERROR: $e");
    }
  }


  // ============================ DELETE USER ============================

  Future<void> removeUser(
      String token,
      int id,
      ) async {

    try {

      final res =
      await _services.deleteUser(
        token,
        id,
      );

      if (res.statusCode == 200) {

        _users.removeWhere(
              (u) => u['id'] == id,
        );

        _filteredUsers.removeWhere(
              (u) => u['id'] == id,
        );

        notifyListeners();
      }

    } catch (e) {

      debugPrint(
        "DELETE USER ERROR: $e",
      );
    }
  }
}