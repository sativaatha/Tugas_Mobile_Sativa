import 'package:flutter/material.dart';
import 'package:flutter_application_5/controllers/cartProvider.dart';
import 'package:flutter_application_5/models/cart.dart';
import 'package:flutter_application_5/services/DBHelper.dart';
import 'package:flutter_application_5/services/Toko_Service.dart';
import 'package:flutter_application_5/widgets/bottom_nav.dart';
import 'package:badges/badges.dart' as badges;

class PesanView extends StatefulWidget {
  const PesanView({super.key});

  @override
  State<PesanView> createState() => _PesanViewState();
}

class _PesanViewState extends State<PesanView> {
  final DBHelper dBHelper = DBHelper();
  final CartProvider cartProvider = CartProvider();
  List? barang;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Gabungkan inisialisasi agar lebih rapi
  Future<void> loadData() async {
    await getBarang();
    await updateCount();
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  getBarang() async {
    try {
      var result = await TokoService().getTokoUser();
      if (mounted) {
        setState(() {
          barang = result.data;
        });
      }
    } catch (e) {
      print("Error fetching barang: $e");
    }
  }

  Future<void> updateCount() async {
    await cartProvider.getData();
    if (mounted) {
      setState(() {
        cartProvider.counter = cartProvider.cart.length;
      });
    }
  }

  void saveData(int index) async {
    if (barang == null) return;

    final item = barang![index];
    // Gunakan ID asli dari database barang, bukan index listview
    var detail = await dBHelper.getCartListDetail(item.id);
    
    int qty = 0;
    if (detail.isNotEmpty) {
      qty = detail[0].quantity;
    }

    try {
      await dBHelper.insert(
        Cart(
          id: item.id, // ID Unik Produk
          id_barang: item.id.toString(),
          title: item.title,
          voteaverage: item.voteAverage,
          overview: item.overview,
          quantity: qty + 1,
          posterpath: item.posterPath,
        ),
      );

      await updateCount();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.title} berhasil ditambah!'),
            duration: const Duration(seconds: 1),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("Error simpan keranjang: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text('Product List'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0, right: 12.0),
            child: badges.Badge(
              badgeContent: ListenableBuilder(
                listenable: cartProvider,
                builder: (context, child) {
                  return Text(
                    '${cartProvider.counter}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              position: badges.BadgePosition.topEnd(top: -5, end: -5),
              child: IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, "/cartScreen").then((_) {
                    // Update count saat kembali dari halaman keranjang
                    updateCount();
                  });
                },
                icon: const Icon(Icons.shopping_cart),
              ),
            ),
          ),
          const SizedBox(width: 10.0),
        ],
      ),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : barang != null && barang!.isNotEmpty
              ? ListView.builder(
                  padding: const EdgeInsets.all(10.0),
                  itemCount: barang!.length,
                  itemBuilder: (context, index) {
                    final item = barang![index];
                    return Card(
                      color: Colors.blueGrey.shade50,
                      elevation: 3.0,
                      margin: const EdgeInsets.only(bottom: 10.0),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                "${item.posterPath}",
                                height: 80,
                                width: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => 
                                  const Icon(Icons.broken_image, size: 80),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    item.overview,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Text(
                                    "Price: \$ -",
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => saveData(index),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : const Center(child: Text("Data Kosong")),
      bottomNavigationBar: BottomNav(1),
    );
  }
}