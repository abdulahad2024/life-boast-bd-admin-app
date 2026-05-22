import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class UddoktaServices {

  Future<http.Response> getAllApplications(String token) async {
    return await http.get(
      Uri.parse(ApiUrl.uddoktaApplications),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }


  Future<http.Response> updateStatus(
      String token,
      int id,
      String status,
      ) async {
    return await http.post(
      Uri.parse(ApiUrl.uddoktaUpdateStatus(id)),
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