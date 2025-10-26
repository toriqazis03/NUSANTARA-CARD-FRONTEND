class PenempatanBarang {
  final int id;
  final int gudangId;
  final int areaGudangId;
  final int barangId;
  final int jumlah;
  final DateTime tanggalPenempatan;
  final DateTime? tanggalKadaluarsa;
  final String status;
  final String? keterangan;
  final double totalVolume;
  final bool isKadaluarsa;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Relations
  final Gudang? gudang;
  final AreaGudang? areaGudang;
  final BarangInPenempatan? barang;
  final User? dibuatOleh;

  PenempatanBarang({
    required this.id,
    required this.gudangId,
    required this.areaGudangId,
    required this.barangId,
    required this.jumlah,
    required this.tanggalPenempatan,
    this.tanggalKadaluarsa,
    required this.status,
    this.keterangan,
    required this.totalVolume,
    required this.isKadaluarsa,
    required this.createdAt,
    required this.updatedAt,
    this.gudang,
    this.areaGudang,
    this.barang,
    this.dibuatOleh,
  });

  factory PenempatanBarang.fromJson(Map<String, dynamic> json) {
    return PenempatanBarang(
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
      totalVolume: double.tryParse(json['total_volume']?.toString() ?? '0') ?? 0.0,
      isKadaluarsa: json['is_kadaluarsa'] == true,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      gudang: json['gudang'] != null ? Gudang.fromJson(json['gudang']) : null,
      areaGudang: json['area_gudang'] != null ? AreaGudang.fromJson(json['area_gudang']) : null,
      barang: json['barang'] != null ? BarangInPenempatan.fromJson(json['barang']) : null,
      dibuatOleh: json['dibuat_oleh'] != null ? User.fromJson(json['dibuat_oleh']) : null,
    );
  }

  String get statusText {
    switch (status.toLowerCase()) {
      case 'ditempatkan':
        return 'Ditempatkan';
      case 'direservasi':
        return 'Direservasi';
      case 'diambil':
        return 'Diambil';
      default:
        return status;
    }
  }

  String get formattedTanggalPenempatan {
    return '${tanggalPenempatan.day.toString().padLeft(2, '0')}/${tanggalPenempatan.month.toString().padLeft(2, '0')}/${tanggalPenempatan.year}';
  }

  String? get formattedTanggalKadaluarsa {
    if (tanggalKadaluarsa == null) return null;
    return '${tanggalKadaluarsa!.day.toString().padLeft(2, '0')}/${tanggalKadaluarsa!.month.toString().padLeft(2, '0')}/${tanggalKadaluarsa!.year}';
  }

  int? get hariTersisa {
    if (tanggalKadaluarsa == null) return null;
    final now = DateTime.now();
    return tanggalKadaluarsa!.difference(now).inDays;
  }
}

class Gudang {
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

