import 'package:http/http.dart' as http;
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/utils/api_url/api_url.dart';

class DepositService {

  Future<http.Response> getAllDeposits() async {
    String? token = await StorageService.getToken();

    return await http.get(
      Uri.parse(ApiUrl.allDeposits),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> updateStatus(int id, String status) async {
    String? token = await StorageService.getToken();

    return await http.post(
      Uri.parse("${ApiUrl.updateDepositStatus}/$id"),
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