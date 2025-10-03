import 'package:flutter/material.dart';
import 'package:running_tracker/db/database_instance.dart';
import 'package:running_tracker/model/lari_model.dart';
import 'package:syncfusion_flutter_maps/maps.dart';

// Halaman Detail untuk menampilkan info detail lari + rute di map

class DetailPage extends StatefulWidget {
  final int lariId; // ID lari yang akan ditampilkan detailnya
  const DetailPage({Key? key, required this.lariId}) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final DatabaseInstance _databaseInstance = DatabaseInstance(); // koneksi DB
  List<MapLatLng> _route = []; // data rute (list titik koordinat)
  LariModel? _lari; // data lari spesifik
  bool _loading = true; // indikator loading

  @override
  void initState() {
    super.initState();
    _loadData(); // ambil data saat pertama kali dibuka
  }

  Future<void> _loadData() async {
    final detail = await _databaseInstance.getDetailLari(widget.lariId);
    // ambil data rute (koordinat)

    final allLari = await _databaseInstance.getAllLari();
    // ambil semua data lari

    final lari = allLari.firstWhere((e) => e.id == widget.lariId);
    // cari data lari sesuai ID

    setState(() {
      _route = detail; // simpan rute
      _lari = lari; // simpan detail lari
      _loading = false; // matikan indikator loading
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      // kalau masih loading tampilkan spinner
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Lari")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Map rute lari
            Expanded(
              child: SfMaps(
                layers: [
                  MapTileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    // gunakan tile OSM
                    initialZoomLevel: 15,
                    // zoom awal
                    initialFocalLatLng: _route.isNotEmpty
                        ? _route
                              .first // fokus ke titik awal
                        : const MapLatLng(
                            -6.125806213780367,
                            106.92399189734166,
                          ),
                    initialMarkersCount: _route.isNotEmpty ? 2 : 0,
                    markerBuilder: (BuildContext context, int index) {
                      if (index == 0) {
                        // titik awal
                        return MapMarker(
                          latitude: _route.first.latitude,
                          longitude: _route.first.longitude,
                          child: const Icon(
                            Icons.flag,
                            color: Colors.green,
                            size: 30,
                          ),
                        );
                      } else {
                        // titik akhir (❗masih pakai first, harusnya pakai last)
                        return MapMarker(
                          latitude: _route.first.latitude,
                          longitude: _route.first.longitude,
                          child: const Icon(
                            Icons.stop,
                            color: Colors.red,
                            size: 30,
                          ),
                        );
                      }
                    },
                    sublayers: [
                      // garis rute lari (polyline)
                      MapPolylineLayer(
                        polylines: {
                          MapPolyline(
                            points: _route,
                            color: Colors.red,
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

            // Info waktu mulai
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Waktu Mulai"),
                Text(_lari!.mulai.toLocal().toString().substring(11, 16)),
              ],
            ),

            // Info waktu selesai
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Waktu Selesai"),
                Text(
                  _lari!.selesai?.toLocal().toString().substring(11, 16) ?? "-",
                ),
              ],
            ),

            // Info durasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text("Durasi"), Text(_lari!.durasiFormat)],
            ),

            //info titik
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text("Titik"), Text(("${_route.length}"))],
            ),
          ],
        ),
      ),
    );
  }
}
