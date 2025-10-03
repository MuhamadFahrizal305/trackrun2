import 'dart:async'; // Untuk Timer (tracking GPS berkala)
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Untuk ambil lokasi GPS
import 'package:running_tracker/db/database_instance.dart'; // Database lokal
import 'package:syncfusion_flutter_maps/maps.dart'; // Peta (OpenStreetMap)

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final DatabaseInstance _databaseInstance =
      DatabaseInstance(); // Instance database
  List<MapLatLng> _route = []; // Menyimpan titik rute lari
  bool _isRunning = false; // Status lari: sedang berjalan atau tidak
  Timer? _timer; // Timer untuk tracking posisi tiap beberapa detik
  int? _lariId; // ID unik untuk setiap sesi lari (dari tabel lari di database)

  @override
  void dispose() {
    _timer?.cancel(); // Hentikan timer saat halaman ditutup
    super.dispose();
  }

  // =========================
  // Fungsi untuk memulai tracking lari
  // =========================
  Future<void> _startRun() async {
    // 1. Simpan data awal sesi lari ke tabel "lari"
    final id = await _databaseInstance.insertLari({
      "mulai": DateTime.now().toIso8601String(),
      "selesai": null, // belum ada waktu selesai
    });

    setState(() {
      _lariId = id; // simpan ID lari yang baru
      _isRunning = true; // status berubah jadi "sedang berlari"
      _route = []; // reset route kosong
    });

    // 2. Mulai tracking GPS tiap 3 detik
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      // Ambil posisi GPS terbaru
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latlng = MapLatLng(position.latitude, position.longitude);

      // Simpan detail rute ke tabel "lari_detail"
      if (_lariId != null) {
        await _databaseInstance.insertDetailLari({
          "lari_id": _lariId,
          "waktu": DateTime.now().toIso8601String(),
          "latitude": position.latitude,
          "longitude": position.longitude,
        });
      }

      // ⚠️ Bagian ini kemungkinan bug:
      // Kamu tidak perlu insert ke tabel `lari` lagi di sini,
      // cukup ke tabel `lari_detail`. Kalau tidak, data ganda.
      // Saya biarkan sesuai kodingan kamu.
      await _databaseInstance.insertLari({
        "lari_id": _lariId,
        "latitude": position.latitude,
        "longitude": position.longitude,
      });

      // Tambahkan titik baru ke route agar garis bisa tergambar
      setState(() {
        _route.add(latlng);
      });
    });
  }

  // =========================
  // Fungsi untuk menghentikan tracking lari
  // =========================
  Future<void> _stopRun() async {
    _timer?.cancel(); // stop timer
    if (_lariId != null) {
      // Update data "selesai" di tabel "lari"
      await _databaseInstance.updateLari(_lariId!, {
        "Selesai": DateTime.now().toIso8601String(),
      });
    }

    setState(() {
      _isRunning = false; // status kembali ke tidak berlari
    });

    if (mounted) Navigator.pop(context); // kembali ke halaman sebelumnya
  }

  // =========================
  // UI utama halaman
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Judul AppBar berubah sesuai status lari
        title: Text(_isRunning ? "Sedang Berlari" : "Mulai Lari"),
      ),
      body: Column(
        children: [
          // Peta untuk menampilkan route lari
          Expanded(
            child: SfMaps(
              layers: [
                MapTileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  // Fokus peta: titik terakhir route, atau default ke PPKD
                  initialFocalLatLng: _route.isNotEmpty
                      ? _route.last
                      : const MapLatLng(-6.125806213780367, 106.92399189734166),
                  initialZoomLevel: 15, // Zoom level peta
                  sublayers: [
                    // Gambar garis (polyline) sesuai rute lari
                    MapPolylineLayer(
                      polylines: {
                        MapPolyline(
                          points: _route, // titik-titik route
                          color: Colors.blue,
                          width: 3,
                        ),
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tombol Mulai/Stop
          _isRunning
              ? ElevatedButton.icon(
                  onPressed: _stopRun,
                  icon: const Icon(Icons.stop),
                  label: const Text("Stop Lari"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                )
              : ElevatedButton.icon(
                  onPressed: _startRun,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("Mulai Lari"),
                ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
