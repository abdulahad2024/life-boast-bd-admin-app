import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class SecureOrderServices {

  // ================= ALL ORDERS =================
  Future<http.Response> getAllOrders(String token) async {
    return await http.get(
      Uri.parse(ApiUrl.allSecureOrders),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  // ================= UPDATE STATUS =================
  Future<http.Response> updateOrderStatus(
      String token,
      int id,
      String status,
      ) async {
    return await http.post(
      Uri.parse("${ApiUrl.updateOrderStatus}/$id/update"),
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