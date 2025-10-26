class UpdateBarangRequest {
  final String? namaBarang;
  final int? kategoriBarangId;
  final double? panjang;
  final double? lebar;
  final double? tinggi;
  final double? berat;
  final bool? mudahPecah;
  final String? prioritas;
  final String? deskripsi;
  final bool? aktif;

  UpdateBarangRequest({
    this.namaBarang,
    this.kategoriBarangId,
    this.panjang,
    this.lebar,
    this.tinggi,
    this.berat,
    this.mudahPecah,
    this.prioritas,
    this.deskripsi,
    this.aktif,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (namaBarang != null) json['nama_barang'] = namaBarang;
    if (kategoriBarangId != null) json['kategori_barang_id'] = kategoriBarangId;
    if (panjang != null) json['panjang'] = panjang;
    if (lebar != null) json['lebar'] = lebar;
    if (tinggi != null) json['tinggi'] = tinggi;
    if (berat != null) json['berat'] = berat;
    if (mudahPecah != null) json['mudah_pecah'] = mudahPecah;
    if (prioritas != null) json['prioritas'] = prioritas;
    if (deskripsi != null) json['deskripsi'] = deskripsi;
    if (aktif != null) json['aktif'] = aktif;

    return json;
  }

  // Validation methods
  bool get isValid {
    return validate().isEmpty && hasUpdates;
  }

  bool get hasUpdates {
    return namaBarang != null ||
           kategoriBarangId != null ||
           panjang != null ||
           lebar != null ||
           tinggi != null ||
           berat != null ||
           mudahPecah != null ||
           prioritas != null ||
           deskripsi != null ||
           aktif != null;
  }

  List<String> validate() {
    final errors = <String>[];

    if (namaBarang != null) {
      if (namaBarang!.trim().isEmpty) {
        errors.add('Nama barang tidak boleh kosong');
      } else if (namaBarang!.trim().length < 3) {
        errors.add('Nama barang minimal 3 karakter');
      }
    }

    if (kategoriBarangId != null && kategoriBarangId! <= 0) {
      errors.add('Kategori barang harus dipilih');
    }

    if (panjang != null && panjang! <= 0) {
      errors.add('Panjang harus lebih dari 0');
    }

    if (lebar != null && lebar! <= 0) {
      errors.add('Lebar harus lebih dari 0');
    }

    if (tinggi != null && tinggi! <= 0) {
      errors.add('Tinggi harus lebih dari 0');
    }

    if (berat != null && berat! <= 0) {
      errors.add('Berat harus lebih dari 0');
    }

    if (prioritas != null && !['rendah', 'sedang', 'tinggi'].contains(prioritas!.toLowerCase())) {
      errors.add('Prioritas harus rendah, sedang, atau tinggi');
    }

    return errors;
  }

  // Helper getters
  double? get volume {
    if (panjang != null && lebar != null && tinggi != null) {
      return panjang! * lebar! * tinggi!;
    }
    return null;
  }

  @override
  String toString() {
    return 'UpdateBarangRequest(hasUpdates: $hasUpdates)';
  }
}