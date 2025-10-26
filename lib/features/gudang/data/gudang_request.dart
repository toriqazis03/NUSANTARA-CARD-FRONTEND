import 'package:equatable/equatable.dart';

class CreateGudangRequest extends Equatable {
  final String namaGudang;
  final String alamat;
  final double totalKapasitas;
  final double panjang;
  final double lebar;
  final double tinggi;
  final bool? aktif;

  const CreateGudangRequest({
    required this.namaGudang,
    required this.alamat,
    required this.totalKapasitas,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    this.aktif,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama_gudang': namaGudang,
      'alamat': alamat,
      'total_kapasitas': totalKapasitas,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      if (aktif != null) 'aktif': aktif,
    };
  }

  @override
  List<Object?> get props => [
        namaGudang,
        alamat,
        totalKapasitas,
        panjang,
        lebar,
        tinggi,
        aktif,
      ];
}

class UpdateGudangRequest extends Equatable {
  final String? namaGudang;
  final String? alamat;
  final double? totalKapasitas;
  final double? panjang;
  final double? lebar;
  final double? tinggi;
  final bool? aktif;

  const UpdateGudangRequest({
    this.namaGudang,
    this.alamat,
    this.totalKapasitas,
    this.panjang,
    this.lebar,
    this.tinggi,
    this.aktif,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (namaGudang != null) data['nama_gudang'] = namaGudang;
    if (alamat != null) data['alamat'] = alamat;
    if (totalKapasitas != null) data['total_kapasitas'] = totalKapasitas;
    if (panjang != null) data['panjang'] = panjang;
    if (lebar != null) data['lebar'] = lebar;
    if (tinggi != null) data['tinggi'] = tinggi;
    if (aktif != null) data['aktif'] = aktif;
    
    return data;
  }

  bool get isEmpty => namaGudang == null &&
      alamat == null &&
      totalKapasitas == null &&
      panjang == null &&
      lebar == null &&
      tinggi == null &&
      aktif == null;

  @override
  List<Object?> get props => [
        namaGudang,
        alamat,
        totalKapasitas,
        panjang,
        lebar,
        tinggi,
        aktif,
      ];
}