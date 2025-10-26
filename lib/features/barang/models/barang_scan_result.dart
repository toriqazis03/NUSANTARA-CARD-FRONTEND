class BarangScanResult {
  final int id;
  final String kodeBarang;
  final String namaBarang;
  final int kategoriBarangId;
  final double panjang;
  final double lebar;
  final double tinggi;
  final double berat;
  final bool mudahPecah;
  final String prioritas;
  final String? deskripsi;
  final String? barcode;
  final bool aktif;
  final double volume;
  final String totalStok;
  final String dimensi;
  final String prioritasText;
  final String statusText;
  final String mudahPecahText;
  final DateTime createdAt;
  final DateTime updatedAt;
  final KategoriBarangScan? kategoriBarang;
  final List<PenempatanBarangScan> penempatanBarang;

  BarangScanResult({
    required this.id,
    required this.kodeBarang,
    required this.namaBarang,
    required this.kategoriBarangId,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.berat,
    required this.mudahPecah,
    required this.prioritas,
    this.deskripsi,
    this.barcode,
    required this.aktif,
    required this.volume,
    required this.totalStok,
    required this.dimensi,
    required this.prioritasText,
    required this.statusText,
    required this.mudahPecahText,
    required this.createdAt,
    required this.updatedAt,
    this.kategoriBarang,
    required this.penempatanBarang,
  });

  factory BarangScanResult.fromJson(Map<String, dynamic> json) {
    return BarangScanResult(
      id: json['id'] ?? 0,
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      kategoriBarangId: json['kategori_barang_id'] ?? 0,
      panjang: double.tryParse(json['panjang']?.toString() ?? '0') ?? 0.0,
      lebar: double.tryParse(json['lebar']?.toString() ?? '0') ?? 0.0,
      tinggi: double.tryParse(json['tinggi']?.toString() ?? '0') ?? 0.0,
      berat: double.tryParse(json['berat']?.toString() ?? '0') ?? 0.0,
      mudahPecah: json['mudah_pecah'] == true,
      prioritas: json['prioritas']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      barcode: json['barcode']?.toString(),
      aktif: json['aktif'] == true,
      volume: double.tryParse(json['volume']?.toString() ?? '0') ?? 0.0,
      totalStok: json['total_stok']?.toString() ?? '0',
      dimensi: json['dimensi']?.toString() ?? '',
      prioritasText: json['prioritas_text']?.toString() ?? '',
      statusText: json['status_text']?.toString() ?? '',
      mudahPecahText: json['mudah_pecah_text']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      kategoriBarang: json['kategori_barang'] != null 
          ? KategoriBarangScan.fromJson(json['kategori_barang'])
          : null,
      penempatanBarang: (json['penempatan_barang'] as List<dynamic>?)
          ?.map((e) => PenempatanBarangScan.fromJson(e))
          .toList() ?? [],
    );
  }

  String get namaKategori => kategoriBarang?.namaKategori ?? '';
}

class KategoriBarangScan {
  final int id;
  final String namaKategori;
  final String kodeKategori;
  final String? deskripsi;
  final bool aktif;
  final int jumlahBarang;
  final String statusText;
  final DateTime createdAt;
  final DateTime updatedAt;

  KategoriBarangScan({
    required this.id,
    required this.namaKategori,
    required this.kodeKategori,
    this.deskripsi,
    required this.aktif,
    required this.jumlahBarang,
    required this.statusText,
    required this.createdAt,
    required this.updatedAt,
  });

