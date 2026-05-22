// ============================ USER SERVICES ============================

import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class UserServices {

  // ============================ GET USERS ============================

  Future<http.Response> fetchAllUsers(
      String token,
      ) async {

    return await http.get(

      Uri.parse(
        ApiUrl.getAllUsers,
      ),

      headers: {

        'Authorization':
        'Bearer $token',

        'Accept':
        'application/json',
      },
    );
  }

  // ============================ DELETE USER ============================

  Future<http.Response> deleteUser(
      String token,
      int id,
      ) async {

    return await http.delete(

      Uri.parse(
        "${ApiUrl.deleteUser}/$id",
      ),

      headers: {

        'Authorization':
        'Bearer $token',

        'Accept':
        'application/json',
      },
    );
  }

  // ============================ CHANGE STATUS ============================

  Future<http.Response> toggleStatus(
      String token,
      int id,
      String status,
      ) async {

    return await http.post(

      Uri.parse(
        "${ApiUrl.changeUserStatus}/$id",
      ),

      headers: {

        'Authorization':
        'Bearer $token',

        'Accept':
        'application/json',
      },

      body: {
        'status': status,
      },
    );
  }

  // ============================ UPDATE BALANCE ============================

  Future<http.Response> addBalance(
      String token,
      int id,
      String type,
      double amount,
      ) async {

    return await http.post(

      Uri.parse(
        "${ApiUrl.updateUserBalance}/$id",
      ),

      headers: {

        'Authorization':
        'Bearer $token',

        'Accept':
        'application/json',
      },

      body: {

        'type': type,

        'amount':
        amount.toString(),
      },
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