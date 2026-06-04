import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_application_5/models/Toko_models.dart';
import 'package:flutter_application_5/services/Toko_service.dart';
import 'package:flutter_application_5/widgets/alert.dart';

class TambahBarangView extends StatefulWidget {
  final String title;
  final TokoModel? item;

  const TambahBarangView({super.key, required this.title, required this.item});

  @override
  State<TambahBarangView> createState() => _TambahBarangViewState();
}

class _TambahBarangViewState extends State<TambahBarangView> {
  TokoService service = TokoService();
  final formKey = GlobalKey<FormState>();

  TextEditingController namaBarang = TextEditingController();
  TextEditingController harga = TextEditingController();
  TextEditingController deskripsi = TextEditingController();

  File? selectedImage;
  bool isLoading = false;
  bool isSubmitting = false;

  Future getImage() async {
    setState(() { isLoading = true; });
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    setState(() {
      if (img != null) { selectedImage = File(img.path); }
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      namaBarang.text = widget.item!.nama_barang ?? '';
      // Pastikan harga diconvert ke string untuk controller
      harga.text = widget.item!.harga?.toString() ?? '';
      deskripsi.text = widget.item!.deskripsi ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: namaBarang,
                  decoration: const InputDecoration(labelText: "Nama Barang", border: OutlineInputBorder()),
                  validator: (value) => value!.isEmpty ? 'Nama barang harus diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: harga,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Harga Barang (Rp)", border: OutlineInputBorder()),
                  validator: (value) => value!.isEmpty ? 'Harga harus diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: deskripsi,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: "Deskripsi Barang", border: OutlineInputBorder()),
                  validator: (value) => value!.isEmpty ? 'Deskripsi harus diisi' : null,
                ),
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: isSubmitting ? null : getImage,
                  icon: const Icon(Icons.image, color: Colors.pink),
                  label: const Text("Pilih Gambar Barang", style: TextStyle(color: Colors.pink)),
                ),
                const SizedBox(height: 10),
                if (selectedImage != null)
                  SizedBox(height: 200, child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(selectedImage!, fit: BoxFit.cover)))
                else if (isLoading)
                  const Center(child: CircularProgressIndicator(color: Colors.pink))
                else
                  const Center(child: Text("Belum ada gambar baru dipilih", style: TextStyle(color: Colors.grey))),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSubmitting ? null : _handleSimpan,
                  child: isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(widget.item != null ? "Update Barang" : "Simpan Barang", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSimpan() async {
    if (formKey.currentState!.validate()) {
      setState(() => isSubmitting = true);

      // Pastikan harga dikirim sebagai angka (int/double) jika API membutuhkannya
      // atau tetap string jika service Anda melakukan parsing sendiri
      var data = {
        "nama_barang": namaBarang.text,
        "harga": harga.text, // Jika error berlanjut, coba ganti ke: int.parse(harga.text)
        "deskripsi": deskripsi.text,
      };

      try {
        // Perbaikan logika: Gunakan ID dari widget.item jika sedang Update
        dynamic result;
        if (widget.item != null) {
          // Update data
          result = await service.insertBarang(data, selectedImage, widget.item!.id);
        } else {
          // Tambah data baru
          result = await service.insertBarang(data, selectedImage, null);
        }

        if (result != null && result.status == true) {
          if (mounted) {
            AlertMessage().showAlert(context, result.message, true);
            // Tunggu sebentar agar user bisa melihat pesan sukses
            await Future.delayed(const Duration(milliseconds: 800));
            if (mounted) Navigator.pop(context, true); 
          }
        } else {
          if (mounted) {
            AlertMessage().showAlert(context, result?.message ?? "Gagal menyimpan data", false);
          }
        }
      } catch (e) {
        if (mounted) {
          AlertMessage().showAlert(context, "Terjadi kesalahan koneksi", false);
        }
        debugPrint("Error detail: $e");
      } finally {
        if (mounted) setState(() => isSubmitting = false);
      }
    }
  }

}