  factory KategoriBarangScan.fromJson(Map<String, dynamic> json) {
    return KategoriBarangScan(
      id: json['id'] ?? 0,
      namaKategori: json['nama_kategori']?.toString() ?? '',
      kodeKategori: json['kode_kategori']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      aktif: json['aktif'] == true,
      jumlahBarang: json['jumlah_barang'] ?? 0,
      statusText: json['status_text']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class PenempatanBarangScan {
  final int id;
  final int gudangId;
  final int areaGudangId;
  final int barangId;
  final int jumlah;
  final DateTime tanggalPenempatan;
  final DateTime? tanggalKadaluarsa;
  final String status;
  final String? keterangan;
  final int dibuatOleh;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AreaGudangScan? areaGudang;

  PenempatanBarangScan({
    required this.id,
    required this.gudangId,
    required this.areaGudangId,
    required this.barangId,
    required this.jumlah,
    required this.tanggalPenempatan,
    this.tanggalKadaluarsa,
    required this.status,
    this.keterangan,
    required this.dibuatOleh,
    required this.createdAt,
    required this.updatedAt,
    this.areaGudang,
  });

  factory PenempatanBarangScan.fromJson(Map<String, dynamic> json) {
    return PenempatanBarangScan(
      id: json['id'] ?? 0,
      gudangId: json['gudang_id'] ?? 0,
      areaGudangId: json['area_gudang_id'] ?? 0,
      barangId: json['barang_id'] ?? 0,
      jumlah: json['jumlah'] ?? 0,
      tanggalPenempatan: DateTime.tryParse(json['tanggal_penempatan']?.toString() ?? '') ?? DateTime.now(),
      tanggalKadaluarsa: json['tanggal_kadaluarsa'] != null 
          ? DateTime.tryParse(json['tanggal_kadaluarsa'].toString())
          : null,
      status: json['status']?.toString() ?? '',
      keterangan: json['keterangan']?.toString(),
      dibuatOleh: json['dibuat_oleh'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      areaGudang: json['area_gudang'] != null 
          ? AreaGudangScan.fromJson(json['area_gudang'])
          : null,
    );
  }
}

class AreaGudangScan {
  final int id;
  final int gudangId;
  final String kodeArea;
  final String namaArea;
  final String koordinatX;
  final String koordinatY;
  final String panjang;
  final String lebar;
  final String tinggi;
  final String kapasitas;
  final String kapasitasTerpakai;
  final bool tersedia;
  final String jenisArea;
  final DateTime createdAt;
  final DateTime updatedAt;
  final GudangScan? gudang;

  AreaGudangScan({
    required this.id,
    required this.gudangId,
    required this.kodeArea,
    required this.namaArea,
    required this.koordinatX,
    required this.koordinatY,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.kapasitas,
    required this.kapasitasTerpakai,
    required this.tersedia,
    required this.jenisArea,
    required this.createdAt,
    required this.updatedAt,
    this.gudang,
  });

  factory AreaGudangScan.fromJson(Map<String, dynamic> json) {
    return AreaGudangScan(
      id: json['id'] ?? 0,
      gudangId: json['gudang_id'] ?? 0,
      kodeArea: json['kode_area']?.toString() ?? '',
      namaArea: json['nama_area']?.toString() ?? '',
      koordinatX: json['koordinat_x']?.toString() ?? '0',
      koordinatY: json['koordinat_y']?.toString() ?? '0',
      panjang: json['panjang']?.toString() ?? '0',
      lebar: json['lebar']?.toString() ?? '0',
      tinggi: json['tinggi']?.toString() ?? '0',
      kapasitas: json['kapasitas']?.toString() ?? '0',
      kapasitasTerpakai: json['kapasitas_terpakai']?.toString() ?? '0',
      tersedia: json['tersedia'] == true,
      jenisArea: json['jenis_area']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      gudang: json['gudang'] != null 
          ? GudangScan.fromJson(json['gudang'])
          : null,
    );
  }
}

class GudangScan {
  final int id;
  final String namaGudang;
  final String alamat;
  final String totalKapasitas;
  final String kapasitasTerpakai;
  final String panjang;
  final String lebar;
  final String tinggi;
  final bool aktif;
  final DateTime createdAt;
  final DateTime updatedAt;

  GudangScan({
    required this.id,
    required this.namaGudang,
    required this.alamat,
    required this.totalKapasitas,
    required this.kapasitasTerpakai,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.aktif,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GudangScan.fromJson(Map<String, dynamic> json) {
    return GudangScan(
      id: json['id'] ?? 0,
      namaGudang: json['nama_gudang']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      totalKapasitas: json['total_kapasitas']?.toString() ?? '0',
      kapasitasTerpakai: json['kapasitas_terpakai']?.toString() ?? '0',
      panjang: json['panjang']?.toString() ?? '0',
      lebar: json['lebar']?.toString() ?? '0',
      tinggi: json['tinggi']?.toString() ?? '0',
      aktif: json['aktif'] == true,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}