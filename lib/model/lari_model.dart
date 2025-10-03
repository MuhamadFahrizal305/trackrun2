import 'dart:convert';
// Import untuk encode/decode JSON

// Fungsi helper untuk konversi dari JSON String ke LariModel
LariModel lariModelFromJson(String str) => LariModel.fromJson(json.decode(str));

// Fungsi helper untuk konversi dari LariModel ke JSON String
String lariModelToJson(LariModel data) => json.encode(data.toJson());

class LariModel {
  // Constructor wajib id, mulai; selesai bisa null
  LariModel({required this.id, required this.mulai, required this.selesai});

  int id; // ID data
  DateTime mulai; // Waktu mulai lari
  DateTime? selesai; // Waktu selesai (boleh null)

  // Factory untuk membuat objek LariModel dari Map JSON
  factory LariModel.fromJson(Map<String, dynamic> json) => LariModel(
    id: json['id'],
    mulai: DateTime.parse(json['mulai']),
    selesai: json["selesai"] != null ? DateTime.parse(json["selesai"]) : null,
  );

  // Konversi objek ke bentuk Map JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'mulai': mulai.toIso8601String(), // Format ISO standard
    'selesai': selesai?.toIso8601String(), // Null safety
  };

  // Hitung durasi lari, hasilnya Duration atau null kalau selesai belum ada
  Duration? get durasi => selesai == null ? null : selesai!.difference(mulai);

  // Format durasi agar lebih mudah dibaca
  String get durasiFormat {
    if (durasi == null) return "-"; // kalau belum selesai

    final d = durasi!;
    final jam = d.inHours; // total jam
    final menit = d.inMinutes % 60; // sisa menit
    final detik = d.inSeconds % 60; // sisa detik

    if (jam > 0) return "$jam jam $menit menit $detik detik";
    if (menit > 0) return "$menit menit $detik detik";
    return "$detik detik";
  }
}
