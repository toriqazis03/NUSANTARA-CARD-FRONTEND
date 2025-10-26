import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../area_gudang/providers/area_gudang_provider.dart';
import '../../barang/providers/barang_provider.dart';
import '../../gudang/presentation/providers/gudang_provider.dart';
import '../models/penempatan_barang_models.dart';
import '../providers/penempatan_barang_provider.dart';

class CreatePenempatanBarangScreen extends StatefulWidget {
  const CreatePenempatanBarangScreen({super.key});

  @override
  State<CreatePenempatanBarangScreen> createState() => _CreatePenempatanBarangScreenState();
}

class _CreatePenempatanBarangScreenState extends State<CreatePenempatanBarangScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();
  
  // Selected values from dropdowns
  int? _selectedBarangId;
  int? _selectedGudangId;
  String? _selectedAreaGudangId; // Changed to String to match AreaGudang model
  
  DateTime? _tanggalKadaluarsa;
  String _status = 'ditempatkan';

  @override
  void initState() {
    super.initState();
    // Load data for dropdowns
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BarangProvider>().getBarang();
      context.read<GudangProvider>().loadGudang();
      context.read<AreaGudangProvider>().getAreaGudang();
    });
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Penempatan Barang'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: _savePenempatan,
            child: const Text(
              'SIMPAN',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue[600],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Isi formulir berikut untuk menambahkan penempatan barang baru',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Barang Info Section
              Text(
                'Informasi Barang',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Barang Dropdown
              Consumer<BarangProvider>(
                builder: (context, barangProvider, child) {
                  if (barangProvider.isLoading) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return DropdownButtonFormField<int>(
                    value: _selectedBarangId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Barang',
                      hintText: 'Pilih barang yang akan ditempatkan',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.inventory),
                    ),
                    items: barangProvider.barangList.map((barang) {
                      return DropdownMenuItem<int>(
                        value: barang.id,
                        child: Text(
                          '${barang.namaBarang} (${barang.kodeBarang})',
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    validator: (value) {
                      if (value == null) {
                        return 'Barang wajib dipilih';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _selectedBarangId = value;
                      });
                    },
                    isExpanded: true,
                  );
                },
              ),

              const SizedBox(height: 16),

              // Jumlah
              TextFormField(
                controller: _jumlahController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  hintText: 'Masukkan jumlah barang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah wajib diisi';
                  }
                  final jumlah = int.tryParse(value);
                  if (jumlah == null || jumlah <= 0) {
                    return 'Jumlah harus berupa angka positif';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Lokasi Section
              Text(
                'Informasi Lokasi',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Gudang Dropdown
              Consumer<GudangProvider>(
                builder: (context, gudangProvider, child) {
                  if (gudangProvider.state == GudangManagementState.loading) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return DropdownButtonFormField<int>(
                    value: _selectedGudangId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Gudang',
                      hintText: 'Pilih gudang tujuan',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.warehouse),
                    ),
                    items: gudangProvider.gudangList.map((gudang) {
                      return DropdownMenuItem<int>(
                        value: gudang.id,
                        child: Text(
                          '${gudang.namaGudang} (${gudang.totalKapasitas.toStringAsFixed(0)} m³)',
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    validator: (value) {
                      if (value == null) {
                        return 'Gudang wajib dipilih';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _selectedGudangId = value;
                        _selectedAreaGudangId = null; // Reset area when gudang changes
                      });
                      // Load area gudang for selected gudang
                      if (value != null) {
                        context.read<AreaGudangProvider>().getAreaGudang();
                      }
                    },
                    isExpanded: true,
                  );
                },
              ),

              const SizedBox(height: 16),

              // Area Gudang Dropdown
              Consumer<AreaGudangProvider>(
                builder: (context, areaProvider, child) {
                  // Show all areas if no gudang selected, or filter by gudang
                  final filteredAreas = _selectedGudangId != null
                      ? areaProvider.areaGudangList
                          .where((area) => area.gudangId == _selectedGudangId.toString())
                          .toList()
                      : areaProvider.areaGudangList;

                  if (areaProvider.isLoading) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return DropdownButtonFormField<String>(
                    value: _selectedAreaGudangId,
                    decoration: InputDecoration(
                      labelText: 'Pilih Area Gudang',
                      hintText: _selectedGudangId != null 
                          ? 'Pilih area dalam gudang'
                          : 'Pilih gudang terlebih dahulu',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.location_on),
                    ),
                    items: filteredAreas.map((area) {
                      return DropdownMenuItem<String>(
                        value: area.id,
                        child: Text(
                          '${area.namaArea} (${area.kodeArea})',
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    validator: (value) {
                      if (value == null) {
                        return 'Area Gudang wajib dipilih';
                      }
                      return null;
                    },
                    onChanged: _selectedGudangId != null 
                        ? (value) {
                            setState(() {
                              _selectedAreaGudangId = value;
                            });
                          }
                        : null,
                    isExpanded: true,
                  );
                },
              ),

              const SizedBox(height: 24),

              // Status Section
              Text(
                'Status & Keterangan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'ditempatkan',
                    child: Text('Ditempatkan'),
                  ),
                  DropdownMenuItem(
                    value: 'direservasi',
                    child: Text('Direservasi'),
                  ),
                  DropdownMenuItem(
                    value: 'diambil',
                    child: Text('Diambil'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _status = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Tanggal Kadaluarsa
              InkWell(
                onTap: _selectTanggalKadaluarsa,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanggal Kadaluarsa',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _tanggalKadaluarsa?.toString().substring(0, 10) ?? 'Pilih tanggal kadaluarsa (opsional)',
                              style: TextStyle(
                                fontSize: 16,
                                color: _tanggalKadaluarsa != null ? Colors.black : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_tanggalKadaluarsa != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              _tanggalKadaluarsa = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Keterangan
              TextFormField(
                controller: _keteranganController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (Opsional)',
                  hintText: 'Masukkan keterangan tambahan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: Consumer<PenempatanBarangProvider>(
                  builder: (context, provider, child) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: provider.isLoading ? null : _savePenempatan,
                      child: provider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'SIMPAN PENEMPATAN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Helper Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Colors.amber[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pastikan semua data sudah benar sebelum menyimpan. Data yang sudah disimpan dapat diubah melalui menu edit.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectTanggalKadaluarsa() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _tanggalKadaluarsa ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      helpText: 'Pilih Tanggal Kadaluarsa',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (date != null) {
      setState(() {
        _tanggalKadaluarsa = date;
      });
    }
  }

  Future<void> _savePenempatan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Additional validation
    if (_selectedBarangId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedGudangId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gudang wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedAreaGudangId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Area Gudang wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final request = CreatePenempatanBarangRequest(
      barangId: _selectedBarangId!,
      gudangId: _selectedGudangId!,
      areaGudangId: int.parse(_selectedAreaGudangId!),
      jumlah: int.parse(_jumlahController.text),
      status: _status,
      tanggalPenempatan: DateTime.now(),
      tanggalKadaluarsa: _tanggalKadaluarsa,
      keterangan: _keteranganController.text.isEmpty ? null : _keteranganController.text,
    );

    final success = await context
        .read<PenempatanBarangProvider>()
        .createPenempatanBarang(request);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penempatan barang berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      final error = context.read<PenempatanBarangProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Gagal menyimpan penempatan barang'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}