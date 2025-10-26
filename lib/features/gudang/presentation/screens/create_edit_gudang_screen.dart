import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_router.dart';
import '../../data/gudang_model.dart';
import '../../data/gudang_request.dart';
import '../providers/gudang_provider.dart';

class CreateEditGudangScreen extends StatefulWidget {
  final String? gudangId; // null for create, id for edit
  
  const CreateEditGudangScreen({
    super.key,
    this.gudangId,
  });

  @override
  State<CreateEditGudangScreen> createState() => _CreateEditGudangScreenState();
}

class _CreateEditGudangScreenState extends State<CreateEditGudangScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaGudangController = TextEditingController();
  final _alamatController = TextEditingController();
  final _totalKapasitasController = TextEditingController();
  final _panjangController = TextEditingController();
  final _lebarController = TextEditingController();
  final _tinggiController = TextEditingController();
  
  bool _isAktif = true;
  bool _isLoading = false;

  bool get isEditing => widget.gudangId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadExistingGudang();
    }
  }

  Future<void> _loadExistingGudang() async {
    setState(() => _isLoading = true);
    
    final provider = context.read<GudangProvider>();
    final gudang = provider.getGudangById(int.parse(widget.gudangId!));
    
    if (gudang != null) {
      _populateFields(gudang);
    } else {
      // Load from API
      final fetchedGudang = await provider.getGudangDetail(int.parse(widget.gudangId!));
      if (fetchedGudang != null) {
        _populateFields(fetchedGudang);
      }
    }
    
    setState(() => _isLoading = false);
  }

  void _populateFields(Gudang gudang) {
    _namaGudangController.text = gudang.namaGudang;
    _alamatController.text = gudang.alamat;
    _totalKapasitasController.text = gudang.totalKapasitas.toString();
    _panjangController.text = gudang.panjang.toString();
    _lebarController.text = gudang.lebar.toString();
    _tinggiController.text = gudang.tinggi.toString();
    _isAktif = gudang.aktif;
  }

  @override
  void dispose() {
    _namaGudangController.dispose();
    _alamatController.dispose();
    _totalKapasitasController.dispose();
    _panjangController.dispose();
    _lebarController.dispose();
    _tinggiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (isEditing) {
              context.go('${AppRouter.gudangManagement}/detail/${widget.gudangId}');
            } else {
              context.go(AppRouter.gudangManagement);
            }
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          isEditing ? 'Edit Gudang' : 'Tambah Gudang',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info,
                                  color: Colors.blue[600],
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Informasi Dasar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _namaGudangController,
                              decoration: const InputDecoration(
                                labelText: 'Nama Gudang *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.warehouse),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Nama gudang harus diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _alamatController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Alamat *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.location_on),
                                alignLabelWithHint: true,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Alamat harus diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Text(
                                  'Status: ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Switch(
                                  value: _isAktif,
                                  onChanged: (value) {
                                    setState(() {
                                      _isAktif = value;
                                    });
                                  },
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isAktif ? 'Aktif' : 'Tidak Aktif',
                                  style: TextStyle(
                                    color: _isAktif ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Capacity Information Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.inventory,
                                  color: Colors.orange[600],
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Kapasitas',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _totalKapasitasController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Total Kapasitas (m³) *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.storage),
                                suffixText: 'm³',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Total kapasitas harus diisi';
                                }
                                final number = double.tryParse(value);
                                if (number == null || number <= 0) {
                                  return 'Total kapasitas harus berupa angka positif';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Dimensions Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.straighten,
                                  color: Colors.purple[600],
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Dimensi Gudang',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _panjangController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Panjang (m) *',
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.height),
                                      suffixText: 'm',
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Panjang harus diisi';
                                      }
                                      final number = double.tryParse(value);
                                      if (number == null || number <= 0) {
                                        return 'Panjang harus berupa angka positif';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _lebarController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Lebar (m) *',
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.width_normal),
                                      suffixText: 'm',
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Lebar harus diisi';
                                      }
                                      final number = double.tryParse(value);
                                      if (number == null || number <= 0) {
                                        return 'Lebar harus berupa angka positif';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _tinggiController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Tinggi (m) *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.vertical_align_top),
                                suffixText: 'm',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Tinggi harus diisi';
                                }
                                final number = double.tryParse(value);
                                if (number == null || number <= 0) {
                                  return 'Tinggi harus berupa angka positif';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            // Volume preview
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.purple[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.purple[200]!),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.crop_3_2,
                                        color: Colors.purple[600],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Volume yang Dihitung',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.purple[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ValueListenableBuilder(
                                    valueListenable: _panjangController,
                                    builder: (context, value1, child) {
                                      return ValueListenableBuilder(
                                        valueListenable: _lebarController,
                                        builder: (context, value2, child) {
                                          return ValueListenableBuilder(
                                            valueListenable: _tinggiController,
                                            builder: (context, value3, child) {
                                              final panjang = double.tryParse(_panjangController.text) ?? 0;
                                              final lebar = double.tryParse(_lebarController.text) ?? 0;
                                              final tinggi = double.tryParse(_tinggiController.text) ?? 0;
                                              final volume = panjang * lebar * tinggi;
                                              
                                              return Text(
                                                '${volume.toStringAsFixed(1)} m³',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.purple[800],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              if (isEditing) {
                                context.go('${AppRouter.gudangManagement}/detail/${widget.gudangId}');
                              } else {
                                context.go(AppRouter.gudangManagement);
                              }
                            },
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Consumer<GudangProvider>(
                            builder: (context, provider, child) {
                              return ElevatedButton(
                                onPressed: provider.isCreatingGudang || provider.isUpdatingGudang
                                    ? null
                                    : _submitForm,
                                child: provider.isCreatingGudang || provider.isUpdatingGudang
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Text(isEditing ? 'Update Gudang' : 'Tambah Gudang'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<GudangProvider>();
    bool success = false;

    try {
      if (isEditing) {
        // Update existing gudang
        final updateRequest = UpdateGudangRequest(
          namaGudang: _namaGudangController.text.trim(),
          alamat: _alamatController.text.trim(),
          totalKapasitas: double.parse(_totalKapasitasController.text),
          panjang: double.parse(_panjangController.text),
          lebar: double.parse(_lebarController.text),
          tinggi: double.parse(_tinggiController.text),
          aktif: _isAktif,
        );

        success = await provider.updateGudang(
          int.parse(widget.gudangId!),
          updateRequest,
        );
      } else {
        // Create new gudang
        final createRequest = CreateGudangRequest(
          namaGudang: _namaGudangController.text.trim(),
          alamat: _alamatController.text.trim(),
          totalKapasitas: double.parse(_totalKapasitasController.text),
          panjang: double.parse(_panjangController.text),
          lebar: double.parse(_lebarController.text),
          tinggi: double.parse(_tinggiController.text),
          aktif: _isAktif,
        );

        success = await provider.createGudang(createRequest);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEditing
                    ? 'Gudang berhasil diperbarui'
                    : 'Gudang berhasil ditambahkan',
              ),
              backgroundColor: Colors.green,
            ),
          );

          if (isEditing) {
            context.go('${AppRouter.gudangManagement}/detail/${widget.gudangId}');
          } else {
            context.go(AppRouter.gudangManagement);
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                provider.errorMessage ??
                    (isEditing
                        ? 'Gagal memperbarui gudang'
                        : 'Gagal menambahkan gudang'),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}