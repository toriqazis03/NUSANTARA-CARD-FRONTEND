import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_router.dart';
import '../../data/gudang_model.dart';
import '../providers/gudang_provider.dart';

class GudangDetailScreen extends StatefulWidget {
  final String gudangId;
  
  const GudangDetailScreen({
    super.key,
    required this.gudangId,
  });

  @override
  State<GudangDetailScreen> createState() => _GudangDetailScreenState();
}

class _GudangDetailScreenState extends State<GudangDetailScreen> {
  Gudang? _gudang;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGudangDetail();
  }

  Future<void> _loadGudangDetail() async {
    setState(() => _isLoading = true);
    
    final provider = context.read<GudangProvider>();
    
    // Try to get from local list first
    final gudang = provider.getGudangById(int.parse(widget.gudangId));
    
    if (gudang != null) {
      setState(() {
        _gudang = gudang;
        _isLoading = false;
      });
    } else {
      // Load from API
      final fetchedGudang = await provider.getGudangDetail(int.parse(widget.gudangId));
      setState(() {
        _gudang = fetchedGudang;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.go(AppRouter.gudangManagement);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Detail Gudang',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_gudang != null)
            IconButton(
              onPressed: () {
                context.go('${AppRouter.gudangManagement}/edit/${_gudang!.id}');
              },
              icon: const Icon(Icons.edit, color: Colors.white),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _gudang == null
              ? _buildErrorState()
              : _buildDetailContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          const Text(
            'Gudang tidak ditemukan',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.go(AppRouter.gudangManagement);
            },
            child: const Text('Kembali ke Daftar Gudang'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _gudang!.namaGudang,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _gudang!.alamat,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _gudang!.aktif ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _gudang!.statusText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Capacity Information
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
                        color: Colors.blue[600],
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Informasi Kapasitas',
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
                        child: _buildInfoCard(
                          'Total Kapasitas',
                          '${_gudang!.totalKapasitas.toStringAsFixed(0)} m³',
                          Icons.storage,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_gudang!.kapasitasTerpakai != null)
                        Expanded(
                          child: _buildInfoCard(
                            'Terpakai',
                            '${_gudang!.kapasitasTerpakai!.toStringAsFixed(0)} m³',
                            Icons.analytics,
                            Colors.orange,
                          ),
                        ),
                    ],
                  ),
                  if (_gudang!.kapasitasTerpakai != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            'Tersisa',
                            '${_gudang!.kapasitasTersisa.toStringAsFixed(0)} m³',
                            Icons.inventory_2,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (_gudang!.persentasePenggunaan != null)
                          Expanded(
                            child: _buildInfoCard(
                              'Penggunaan',
                              '${_gudang!.persentasePenggunaan!.toStringAsFixed(1)}%',
                              Icons.pie_chart,
                              Colors.purple,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Dimensions Information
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
                        color: Colors.indigo[600],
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
                        child: _buildDimensionCard(
                          'Panjang',
                          '${_gudang!.panjang.toStringAsFixed(1)} m',
                          Icons.height,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDimensionCard(
                          'Lebar',
                          '${_gudang!.lebar.toStringAsFixed(1)} m',
                          Icons.width_normal,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDimensionCard(
                          'Tinggi',
                          '${_gudang!.tinggi.toStringAsFixed(1)} m',
                          Icons.vertical_align_top,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.indigo[200]!),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.crop_3_2,
                              color: Colors.indigo[600],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Volume Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_gudang!.volume.toStringAsFixed(1)} m³',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Actions Section
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.go('${AppRouter.gudangManagement}/edit/${_gudang!.id}');
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Gudang'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Consumer<GudangProvider>(
                          builder: (context, provider, child) {
                            return ElevatedButton.icon(
                              onPressed: provider.isGudangLoading(_gudang!.id)
                                  ? null
                                  : () => _toggleStatus(provider),
                              icon: provider.isGudangLoading(_gudang!.id)
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Icon(_gudang!.aktif ? Icons.visibility_off : Icons.visibility),
                              label: Text(_gudang!.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _gudang!.aktif ? Colors.orange : Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Consumer<GudangProvider>(
                      builder: (context, provider, child) {
                        return ElevatedButton.icon(
                          onPressed: provider.isGudangLoading(_gudang!.id)
                              ? null
                              : () => _showDeleteDialog(provider),
                          icon: provider.isGudangLoading(_gudang!.id)
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.delete),
                          label: const Text('Hapus Gudang'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _toggleStatus(GudangProvider provider) async {
    final success = await provider.toggleGudangStatus(_gudang!.id);
    
    if (mounted) {
      if (success) {
        // Update local state
        final updatedGudang = provider.getGudangById(_gudang!.id);
        if (updatedGudang != null) {
          setState(() {
            _gudang = updatedGudang;
          });
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status gudang berhasil diubah'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Gagal mengubah status gudang',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showDeleteDialog(GudangProvider provider) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Gudang'),
        content: Text(
          'Apakah Anda yakin ingin menghapus gudang "${_gudang!.namaGudang}"?\n\nTindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final success = await provider.deleteGudang(_gudang!.id);
      
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gudang berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          context.go(AppRouter.gudangManagement);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                provider.errorMessage ?? 'Gagal menghapus gudang',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}