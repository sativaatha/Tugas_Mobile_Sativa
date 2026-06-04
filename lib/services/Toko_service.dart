import 'dart:convert';
import 'package:flutter_application_5/models/Toko_models.dart';
import 'package:flutter_application_5/models/response_data_list.dart';
import 'package:flutter_application_5/models/response_data_map.dart';
import 'package:flutter_application_5/models/user_login.dart';
import 'package:flutter_application_5/services/url.dart' as url;
import 'package:http/http.dart' as http;

class TokoService {
  /// MENGAMBIL DATA BARANG UNTUK USER (TAMPIL DI PESAN VIEW)
  Future<ResponseDataList> getTokoUser() async {
    var uri = Uri.parse(url.BaseUrl + "/user/getmovie");
    var user = await UserLogin().getUserLogin();

    if (user.status == false) {
      return ResponseDataList(
        status: false,
        message: 'anda belum login / token invalid',
      );
    }

    Map<String, String> headers = {"Authorization": 'Bearer ${user.token}'};

    try {
      var response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data["status"] == true) {
          // Mapping data JSON ke dalam List TokoModel
          List barang = data["data"].map((r) => TokoModel.fromJson(r)).toList();
          return ResponseDataList(
            status: true,
            message: 'success load data',
            data: barang,
          );
        } else {
          return ResponseDataList(
            status: false,
            message: data["message"] ?? 'Failed load data',
          );
        }
      } else {
        return ResponseDataList(
          status: false,
          message: "Gagal load data: ${response.statusCode}",
        );
      }
    } catch (e) {
      return ResponseDataList(
        status: false,
        message: "Terjadi kesalahan koneksi: $e",
      );
    }
  }

  /// MENGAMBIL DATA BARANG UNTUK ADMIN
  Future<ResponseDataList> getBarang() async {
    UserLogin userLogin = UserLogin();
    var user = await userLogin.getUserLogin();
    if (user.status == false) {
      return ResponseDataList(status: false, message: 'anda belum login / token invalid');
    }
    
    var uri = Uri.parse(url.BaseUrl + "/admin/getbarang");
    Map<String, String> headers = {"Authorization": 'Bearer ${user.token}'};
    
    try {
      var response = await http.get(uri, headers: headers);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data["status"] == true) {
          List barang = data["data"].map((r) => TokoModel.fromJson(r)).toList();
          return ResponseDataList(status: true, message: 'success load data', data: barang);
        } else {
          return ResponseDataList(status: false, message: 'Failed load data');
        }
      } else {
        return ResponseDataList(status: false, message: "gagal load barang: ${response.statusCode}");
      }
    } catch (e) {
      return ResponseDataList(status: false, message: "Error: $e");
    }
  }

  /// INSERT ATAU UPDATE BARANG (MULTIPART UNTUK IMAGE)
  Future<ResponseDataMap> insertBarang(request, image, id) async {
    var user = await UserLogin().getUserLogin();
    if (user.status == false) {
      return ResponseDataMap(status: false, message: 'anda belum login / token invalid');
    }

    Map<String, String> headers = {"Authorization": 'Bearer ${user.token}'};
    var multipartRequest;

    if (id == null) {
      multipartRequest = http.MultipartRequest('POST', Uri.parse("${url.BaseUrl}/admin/insertbarang"));
    } else {
      multipartRequest = http.MultipartRequest('POST', Uri.parse("${url.BaseUrl}/admin/updatebarang/$id"));
    }

    if (image != null) {
      multipartRequest.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    multipartRequest.headers.addAll(headers);

    // Mengirim field data
    multipartRequest.fields['nama_barang'] = request["nama_barang"] ?? "";
    multipartRequest.fields['harga'] = request["harga"]?.toString() ?? "0";
    multipartRequest.fields['deskripsi'] = request["deskripsi"] ?? "";
    multipartRequest.fields['stok'] = request["stok"]?.toString() ?? "0";

    try {
      var res = await multipartRequest.send();
      var result = await http.Response.fromStream(res);

      if (res.statusCode == 200) {
        var data = json.decode(result.body);
        if (data["status"] == true) {
          return ResponseDataMap(status: true, message: 'success insert / update data');
        } else {
          return ResponseDataMap(status: false, message: data["message"] ?? 'Failed insert / update data');
        }
      } else {
        return ResponseDataMap(status: false, message: "Server error: ${res.statusCode}");
      }
    } catch (e) {
      return ResponseDataMap(status: false, message: "Kesalahan koneksi: $e");
    }
  }

  /// HAPUS BARANG
  Future<ResponseDataList> hapusBarang(context, id) async {
    var uri = Uri.parse(url.BaseUrl + "/admin/hapusbarang/$id");
    var user = await UserLogin().getUserLogin();
    if (user.status == false) return ResponseDataList(status: false, message: 'token invalid');

    Map<String, String> headers = {"Authorization": 'Bearer ${user.token}'};
    
    try {
      var hapusData = await http.delete(uri, headers: headers);
      if (hapusData.statusCode == 200) {
        var result = json.decode(hapusData.body);
        return ResponseDataList(status: result["status"], message: result["message"] ?? 'hapus data selesai');
      } else {
        return ResponseDataList(status: false, message: "gagal hapus: ${hapusData.statusCode}");
      }
    } catch (e) {
      return ResponseDataList(status: false, message: "Error: $e");
    }
  }
}