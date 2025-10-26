import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../kategori_barang/providers/kategori_barang_provider.dart';
import '../models/models.dart';
import '../providers/barang_provider.dart';

class BarangFormScreen extends StatefulWidget {
  final String? barangId; // null for create, non-null for edit

  const BarangFormScreen({
    super.key,
    this.barangId,
  });

  @override
  State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _kodeBarangController = TextEditingController();
  final _namaBarangController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _panjangController = TextEditingController();
  final _lebarController = TextEditingController();
  final _tinggiController = TextEditingController();
  final _beratController = TextEditingController();

  // Form values
  int? _selectedKategoriId;
  String _selectedPrioritas = 'sedang';
  bool _mudahPecah = false;
  bool _aktif = true;

  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.barangId != null;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _kodeBarangController.dispose();
    _namaBarangController.dispose();
    _deskripsiController.dispose();
    _panjangController.dispose();
    _lebarController.dispose();
    _tinggiController.dispose();
    _beratController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final kategoriProvider = context.read<KategoriBarangProvider>();
    kategoriProvider.getActiveKategoriBarang();

    if (_isEditing) {
      final provider = context.read<BarangProvider>();
      provider.getBarangById(widget.barangId!);
      
      // Listen for barang data and populate form
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _populateFormIfNeeded();
      });
    }
  }

  void _populateFormIfNeeded() {
    final provider = context.read<BarangProvider>();
    final barang = provider.selectedBarang;
    
    if (barang != null && _kodeBarangController.text.isEmpty) {
      _kodeBarangController.text = barang.kodeBarang;
      _namaBarangController.text = barang.namaBarang;
      _deskripsiController.text = barang.deskripsi ?? '';
      _panjangController.text = barang.panjang.toString();
      _lebarController.text = barang.lebar.toString();
      _tinggiController.text = barang.tinggi.toString();
      _beratController.text = barang.berat.toString();
      
      setState(() {
        _selectedKategoriId = barang.kategoriBarangId;
        _selectedPrioritas = barang.prioritas;
        _mudahPecah = barang.mudahPecah;
        _aktif = barang.aktif;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Barang' : 'Tambah Barang'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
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
            onPressed: _isLoading ? null : _saveBarang,
            child: Text(
              'SIMPAN',
              style: TextStyle(
                color: _isLoading ? Colors.grey : Colors.blue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Consumer2<BarangProvider, KategoriBarangProvider>(
        builder: (context, barangProvider, kategoriProvider, child) {
          // Populate form when barang data is loaded
          if (_isEditing && barangProvider.selectedBarang != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _populateFormIfNeeded();
            });
          }

          if (barangProvider.isLoading && _isEditing && barangProvider.selectedBarang == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic Information Section
                  _buildSectionCard(
                    'Informasi Dasar',
                    Icons.info_outline,
                    [
                      _buildTextField(
                        controller: _kodeBarangController,
                        label: 'Kode Barang',
                        hint: 'Masukkan kode barang',
                        enabled: !_isEditing, // Disable for editing
                        validator: (value) {
                          if (!_isEditing && (value == null || value.trim().isEmpty)) {
                            return 'Kode barang wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _namaBarangController,
                        label: 'Nama Barang',
                        hint: 'Masukkan nama barang',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama barang wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildKategoriDropdown(kategoriProvider),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _deskripsiController,
                        label: 'Deskripsi',
                        hint: 'Masukkan deskripsi barang (opsional)',
                        maxLines: 3,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Specifications Section
                  _buildSectionCard(
                    'Spesifikasi',
                    Icons.straighten,
                    [
                      Row(
                        children: [
                          Expanded(
                            child: _buildNumberField(
                              controller: _panjangController,
                              label: 'Panjang (cm)',
                              hint: '0.0',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildNumberField(
                              controller: _lebarController,
                              label: 'Lebar (cm)',
                              hint: '0.0',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildNumberField(
                              controller: _tinggiController,
                              label: 'Tinggi (cm)',
                              hint: '0.0',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildNumberField(
                              controller: _beratController,
                              label: 'Berat (kg)',
                              hint: '0.0',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Volume calculation display
                      _buildVolumeDisplay(),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Properties Section
                  _buildSectionCard(
                    'Properti',
                    Icons.flag_outlined,
                    [
                      _buildPrioritasDropdown(),
                      const SizedBox(height: 16),
                      _buildSwitchRow(
                        'Mudah Pecah',
                        'Tandai jika barang ini mudah pecah',
                        _mudahPecah,
                        (value) => setState(() => _mudahPecah = value),
                        Icons.warning,
                      ),
                      const SizedBox(height: 16),
                      _buildSwitchRow(
                        'Aktif',
                        'Status aktif/nonaktif barang',
                        _aktif,
                        (value) => setState(() => _aktif = value),
                        Icons.power_settings_new,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  _buildActionButtons(barangProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Wajib diisi';
        }
        final number = double.tryParse(value);
        if (number == null || number < 0) {
          return 'Masukkan angka valid';
        }
        return null;
      },
    );
  }

  Widget _buildKategoriDropdown(KategoriBarangProvider provider) {
    return DropdownButtonFormField<int>(
      value: _selectedKategoriId,
      decoration: const InputDecoration(
        labelText: 'Kategori Barang',
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: provider.activeKategoriBarangList.map((kategori) =>
        DropdownMenuItem(
          value: kategori.id,
          child: Text(kategori.namaKategori),
        ),
      ).toList(),
      validator: (value) {
        if (value == null) {
          return 'Kategori barang wajib dipilih';
        }
        return null;
      },
      onChanged: (value) {
        setState(() {
          _selectedKategoriId = value;
        });
      },
    );
  }

  Widget _buildPrioritasDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedPrioritas,
      decoration: const InputDecoration(
        labelText: 'Prioritas',
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: const [
        DropdownMenuItem(value: 'rendah', child: Text('Rendah')),
        DropdownMenuItem(value: 'sedang', child: Text('Sedang')),
        DropdownMenuItem(value: 'tinggi', child: Text('Tinggi')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedPrioritas = value;
          });
        }
      },
    );
  }

  Widget _buildSwitchRow(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildVolumeDisplay() {
    final panjang = double.tryParse(_panjangController.text) ?? 0.0;
    final lebar = double.tryParse(_lebarController.text) ?? 0.0;
    final tinggi = double.tryParse(_tinggiController.text) ?? 0.0;
    final volume = panjang * lebar * tinggi;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.view_in_ar, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Volume (otomatis)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${volume.toStringAsFixed(2)} cm³',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BarangProvider provider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveBarang,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    _isEditing ? 'PERBARUI BARANG' : 'SIMPAN BARANG',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => context.pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'BATAL',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _saveBarang() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedKategoriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori barang wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<BarangProvider>();
      bool success = false;

      if (_isEditing) {
        final request = UpdateBarangRequest(
          namaBarang: _namaBarangController.text.trim(),
          kategoriBarangId: _selectedKategoriId!,
          panjang: double.parse(_panjangController.text),
          lebar: double.parse(_lebarController.text),
          tinggi: double.parse(_tinggiController.text),
          berat: double.parse(_beratController.text),
          mudahPecah: _mudahPecah,
          prioritas: _selectedPrioritas,
          deskripsi: _deskripsiController.text.trim().isNotEmpty 
              ? _deskripsiController.text.trim() 
              : null,
          aktif: _aktif,
        );
        success = await provider.updateBarang(widget.barangId!, request);
      } else {
        final request = CreateBarangRequest(
          kodeBarang: _kodeBarangController.text.trim(),
          namaBarang: _namaBarangController.text.trim(),
          kategoriBarangId: _selectedKategoriId!,
          panjang: double.parse(_panjangController.text),
          lebar: double.parse(_lebarController.text),
          tinggi: double.parse(_tinggiController.text),
          berat: double.parse(_beratController.text),
          mudahPecah: _mudahPecah,
          prioritas: _selectedPrioritas,
          deskripsi: _deskripsiController.text.trim().isNotEmpty 
              ? _deskripsiController.text.trim() 
              : null,
          aktif: _aktif,
        );
        success = await provider.createBarang(request);
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing 
                  ? 'Barang berhasil diperbarui' 
                  : 'Barang berhasil ditambahkan',
            ),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.error ?? 'Terjadi kesalahan'
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}