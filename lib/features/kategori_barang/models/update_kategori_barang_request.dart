class UpdateKategoriBarangRequest {
  final String? namaKategori;
  final String? kodeKategori;
  final String? deskripsi;
  final bool? aktif;

  UpdateKategoriBarangRequest({
    this.namaKategori,
    this.kodeKategori,
    this.deskripsi,
    this.aktif,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (namaKategori != null) data['nama_kategori'] = namaKategori;
    if (kodeKategori != null) data['kode_kategori'] = kodeKategori;
    if (deskripsi != null) data['deskripsi'] = deskripsi;
    if (aktif != null) data['aktif'] = aktif;
    
    return data;
  }

  factory UpdateKategoriBarangRequest.fromJson(Map<String, dynamic> json) {
    return UpdateKategoriBarangRequest(
      namaKategori: json['nama_kategori']?.toString(),
      kodeKategori: json['kode_kategori']?.toString(),
      deskripsi: json['deskripsi']?.toString(),
      aktif: json['aktif'],
    );
  }

  // Validation methods
  String? validateNamaKategori() {
    if (namaKategori == null) return null;
    if (namaKategori!.trim().isEmpty) {
      return 'Nama kategori tidak boleh kosong';
    }
    if (namaKategori!.trim().length < 2) {
      return 'Nama kategori minimal 2 karakter';
    }
    if (namaKategori!.trim().length > 100) {
      return 'Nama kategori maksimal 100 karakter';
    }
    return null;
  }

  String? validateKodeKategori() {
    if (kodeKategori == null) return null;
    if (kodeKategori!.trim().isEmpty) {
      return 'Kode kategori tidak boleh kosong';
    }
    if (kodeKategori!.trim().length < 2) {
      return 'Kode kategori minimal 2 karakter';
    }
    if (kodeKategori!.trim().length > 10) {
      return 'Kode kategori maksimal 10 karakter';
    }
    // Check if contains only letters and numbers
    if (!RegExp(r'^[A-Za-z0-9-_]+$').hasMatch(kodeKategori!.trim())) {
      return 'Kode kategori hanya boleh berisi huruf, angka, - dan _';
    }
    return null;
  }

  String? validateDeskripsi() {
    if (deskripsi == null) return null;
    if (deskripsi!.trim().length > 500) {
      return 'Deskripsi maksimal 500 karakter';
    }
    return null;
  }

  List<String> validate() {
    final errors = <String>[];
    
    final namaError = validateNamaKategori();
    if (namaError != null) errors.add(namaError);
    
    final kodeError = validateKodeKategori();
    if (kodeError != null) errors.add(kodeError);
    
    final deskripsiError = validateDeskripsi();
    if (deskripsiError != null) errors.add(deskripsiError);
    
    return errors;
  }

  bool get isValid => validate().isEmpty;
  bool get hasData => 
      namaKategori != null || 
      kodeKategori != null || 
      deskripsi != null || 
      aktif != null;

  @override
  String toString() {
    return 'UpdateKategoriBarangRequest(namaKategori: $namaKategori, kodeKategori: $kodeKategori, aktif: $aktif)';
  }
}