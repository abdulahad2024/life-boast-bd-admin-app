import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class CustomizeSecureOrdersServices {

  Future<Map<String, dynamic>?> getAllOrders(String token) async {
    final url = Uri.parse(ApiUrl.customizeSecureOrder);

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception caught: $e");
      return null;
    }
  }
}