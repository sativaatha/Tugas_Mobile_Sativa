import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_5/models/response_data_map.dart';
import 'package:flutter_application_5/models/user_login.dart';
import 'package:flutter_application_5/services/url.dart' as url;

class Pesan {
  UserLogin userLogin = UserLogin();

  Future<ResponseDataMap> saveToDB(Map<String, dynamic> dataRequest) async {
    // Pastikan url.BaseUrl tidak berakhir dengan "/" untuk menghindari double slash
    var uri = Uri.parse("${url.BaseUrl}/user/transaksi");
    var user = await userLogin.getUserLogin();

    if (user.status == false) {
      return ResponseDataMap(
        status: false,
        message: 'Anda belum login / token invalid',
      );
    }

    Map<String, String> headers = {
      "Authorization": 'Bearer ${user.token}',
      'Content-Type': "application/json",
    };

    try {
      var response = await http.post(
        uri,
        body: json.encode(dataRequest),
        headers: headers,
      );

      var data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResponseDataMap(
          status: data["status"] ?? true,
          message: data["message"] ?? "Sukses menambah transaksi",
        );
      } else {
        return ResponseDataMap(
          status: false,
          message: "Gagal dengan code: ${response.statusCode}. ${data["message"] ?? ""}",
        );
      }
    } catch (e) {
      print("Error PesanService: $e");
      return ResponseDataMap(
        status: false,
        message: "Fatal error: $e",
      );
    }
  }
}