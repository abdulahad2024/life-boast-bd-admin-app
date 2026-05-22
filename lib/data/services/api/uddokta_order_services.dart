import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class UddoktaOrderServices {

  Future<List<dynamic>> getAllOrders(String token) async {
    final url = Uri.parse(ApiUrl.uddoktaOrder);

    try {
      final response = await http.get(url, headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          return responseData['data'];
        }
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching orders: $e");
      return [];
    }
  }
}