class WarehouseState {
  final int totalAreas;
  final int totalItems;
  final double totalCapacity;
  final double usedCapacity;
  final double capacityUtilization;
  final int availableAreas;
  final List<AreaSummary> areasSummary;
  final List<ItemSummary> itemsSummary;

  WarehouseState({
    required this.totalAreas,
    required this.totalItems,
    required this.totalCapacity,
    required this.usedCapacity,
    required this.capacityUtilization,
    required this.availableAreas,
    required this.areasSummary,
    required this.itemsSummary,
  });

  factory WarehouseState.fromJson(Map<String, dynamic> json) {
    // Handle both expected format and actual API format
    final areas = json['areas'] as List<dynamic>? ?? json['areas_summary'] as List<dynamic>? ?? [];
    final items = json['items'] as List<dynamic>? ?? json['items_summary'] as List<dynamic>? ?? [];
    
    return WarehouseState(
      totalAreas: json['total_areas'] ?? areas.length,
      totalItems: json['total_items'] ?? items.length,
      totalCapacity: _parseToDouble(json['total_capacity']),
      usedCapacity: _parseToDouble(json['used_capacity']),
      capacityUtilization: _parseToDouble(json['capacity_utilization']),
      availableAreas: json['available_areas'] ?? areas.length,
      areasSummary: areas
              .map((area) => AreaSummary.fromJson(area))
              .toList(),
      itemsSummary: items
              .map((item) => ItemSummary.fromJson(item))
              .toList(),
    );
  }

  static double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'total_areas': totalAreas,
      'total_items': totalItems,
      'total_capacity': totalCapacity,
      'used_capacity': usedCapacity,
      'capacity_utilization': capacityUtilization,
      'available_areas': availableAreas,
      'areas_summary': areasSummary.map((area) => area.toJson()).toList(),
      'items_summary': itemsSummary.map((item) => item.toJson()).toList(),
    };
  }
}

class AreaSummary {
  final int id;
  final String kodeArea;
  final String namaArea;
  final double koordinatX;
  final double koordinatY;
  final double panjang;
  final double lebar;
  final double tinggi;
  final double kapasitas;
  final double kapasitasTerpakai;

  AreaSummary({
    required this.id,
    required this.kodeArea,
    required this.namaArea,
    required this.koordinatX,
    required this.koordinatY,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.kapasitas,
    required this.kapasitasTerpakai,
  });

  factory AreaSummary.fromJson(Map<String, dynamic> json) {
    return AreaSummary(
      id: json['id'] ?? 0,
      kodeArea: json['kode_area'] ?? '',
      namaArea: json['nama_area'] ?? '',
      koordinatX: _parseToDouble(json['koordinat_x']),
      koordinatY: _parseToDouble(json['koordinat_y']),
      panjang: _parseToDouble(json['panjang']),
      lebar: _parseToDouble(json['lebar']),
      tinggi: _parseToDouble(json['tinggi']),
      kapasitas: _parseToDouble(json['kapasitas']),
      kapasitasTerpakai: _parseToDouble(json['kapasitas_terpakai']),
    );
  }

  static double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode_area': kodeArea,
      'nama_area': namaArea,
      'koordinat_x': koordinatX,
      'koordinat_y': koordinatY,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      'kapasitas': kapasitas,
      'kapasitas_terpakai': kapasitasTerpakai,
    };
  }

  double get utilisasiPersentase {
    if (kapasitas == 0) return 0;
    return (kapasitasTerpakai / kapasitas) * 100;
  }
}

class ItemSummary {
  final int id;
  final String kodeBarang;
  final String namaBarang;
  final String kategori;

  ItemSummary({
    required this.id,
    required this.kodeBarang,
    required this.namaBarang,
    required this.kategori,
  });

  factory ItemSummary.fromJson(Map<String, dynamic> json) {
    return ItemSummary(
      id: json['id'] ?? 0,
      kodeBarang: json['kode_barang'] ?? '',
      namaBarang: json['nama_barang'] ?? '',
      kategori: json['kategori'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'kategori': kategori,
    };
  }
}