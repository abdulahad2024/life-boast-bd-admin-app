import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class AuthServices {

  Future<http.Response> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiUrl.adminLogin),
        body: {
          "email": email,
          "password": password,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }





}