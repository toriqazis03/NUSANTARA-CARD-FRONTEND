import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/kategori_barang_provider.dart';

class KategoriBarangFormScreen extends StatefulWidget {
  final String? kategoriBarangId;

  const KategoriBarangFormScreen({
    super.key,
    this.kategoriBarangId,
  });

  bool get isEdit => kategoriBarangId != null;

  @override
  State<KategoriBarangFormScreen> createState() => _KategoriBarangFormScreenState();
}

class _KategoriBarangFormScreenState extends State<KategoriBarangFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaKategoriController = TextEditingController();
  final _kodeKategoriController = TextEditingController();
  final _deskripsiController = TextEditingController();
  
  bool _aktif = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadKategoriBarangData();
      });
    }
  }

  void _loadKategoriBarangData() async {
    final provider = context.read<KategoriBarangProvider>();
    await provider.getKategoriBarangById(widget.kategoriBarangId!);
    
    if (provider.selectedKategoriBarang != null) {
      final kategoriBarang = provider.selectedKategoriBarang!;
      setState(() {
        _namaKategoriController.text = kategoriBarang.namaKategori;
        _kodeKategoriController.text = kategoriBarang.kodeKategori;
        _deskripsiController.text = kategoriBarang.deskripsi ?? '';
        _aktif = kategoriBarang.aktif;
      });
    }
  }

  @override
  void dispose() {
    _namaKategoriController.dispose();
    _kodeKategoriController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Kategori Barang' : 'Tambah Kategori Barang'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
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
      ),
      body: Consumer<KategoriBarangProvider>(
        builder: (context, provider, child) {
          if (widget.isEdit && provider.isLoading && provider.selectedKategoriBarang == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Form Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informasi Kategori',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Nama Kategori Field
                          TextFormField(
                            controller: _namaKategoriController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Kategori *',
                              hintText: 'Masukkan nama kategori',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.category),
                            ),
                            validator: (value) {
                              final request = CreateKategoriBarangRequest(
                                namaKategori: value ?? '',
                                kodeKategori: '',
                              );
                              return request.validateNamaKategori();
                            },
                            textCapitalization: TextCapitalization.words,
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Kode Kategori Field
                          TextFormField(
                            controller: _kodeKategoriController,
                            decoration: const InputDecoration(
                              labelText: 'Kode Kategori *',
                              hintText: 'Masukkan kode kategori (contoh: ELK)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.qr_code),
                            ),
                            validator: (value) {
                              final request = CreateKategoriBarangRequest(
                                namaKategori: '',
                                kodeKategori: value ?? '',
                              );
                              return request.validateKodeKategori();
                            },
                            textCapitalization: TextCapitalization.characters,
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Deskripsi Field
                          TextFormField(
                            controller: _deskripsiController,
                            decoration: const InputDecoration(
                              labelText: 'Deskripsi',
                              hintText: 'Masukkan deskripsi kategori (opsional)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.description),
                            ),
                            validator: (value) {
                              final request = CreateKategoriBarangRequest(
                                namaKategori: '',
                                kodeKategori: '',
                                deskripsi: value,
                              );
                              return request.validateDeskripsi();
                            },
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Status Aktif Switch
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.toggle_on, color: Colors.grey),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Status Aktif',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: _aktif,
                                  onChanged: (value) {
                                    setState(() {
                                      _aktif = value;
                                    });
                                  },
                                  activeColor: Colors.green,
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
                          onPressed: _isLoading ? null : () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(widget.isEdit ? 'Update' : 'Simpan'),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Help Text
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info, color: Colors.blue[600], size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Petunjuk Pengisian',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Nama kategori: Nama lengkap kategori (contoh: Elektronik)\n'
                          '• Kode kategori: Kode singkat untuk identifikasi (contoh: ELK)\n'
                          '• Kode hanya boleh berisi huruf, angka, tanda hubung (-) dan underscore (_)\n'
                          '• Deskripsi: Penjelasan detail tentang kategori (opsional)\n'
                          '• Status aktif: Kategori nonaktif tidak dapat digunakan untuk barang baru',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final provider = context.read<KategoriBarangProvider>();

    try {
      if (widget.isEdit) {
        // Update existing kategori barang
        final request = UpdateKategoriBarangRequest(
          namaKategori: _namaKategoriController.text.trim(),
          kodeKategori: _kodeKategoriController.text.trim().toUpperCase(),
          deskripsi: _deskripsiController.text.trim().isEmpty ? null : _deskripsiController.text.trim(),
          aktif: _aktif,
        );

        final result = await provider.updateKategoriBarang(widget.kategoriBarangId!, request);
        
        if (mounted) {
          if (result) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Kategori barang berhasil diupdate'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${provider.error ?? 'Unknown error'}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // Create new kategori barang
        final request = CreateKategoriBarangRequest(
          namaKategori: _namaKategoriController.text.trim(),
          kodeKategori: _kodeKategoriController.text.trim().toUpperCase(),
          deskripsi: _deskripsiController.text.trim().isEmpty ? null : _deskripsiController.text.trim(),
          aktif: _aktif,
        );

        final result = await provider.createKategoriBarang(request);
        
        if (mounted) {
          if (result) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Kategori barang berhasil dibuat'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${provider.error ?? 'Unknown error'}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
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