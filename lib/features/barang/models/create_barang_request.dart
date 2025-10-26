class CreateBarangRequest {
  final String? kodeBarang;
  final String namaBarang;
  final int kategoriBarangId;
  final double panjang;
  final double lebar;
  final double tinggi;
  final double berat;
  final bool mudahPecah;
  final String prioritas;
  final String? deskripsi;
  final bool aktif;

  CreateBarangRequest({
    this.kodeBarang,
    required this.namaBarang,
    required this.kategoriBarangId,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.berat,
    this.mudahPecah = false,
    this.prioritas = 'sedang',
    this.deskripsi,
    this.aktif = true,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'nama_barang': namaBarang,
      'kategori_barang_id': kategoriBarangId,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      'berat': berat,
      'mudah_pecah': mudahPecah,
      'prioritas': prioritas,
      'aktif': aktif,
    };

    if (kodeBarang != null && kodeBarang!.isNotEmpty) {
      json['kode_barang'] = kodeBarang;
    }

    if (deskripsi != null && deskripsi!.isNotEmpty) {
      json['deskripsi'] = deskripsi;
    }

    return json;
  }

  // Validation methods
  bool get isValid {
    return validate().isEmpty;
  }

  List<String> validate() {
    final errors = <String>[];

    if (namaBarang.trim().isEmpty) {
      errors.add('Nama barang harus diisi');
    }

    if (namaBarang.trim().length < 3) {
      errors.add('Nama barang minimal 3 karakter');
    }

    if (kategoriBarangId <= 0) {
      errors.add('Kategori barang harus dipilih');
    }

    if (panjang <= 0) {
      errors.add('Panjang harus lebih dari 0');
    }

    if (lebar <= 0) {
      errors.add('Lebar harus lebih dari 0');
    }

    if (tinggi <= 0) {
      errors.add('Tinggi harus lebih dari 0');
    }

    if (berat <= 0) {
      errors.add('Berat harus lebih dari 0');
    }

    if (!['rendah', 'sedang', 'tinggi'].contains(prioritas.toLowerCase())) {
      errors.add('Prioritas harus rendah, sedang, atau tinggi');
    }

    if (kodeBarang != null && kodeBarang!.isNotEmpty && kodeBarang!.length < 3) {
      errors.add('Kode barang minimal 3 karakter');
    }

    return errors;
  }

  // Helper getters
  double get volume => panjang * lebar * tinggi;

  @override
  String toString() {
    return 'CreateBarangRequest(namaBarang: $namaBarang, kategoriBarangId: $kategoriBarangId)';
  }
}