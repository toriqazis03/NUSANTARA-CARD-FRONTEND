import 'package:equatable/equatable.dart';

class Gudang extends Equatable {
  final int id;
  final String namaGudang;
  final String alamat;
  final double totalKapasitas;
  final double panjang;
  final double lebar;
  final double tinggi;
  final bool aktif;
  final double? kapasitasTerpakai;
  final double? persentasePenggunaan;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Gudang({
    required this.id,
    required this.namaGudang,
    required this.alamat,
    required this.totalKapasitas,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.aktif,
    this.kapasitasTerpakai,
    this.persentasePenggunaan,
    this.createdAt,
    this.updatedAt,
  });

  factory Gudang.fromJson(Map<String, dynamic> json) {
    return Gudang(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      namaGudang: json['nama_gudang'] as String,
      alamat: json['alamat'] as String,
      totalKapasitas: _parseDouble(json['total_kapasitas']),
      panjang: _parseDouble(json['panjang']),
      lebar: _parseDouble(json['lebar']),
      tinggi: _parseDouble(json['tinggi']),
      aktif: json['aktif'] is bool 
          ? json['aktif'] as bool 
          : (json['aktif'].toString() == 'true' || json['aktif'].toString() == '1'),
      kapasitasTerpakai: json['kapasitas_terpakai'] != null
          ? _parseDouble(json['kapasitas_terpakai'])
          : null,
      persentasePenggunaan: json['persentase_penggunaan'] != null
          ? _parseDouble(json['persentase_penggunaan'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_gudang': namaGudang,
      'alamat': alamat,
      'total_kapasitas': totalKapasitas,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      'aktif': aktif,
      if (kapasitasTerpakai != null) 'kapasitas_terpakai': kapasitasTerpakai,
      if (persentasePenggunaan != null) 'persentase_penggunaan': persentasePenggunaan,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  // Helper method untuk mendapatkan volume
  double get volume => panjang * lebar * tinggi;

  // Helper method untuk status string
  String get statusText => aktif ? 'Aktif' : 'Tidak Aktif';

  // Helper method untuk kapasitas tersisa
  double get kapasitasTersisa => totalKapasitas - (kapasitasTerpakai ?? 0);

  // Helper method untuk format dimensi
  String get dimensiText => '${panjang.toStringAsFixed(1)} × ${lebar.toStringAsFixed(1)} × ${tinggi.toStringAsFixed(1)} m';

  // Helper method untuk parsing double yang aman
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  @override
  List<Object?> get props => [
        id,
        namaGudang,
        alamat,
        totalKapasitas,
        panjang,
        lebar,
        tinggi,
        aktif,
        kapasitasTerpakai,
        persentasePenggunaan,
        createdAt,
        updatedAt,
      ];
}