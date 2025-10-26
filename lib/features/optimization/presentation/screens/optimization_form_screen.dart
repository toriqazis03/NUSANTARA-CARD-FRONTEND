import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/services/gudang_barang_service.dart';
import '../providers/optimization_provider.dart';

class OptimizationFormScreen extends StatefulWidget {
  const OptimizationFormScreen({super.key});

  @override
  State<OptimizationFormScreen> createState() => _OptimizationFormScreenState();
}

class _OptimizationFormScreenState extends State<OptimizationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gudangBarangService = GudangBarangService();
  
  // Form data
  final _targetUtilisasiController = TextEditingController(text: '95');
  final _keteranganController = TextEditingController(text: 'Optimasi otomatis gudang');
  String _prioritasOptimasi = 'balanced';
  
  // Selection data
  List<Map<String, dynamic>> _gudangList = [];
  List<Map<String, dynamic>> _barangList = [];
  List<int> _selectedGudangIds = [];
  List<int> _selectedBarangIds = [];
  
  bool _isLoadingData = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _targetUtilisasiController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingData = true);
    
    try {
      final results = await Future.wait([
        _gudangBarangService.getGudangList(),
        _gudangBarangService.getBarangList(),
      ]);
      
      setState(() {
        _gudangList = results[0];
        _barangList = results[1];
        
        // Select all by default
        _selectedGudangIds = _gudangList.map<int>((g) => g['id'] as int).toList();
        _selectedBarangIds = _barangList.map<int>((b) => b['id'] as int).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoadingData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Optimasi Gudang'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoadingData
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.settings, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              const Text(
                                'Konfigurasi Optimasi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Pilih gudang dan barang yang akan dioptimasi menggunakan algoritma Simulated Annealing.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Gudang Selection
                  _buildGudangSelection(),
                  
                  const SizedBox(height: 16),
                  
                  // Barang Selection
                  _buildBarangSelection(),
                  
                  const SizedBox(height: 16),
                  
                  // Optimization Parameters
                  _buildOptimizationParameters(),
                  
                  const SizedBox(height: 24),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitOptimization,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Mulai Optimasi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildGudangSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warehouse, color: Colors.green[700]),
                const SizedBox(width: 8),
                const Text(
                  'Pilih Gudang',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedGudangIds.length == _gudangList.length) {
                        _selectedGudangIds.clear();
                      } else {
                        _selectedGudangIds = _gudangList.map<int>((g) => g['id'] as int).toList();
                      }
                    });
                  },
                  child: Text(_selectedGudangIds.length == _gudangList.length ? 'Batal Semua' : 'Pilih Semua'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            if (_gudangList.isEmpty)
              const Text('Tidak ada data gudang', style: TextStyle(color: Colors.grey))
            else
              ..._gudangList.map((gudang) {
                final isSelected = _selectedGudangIds.contains(gudang['id']);
                return CheckboxListTile(
                  title: Text(gudang['nama_gudang']),
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedGudangIds.add(gudang['id']);
                      } else {
                        _selectedGudangIds.remove(gudang['id']);
                      }
                    });
                  },
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildBarangSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory, color: Colors.orange[700]),
                const SizedBox(width: 8),
                const Text(
                  'Pilih Barang',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedBarangIds.length == _barangList.length) {
                        _selectedBarangIds.clear();
                      } else {
                        _selectedBarangIds = _barangList.map<int>((b) => b['id'] as int).toList();
                      }
                    });
                  },
                  child: Text(_selectedBarangIds.length == _barangList.length ? 'Batal Semua' : 'Pilih Semua'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            if (_barangList.isEmpty)
              const Text('Tidak ada data barang', style: TextStyle(color: Colors.grey))
            else
              Container(
                height: 200,
                child: ListView.builder(
                  itemCount: _barangList.length,
                  itemBuilder: (context, index) {
                    final barang = _barangList[index];
                    final isSelected = _selectedBarangIds.contains(barang['id']);
                    return CheckboxListTile(
                      title: Text(barang['nama_barang']),
                      subtitle: Text('Kode: ${barang['kode_barang']}'),
                      value: isSelected,
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selectedBarangIds.add(barang['id']);
                          } else {
                            _selectedBarangIds.remove(barang['id']);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptimizationParameters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: Colors.purple[700]),
                const SizedBox(width: 8),
                const Text(
                  'Parameter Optimasi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Prioritas Optimasi
            DropdownButtonFormField<String>(
              value: _prioritasOptimasi,
              decoration: const InputDecoration(
                labelText: 'Prioritas Optimasi',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'space_utilization', child: Text('Maksimalkan Ruang')),
                DropdownMenuItem(value: 'accessibility', child: Text('Kemudahan Akses')),
                DropdownMenuItem(value: 'balanced', child: Text('Seimbang')),
              ],
              onChanged: (value) {
                setState(() {
                  _prioritasOptimasi = value!;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Target Utilisasi
            TextFormField(
              controller: _targetUtilisasiController,
              decoration: const InputDecoration(
                labelText: 'Target Utilisasi (%)',
                border: OutlineInputBorder(),
                hintText: '50-100',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Target utilisasi tidak boleh kosong';
                }
                final val = double.tryParse(value);
                if (val == null || val < 50 || val > 100) {
                  return 'Target utilisasi harus antara 50-100%';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Keterangan
            TextFormField(
              controller: _keteranganController,
              decoration: const InputDecoration(
                labelText: 'Keterangan (Opsional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitOptimization() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedGudangIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu gudang'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (_selectedBarangIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu barang'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<OptimizationProvider>(context, listen: false);
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(
              child: Text('Menjalankan optimasi...\nIni mungkin memerlukan beberapa menit.'),
            ),
          ],
        ),
      ),
    );
    
    final success = await provider.runOptimization(
      gudangIds: _selectedGudangIds,
      barangIds: _selectedBarangIds,
      prioritasOptimasi: _prioritasOptimasi,
      targetUtilisasi: double.parse(_targetUtilisasiController.text),
      keterangan: _keteranganController.text.isNotEmpty ? _keteranganController.text : null,
    );

    if (!mounted) return;
    
    Navigator.of(context).pop(); // Close loading dialog

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Optimasi berhasil diselesaikan!'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Navigate to result or back to dashboard
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menjalankan optimasi: ${provider.errorMessage}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}