import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class AdminService {
  Future<http.Response> fetchAdmins() async {
    String? token = await StorageService.getToken();
    return await http.get(
      Uri.parse(ApiUrl.getAllAdmins),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  Future<http.Response> addAdmin(
    String name,
    String email,
    String password,
  ) async {
    String? token = await StorageService.getToken();
    return await http.post(
      Uri.parse(ApiUrl.addAdmin),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      body: {'name': name, 'email': email, 'password': password},
    );
  }

  Future<http.Response> deleteAdmin(int id) async {
    String? token = await StorageService.getToken();
    return await http.delete(
      Uri.parse("${ApiUrl.deleteAdmin}/$id"),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  Future<http.Response> changeUserStatus(
      int id,
      String status,
      ) async {

    String? token = await StorageService.getToken();

    return await http.post(
      Uri.parse("${ApiUrl.changeUserStatus}/$id"),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {
        'status': status,
      },
    );
  }

}
