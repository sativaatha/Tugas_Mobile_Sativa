import 'package:flutter/material.dart';
import 'package:flutter_application_5/models/response_data_list.dart';
import 'package:flutter_application_5/models/Toko_models.dart';
import 'package:flutter_application_5/services/Toko_service.dart';
import 'package:flutter_application_5/widgets/alert.dart';
import 'package:flutter_application_5/widgets/bottom_nav.dart';
import 'package:flutter_application_5/views/tambah_barang_view.dart';

class TokoView extends StatefulWidget {
  const TokoView({super.key});

  @override
  State<TokoView> createState() => _TokoViewState();
}

class _TokoViewState extends State<TokoView> {
  TokoService service = TokoService();
  List? barang;
  List action = ["Update", "Hapus"];

  getBarang() async {
    ResponseDataList result = await service.getBarang();
    setState(() { barang = result.data; });
  }

  @override
  void initState() {
    super.initState();
    getBarang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        title: const Text("Toko Produk", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
              onPressed: () async {
                // ✅ Tambah await agar refresh setelah tambah data
                await Navigator.push(context, MaterialPageRoute(builder: (context) => const TambahBarangView(title: "Tambah Barang", item: null)));
                getBarang();
              },
              icon: const Icon(Icons.add))
        ],
      ),
      body: barang == null
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62, 
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: barang!.length,
              itemBuilder: (context, index) {
                return _cardProduk(barang![index]);
              },
            ),
      bottomNavigationBar: const BottomNav(1),
    );
  }

  Widget _cardProduk(TokoModel data) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                data.image ?? "https://via.placeholder.com/150",
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, child: const Icon(Icons.broken_image, color: Colors.grey)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(data.nama_barang ?? 'Produk', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis)),
                    PopupMenuButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                      itemBuilder: (BuildContext context) {
                        return action.map((r) {
                          return PopupMenuItem(
                            onTap: () async {
                              if (r == "Update") {
                                // ✅ Tambah await agar refresh setelah update data
                                await Navigator.push(context, MaterialPageRoute(builder: (context) => TambahBarangView(title: "Update Produk", item: data)));
                                getBarang();
                              } else {
                                var results = await AlertMessage().showAlertDialog(context);
                                if (results != null && results.containsKey('status')) {
                                  if (results['status'] == true) {
                                    var res = await service.hapusBarang(context, data.id);
                                    if (res.status == true) {
                                      AlertMessage().showAlert(context, res.message, true);
                                      getBarang();
                                    } else {
                                      AlertMessage().showAlert(context, res.message, false);
                                    }
                                  }
                                }
                              }
                            },
                            value: r,
                            child: Text(r),
                          );
                        }).toList();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text("Rp ${data.harga ?? 0}", style: const TextStyle(color: Colors.pink, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 12, color: Colors.grey),
                    const SizedBox(width: 2),
                    Expanded(child: Text(data.deskripsi ?? 'Produk', style: const TextStyle(fontSize: 10, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}