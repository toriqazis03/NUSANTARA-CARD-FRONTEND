import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/rekomendasi_penempatan.dart';
import '../../presentation/providers/rekomendasi_provider.dart';

class RekomendasiDetailScreen extends StatefulWidget {
  final String rekomendasiId;
  
  const RekomendasiDetailScreen({
    super.key,
    required this.rekomendasiId,
  });

  @override
  State<RekomendasiDetailScreen> createState() => _RekomendasiDetailScreenState();
}

class _RekomendasiDetailScreenState extends State<RekomendasiDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _catatanController = TextEditingController();
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<RekomendasiProvider>(context, listen: false);
      provider.loadRekomendasiById(int.parse(widget.rekomendasiId));
    });
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Rekomendasi'),
        backgroundColor: Colors.green[700],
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
      body: Consumer<RekomendasiProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[700]),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red[700]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.loadRekomendasiById(int.parse(widget.rekomendasiId));
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final rekomendasi = provider.selectedRekomendasi;
          if (rekomendasi == null) {
            return const Center(
              child: Text('Rekomendasi tidak ditemukan'),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadRekomendasiById(int.parse(widget.rekomendasiId)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(rekomendasi),
                  const SizedBox(height: 16),
                  _buildDetailCard(rekomendasi),
                  const SizedBox(height: 16),
                  _buildLocationCard(rekomendasi),
                  const SizedBox(height: 16),
                  _buildAlgorithmCard(rekomendasi),
                  const SizedBox(height: 16),
                  if (rekomendasi.status == 'menunggu')
                    _buildActionCard(rekomendasi, provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(RekomendasiPenempatan rekomendasi) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Umum',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                _buildStatusChip(rekomendasi.status),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'ID Rekomendasi',
                    '${rekomendasi.id}',
                    Icons.tag,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Log Optimasi',
                    '${rekomendasi.logOptimasiId}',
                    Icons.history,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Barang',
                    rekomendasi.barang?.namaBarang ?? 'ID: ${rekomendasi.barangId}',
                    Icons.inventory_2,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Area Tujuan',
                    rekomendasi.areaGudang?.namaArea ?? 'ID: ${rekomendasi.areaGudangRekomendasi}',
                    Icons.location_city,
                  ),
                ),
              ],
            ),
            if (rekomendasi.barang != null || rekomendasi.areaGudang != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (rekomendasi.barang != null)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Kode: ${rekomendasi.barang!.kodeBarang}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ),
                  if (rekomendasi.barang != null && rekomendasi.areaGudang != null)
                    const SizedBox(width: 8),
                  if (rekomendasi.areaGudang != null)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Kode: ${rekomendasi.areaGudang!.kodeArea}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            
            _buildPrioritasRow(rekomendasi),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(RekomendasiPenempatan rekomendasi) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: Colors.green[700]),
                const SizedBox(width: 8),
                const Text(
                  'Detail Rekomendasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alasan Rekomendasi:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rekomendasi.alasan,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            if (rekomendasi.confidenceScore != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.trending_up, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Confidence Score: ${(rekomendasi.confidenceScore! * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: rekomendasi.confidenceScore!,
                        backgroundColor: Colors.orange[100],
                        valueColor: AlwaysStoppedAnimation(Colors.orange[700]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(RekomendasiPenempatan rekomendasi) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.red[700]),
                const SizedBox(width: 8),
                const Text(
                  'Lokasi Penempatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (rekomendasi.koordinatXSpesifik != null && rekomendasi.koordinatYSpesifik != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.my_location, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        const Text(
                          'Koordinat Spesifik',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('X Coordinate'),
                            Text(
                              rekomendasi.koordinatXSpesifik!.toStringAsFixed(2),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Y Coordinate'),
                            Text(
                              rekomendasi.koordinatYSpesifik!.toStringAsFixed(2),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.location_off, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Koordinat spesifik tidak tersedia'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAlgorithmCard(RekomendasiPenempatan rekomendasi) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: Colors.purple[700]),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Algoritma',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.settings, color: Colors.purple[700]),
                  const SizedBox(width: 12),
                  Text(
                    rekomendasi.algoritma,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(RekomendasiPenempatan rekomendasi, RekomendasiProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  const Text(
                    'Aksi Rekomendasi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status Baru',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'disetujui', child: Text('Setujui')),
                  DropdownMenuItem(value: 'ditolak', child: Text('Tolak')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Pilih status';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                  hintText: 'Berikan catatan untuk keputusan ini...',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: provider.isUpdatingStatus ? null : _updateStatus,
                  icon: provider.isUpdatingStatus 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_selectedStatus == 'disetujui' ? Icons.check : Icons.close),
                  label: Text(provider.isUpdatingStatus 
                    ? 'Memproses...' 
                    : _selectedStatus == 'disetujui' 
                      ? 'Setujui Rekomendasi' 
                      : 'Tolak Rekomendasi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedStatus == 'disetujui' ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritasRow(RekomendasiPenempatan rekomendasi) {
    return Row(
      children: [
        Icon(Icons.priority_high, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          'Prioritas:',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(width: 8),
        _buildPrioritasChip(rekomendasi.prioritas),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    
    switch (status) {
      case 'menunggu':
        color = Colors.orange;
        label = 'Menunggu';
        break;
      case 'disetujui':
        color = Colors.green;
        label = 'Disetujui';
        break;
      case 'ditolak':
        color = Colors.red;
        label = 'Ditolak';
        break;
      case 'diimplementasi':
        color = Colors.blue;
        label = 'Implementasi';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    
    return Chip(
      label: Text(label),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color, fontSize: 12),
    );
  }

  Widget _buildPrioritasChip(String prioritas) {
    Color color;
    String label;
    
    switch (prioritas) {
      case 'tinggi':
        color = Colors.red;
        label = 'Tinggi';
        break;
      case 'sedang':
        color = Colors.orange;
        label = 'Sedang';
        break;
      case 'rendah':
        color = Colors.green;
        label = 'Rendah';
        break;
      default:
        color = Colors.grey;
        label = prioritas;
    }
    
    return Chip(
      label: Text(label),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color, fontSize: 10),
    );
  }

  Future<void> _updateStatus() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<RekomendasiProvider>(context, listen: false);
    
    final success = await provider.updateRekomendasiStatus(
      id: int.parse(widget.rekomendasiId),
      status: _selectedStatus!,
      catatan: _catatanController.text.isNotEmpty ? _catatanController.text : null,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status berhasil diubah menjadi ${_getStatusDisplayName(_selectedStatus!)}'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Refresh data
      provider.loadRekomendasiById(int.parse(widget.rekomendasiId));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: ${provider.errorMessage}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'disetujui':
        return 'Disetujui';
      case 'ditolak':
        return 'Ditolak';
      case 'diimplementasi':
        return 'Implementasi';
      default:
        return status;
    }
  }
}