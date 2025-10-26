class CreateKategoriBarangRequest {
  final String namaKategori;
  final String kodeKategori;
  final String? deskripsi;
  final bool aktif;

  CreateKategoriBarangRequest({
    required this.namaKategori,
    required this.kodeKategori,
    this.deskripsi,
    this.aktif = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama_kategori': namaKategori,
      'kode_kategori': kodeKategori,
      if (deskripsi != null && deskripsi!.isNotEmpty) 'deskripsi': deskripsi,
      'aktif': aktif,
    };
  }

  factory CreateKategoriBarangRequest.fromJson(Map<String, dynamic> json) {
    return CreateKategoriBarangRequest(
      namaKategori: json['nama_kategori']?.toString() ?? '',
      kodeKategori: json['kode_kategori']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      aktif: json['aktif'] ?? true,
    );
  }

  // Validation methods
  String? validateNamaKategori() {
    if (namaKategori.trim().isEmpty) {
      return 'Nama kategori tidak boleh kosong';
    }
    if (namaKategori.trim().length < 2) {
      return 'Nama kategori minimal 2 karakter';
    }
    if (namaKategori.trim().length > 100) {
      return 'Nama kategori maksimal 100 karakter';
    }
    return null;
  }

  String? validateKodeKategori() {
    if (kodeKategori.trim().isEmpty) {
      return 'Kode kategori tidak boleh kosong';
    }
    if (kodeKategori.trim().length < 2) {
      return 'Kode kategori minimal 2 karakter';
    }
    if (kodeKategori.trim().length > 10) {
      return 'Kode kategori maksimal 10 karakter';
    }
    // Check if contains only letters and numbers
    if (!RegExp(r'^[A-Za-z0-9-_]+$').hasMatch(kodeKategori.trim())) {
      return 'Kode kategori hanya boleh berisi huruf, angka, - dan _';
    }
    return null;
  }

  String? validateDeskripsi() {
    if (deskripsi != null && deskripsi!.trim().length > 500) {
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

  @override
  String toString() {
    return 'CreateKategoriBarangRequest(namaKategori: $namaKategori, kodeKategori: $kodeKategori, aktif: $aktif)';
  }
}