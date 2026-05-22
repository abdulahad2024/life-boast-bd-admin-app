import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/data/services/api/auth_services.dart';
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_snackbar.dart';

class LoginProvider extends ChangeNotifier {
  final AuthServices _authServices = AuthServices();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isObscure = true;
  bool get isObscure => _isObscure;

  // পাসওয়ার্ড হাইড/শো করার জন্য
  void toggleObscure() {
    _isObscure = !_isObscure;
    notifyListeners();
  }

  // লগইন ফাংশন
  Future<bool> loginAdmin(BuildContext context) async {
    // ইমেইল বা পাসওয়ার্ড খালি থাকলে আগেই চেক করে নেওয়া ভালো
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      CustomSnackBar.show(
        context: context,
        message: "ইমেইল এবং পাসওয়ার্ড সঠিকভাবে দিন",
        isError: true,
      );
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authServices.login(
        emailController.text.trim(),
        passwordController.text,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // টোকেন লোকাল স্টোরেজে সেভ করা
        String token = data['token'];
        await StorageService.saveToken(token);

        _isLoading = false;
        notifyListeners();

        // সফলতার মেসেজ
        CustomSnackBar.show(
          context: context,
          message: data['message'] ?? "লগইন সফল হয়েছে",
          isError: false,
        );

        return true;
      } else {
        _isLoading = false;
        notifyListeners();

        // সার্ভার থেকে আসা এরর মেসেজ
        CustomSnackBar.show(
          context: context,
          message: data['message'] ?? "লগইন ব্যর্থ হয়েছে",
          isError: true,
        );
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      // নেটওয়ার্ক বা সার্ভার এরর
      CustomSnackBar.show(
        context: context,
        message: "সার্ভারে সমস্যা হচ্ছে, আবার চেষ্টা করুন",
        isError: true,
      );
      return false;
    }
  }

  // মেমোরি লিক রোধ করতে ডিসপোজ করা ভালো
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}