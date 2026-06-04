import 'package:flutter_application_5/services/url.dart' as url;

class TokoModel {
  int? id;
  String? nama_barang;
  String? deskripsi;
  int? stok;
  double? harga;
  String? image;
  TokoModel({
    required this.id,
    required this.nama_barang,
    this.deskripsi,
    this.stok,
    this.harga,
    required this.image,
  });
  TokoModel.fromJson(Map<String, dynamic> parsedJson) {
  id = parsedJson["id"];
  nama_barang = parsedJson["nama_barang"];
  deskripsi = parsedJson["deskripsi"];
  stok = parsedJson["stok"];

  harga = parsedJson["harga"] == null
      ? 0.0
      : double.tryParse(parsedJson["harga"].toString());

  // ✅ FIX GAMBAR (WAJIB)
  image = "${url.BaseUrlTanpaAPi}/${parsedJson["image"]}";
}
}
