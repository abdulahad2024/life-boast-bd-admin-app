import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/data/services/api/admin_service.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_snackbar.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<dynamic> _admins = [];
  List<dynamic> _filteredAdmins = [];

  bool _isLoading = false;

  bool _isCreating = false;

  List<dynamic> get admins => _filteredAdmins;

  bool get isLoading => _isLoading;

  bool get isCreating => _isCreating;

  void searchAdmins(String query) {
    if (query.isEmpty) {
      _filteredAdmins = _admins;
    } else {
      _filteredAdmins = _admins.where((admin) {
        final name = admin['name'].toString().toLowerCase();

        final email = admin['email'].toString().toLowerCase();

        return name.contains(query.toLowerCase()) ||
            email.contains(query.toLowerCase());
      }).toList();
    }

    notifyListeners();
  }

  Future<void> getAllAdmins(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _adminService.fetchAdmins();

      debugPrint(response.body);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        _admins = body['data'] ?? [];
        _filteredAdmins = _admins;
      } else {
        CustomSnackBar.show(
          context: context,
          message: "অ্যাডমিন লোড ব্যর্থ হয়েছে",
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("GET ADMIN ERROR: $e");

      CustomSnackBar.show(
        context: context,
        message: "সার্ভারে কানেক্ট করা যাচ্ছে না",
        isError: true,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createAdmin(
    BuildContext context,
    String name,
    String email,
    String pass,
  ) async {
    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      CustomSnackBar.show(
        context: context,
        message: "সব তথ্য পূরণ করুন",
        isError: true,
      );

      return;
    }

    _isCreating = true;
    notifyListeners();

    try {
      final response = await _adminService.addAdmin(name, email, pass);

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        await getAllAdmins(context);

        if (context.mounted) {
          Navigator.pop(context);

          CustomSnackBar.show(
            context: context,
            message: body['message'] ?? "অ্যাডমিন যোগ হয়েছে",
            isError: false,
          );
        }
      } else {
        CustomSnackBar.show(
          context: context,
          message: body['message'] ?? "অ্যাডমিন যোগ ব্যর্থ হয়েছে",
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("CREATE ADMIN ERROR: $e");

      CustomSnackBar.show(
        context: context,
        message: "সার্ভার সমস্যা হয়েছে",
        isError: true,
      );
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<void> removeAdmin(BuildContext context, int id) async {
    try {
      final response = await _adminService.deleteAdmin(id);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _admins.removeWhere((admin) => admin['id'] == id);

        _filteredAdmins.removeWhere((admin) => admin['id'] == id);

        notifyListeners();

        CustomSnackBar.show(
          context: context,
          message: body['message'] ?? "অ্যাডমিন মুছে ফেলা হয়েছে",
          isError: false,
        );
      } else {
        CustomSnackBar.show(
          context: context,
          message: body['message'] ?? "ডিলিট ব্যর্থ হয়েছে",
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("DELETE ADMIN ERROR: $e");

      CustomSnackBar.show(
        context: context,
        message: "সার্ভার সমস্যা হয়েছে",
        isError: true,
      );
    }
  }
}
