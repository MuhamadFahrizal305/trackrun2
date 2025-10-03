import 'dart:convert';
// untuk encode/decode JSON

// Fungsi helper untuk parsing dari String JSON → objek LariDetailModel
LariDetailModel lariDetailModelFromJson(String str) =>
    LariDetailModel.fromJson(json.decode(str));

// Fungsi helper untuk parsing dari objek LariDetailModel → String JSON
String lariDetailModelToJson(LariDetailModel data) =>
    json.encode(data.toJson());

// Model detail lari → representasi titik koordinat + waktu
class LariDetailModel {
  LariDetailModel({
    required this.id,
    required this.lariId,
    required this.waktu,
    required this.latitude,
    required this.longitude,
  });

  int id; // primary key (unik)
  int lariId; // foreign key → menghubungkan ke tabel lari
  String waktu; // waktu pengambilan titik (format String)
  double latitude; // koordinat latitude
  double longitude; // koordinat longitude

  // Factory → buat objek dari Map JSON
  factory LariDetailModel.fromJson(Map<String, dynamic> json) =>
      LariDetailModel(
        id: json["id"],
        lariId: json["lari_id"],
        waktu: json["waktu"],
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  // Konversi objek → Map JSON
  Map<String, dynamic> toJson() => {
    "id": id,
    "lari_id": lariId,
    "waktu": waktu,
    "latitude": latitude,
    "longitude": longitude,
  };
}
