import 'package:flutter/material.dart';
import 'package:running_tracker/db/database_instance.dart';
import 'package:running_tracker/model/lari_model.dart';
import 'package:running_tracker/pages/create_page.dart';
import 'package:running_tracker/pages/detail_page.dart';

// Import library dan file lokal yang dibutuhkan: flutter UI, database instance, model, dan halaman lain.

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// HomePage adalah StatefulWidget karena data bisa berubah (data lari dari database).

class _HomePageState extends State<HomePage> {
  final DatabaseInstance _databaseInstance = DatabaseInstance();
  // Objek database untuk akses data

  List<LariModel> _lariList = [];
  // List yang menampung semua data lari

  @override
  void initState() {
    super.initState();
    _loadData();
    // Saat widget pertama kali dibangun, data dari DB langsung dimuat
  }

  Future<void> _loadData() async {
    final data = await _databaseInstance.getAllLari();
    // Ambil semua data lari dari DB

    setState(() {
      _lariList = data;
      // Update state agar UI menampilkan data terbaru
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Running Tracker")),

      // App bar sederhana dengan judul
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePage()),
            // Pindah ke halaman CreatePage untuk tambah data
          );
          _loadData(); // Setelah kembali dari CreatePage, refresh data
        },
        child: const Icon((Icons.add)),
        // Tombol untuk menambah data
      ),

      body: _lariList.isEmpty
          ? const Center(child: Text("Belum ada data lari"))
          // Jika list kosong tampilkan teks
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _lariList.length,
              // Jumlah item sesuai data dari DB
              itemBuilder: (context, index) {
                final lari = _lariList[index];
                // Ambil item data ke-index

                return Card(
                  child: ListTile(
                    title: Text(
                      "lari ${lari.mulai.toLocal().toString().substring(0, 15)}",
                      // Judul menampilkan tanggal/waktu mulai
                    ),
                    subtitle: Text(
                      "Durasi : ${lari.durasiFormat}\nMulai: ${lari.mulai.hour}: ${lari.mulai.minute}"
                      "- ${lari.selesai != null ? "${lari.selesai!.hour}:${lari.selesai!.minute}" : "-"}",
                      // Subjudul menampilkan durasi + jam mulai & selesai
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(lariId: lari.id),
                            // Navigasi ke DetailPage berdasarkan id
                          ),
                        );
                      },
                      child: const Text("Detail"),
                      // Tombol untuk membuka detail
                    ),
                  ),
                );
              },
            ),
    );
  }
}