  Gudang({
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

  factory Gudang.fromJson(Map<String, dynamic> json) {
    return Gudang(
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

class AreaGudang {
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
  final Gudang? gudang;

  AreaGudang({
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

  factory AreaGudang.fromJson(Map<String, dynamic> json) {
    return AreaGudang(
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
      gudang: json['gudang'] != null ? Gudang.fromJson(json['gudang']) : null,
    );
  }

  double get kapasitasDouble => double.tryParse(kapasitas) ?? 0.0;
  double get kapasitasTerpakaiDouble => double.tryParse(kapasitasTerpakai) ?? 0.0;
  double get kapasitasTersisa => kapasitasDouble - kapasitasTerpakaiDouble;
  double get persentasePenggunaan => kapasitasDouble > 0 ? (kapasitasTerpakaiDouble / kapasitasDouble) * 100 : 0;
}

class BarangInPenempatan {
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
  final bool aktif;
  final String? barcode;
  final DateTime createdAt;
  final DateTime updatedAt;

  BarangInPenempatan({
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
    required this.aktif,
    this.barcode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BarangInPenempatan.fromJson(Map<String, dynamic> json) {
    return BarangInPenempatan(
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
      aktif: json['aktif'] == true,
      barcode: json['barcode']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  double get volume => panjang * lebar * tinggi;
  String get dimensi => '${panjang.toStringAsFixed(2)} x ${lebar.toStringAsFixed(2)} x ${tinggi.toStringAsFixed(2)} cm';
  
  String get prioritasText {
    switch (prioritas.toLowerCase()) {
      case 'rendah':
        return 'Rendah';
      case 'sedang':
        return 'Sedang';
      case 'tinggi':
        return 'Tinggi';
      default:
        return 'Sedang';
    }
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final DateTime? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      emailVerifiedAt: json['email_verified_at'] != null 
          ? DateTime.tryParse(json['email_verified_at'].toString())
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class PenempatanBarangListResponse {
  final List<PenempatanBarang> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  PenempatanBarangListResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
  });

  factory PenempatanBarangListResponse.fromJson(Map<String, dynamic> json) {
    return PenempatanBarangListResponse(
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => PenempatanBarang.fromJson(e))
          .toList() ?? [],
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      from: json['from'] ?? 0,
      to: json['to'] ?? 0,
    );
  }

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
}

class CreatePenempatanBarangRequest {
  final int gudangId;
  final int areaGudangId;
  final int barangId;
  final int jumlah;
  final DateTime tanggalPenempatan;
  final DateTime? tanggalKadaluarsa;
  final String status;
  final String? keterangan;

  CreatePenempatanBarangRequest({
    required this.gudangId,
    required this.areaGudangId,
    required this.barangId,
    required this.jumlah,
    required this.tanggalPenempatan,
    this.tanggalKadaluarsa,
    this.status = 'ditempatkan',
    this.keterangan,
  });

  Map<String, dynamic> toJson() {
    return {
      'gudang_id': gudangId,
      'area_gudang_id': areaGudangId,
      'barang_id': barangId,
      'jumlah': jumlah,
      'tanggal_penempatan': tanggalPenempatan.toIso8601String().split('T')[0],
      if (tanggalKadaluarsa != null)
        'tanggal_kadaluarsa': tanggalKadaluarsa!.toIso8601String().split('T')[0],
      'status': status,
      if (keterangan != null) 'keterangan': keterangan,
    };
  }
}

class UpdatePenempatanBarangRequest {
  final int? jumlah;
  final DateTime? tanggalKadaluarsa;
  final String? status;
  final String? keterangan;

  UpdatePenempatanBarangRequest({
    this.jumlah,
    this.tanggalKadaluarsa,
    this.status,
    this.keterangan,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (jumlah != null) data['jumlah'] = jumlah;
    if (tanggalKadaluarsa != null) {
      data['tanggal_kadaluarsa'] = tanggalKadaluarsa!.toIso8601String().split('T')[0];
    }
    if (status != null) data['status'] = status;
    if (keterangan != null) data['keterangan'] = keterangan;
    
    return data;
  }
}

class KapasitasAreaResponse {
  final AreaGudang areaGudang;
  final double kapasitasTotal;
  final double volumeTerpakai;
  final double volumeTersisa;
  final double persentasePenggunaan;
  final int totalBarang;

  KapasitasAreaResponse({
    required this.areaGudang,
    required this.kapasitasTotal,
    required this.volumeTerpakai,
    required this.volumeTersisa,
    required this.persentasePenggunaan,
    required this.totalBarang,
  });

  factory KapasitasAreaResponse.fromJson(Map<String, dynamic> json) {
    return KapasitasAreaResponse(
      areaGudang: AreaGudang.fromJson(json['area_gudang']),
      kapasitasTotal: double.tryParse(json['kapasitas_total']?.toString() ?? '0') ?? 0.0,
      volumeTerpakai: double.tryParse(json['volume_terpakai']?.toString() ?? '0') ?? 0.0,
      volumeTersisa: double.tryParse(json['volume_tersisa']?.toString() ?? '0') ?? 0.0,
      persentasePenggunaan: double.tryParse(json['persentase_penggunaan']?.toString() ?? '0') ?? 0.0,
      totalBarang: json['total_barang'] ?? 0,
    );
  }
}