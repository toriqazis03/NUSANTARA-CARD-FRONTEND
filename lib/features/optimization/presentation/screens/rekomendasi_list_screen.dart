import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/rekomendasi_penempatan.dart';
import '../../presentation/providers/rekomendasi_provider.dart';

class RekomendasiListScreen extends StatefulWidget {
  const RekomendasiListScreen({super.key});

  @override
  State<RekomendasiListScreen> createState() => _RekomendasiListScreenState();
}

class _RekomendasiListScreenState extends State<RekomendasiListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedStatus;
  String? _selectedPrioritas;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RekomendasiProvider>(context, listen: false).loadRekomendasi();
    });
    
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final provider = Provider.of<RekomendasiProvider>(context, listen: false);
      if (provider.hasNextPage && !provider.isLoadingMore) {
        provider.loadMoreRekomendasi();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Penempatan'),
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
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Consumer<RekomendasiProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              if (provider.errorMessage != null)
                _buildErrorCard(provider.errorMessage!, provider),
              
              _buildFilterSummary(provider),
              
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.refreshRekomendasi,
                  child: provider.isLoading && provider.rekomendasi.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : provider.rekomendasi.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('Tidak ada rekomendasi'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: provider.rekomendasi.length + (provider.hasNextPage ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= provider.rekomendasi.length) {
                              return provider.isLoadingMore
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : const SizedBox.shrink();
                            }
                            
                            final rekomendasi = provider.rekomendasi[index];
                            return _buildRekomendasiCard(rekomendasi, provider);
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorCard(String error, RekomendasiProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        color: Colors.red[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error,
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),
              IconButton(
                onPressed: provider.clearError,
                icon: Icon(Icons.close, color: Colors.red[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSummary(RekomendasiProvider provider) {
    final hasFilters = provider.statusFilter != null || provider.prioritasFilter != null;
    
    if (!hasFilters) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.filter_list, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (provider.statusFilter != null)
                      Chip(
                        label: Text('Status: ${_getStatusDisplayName(provider.statusFilter!)}'),
                        onDeleted: () {
                          provider.setStatusFilter(null);
                          provider.loadRekomendasi();
                        },
                      ),
                    if (provider.prioritasFilter != null)
                      Chip(
                        label: Text('Prioritas: ${_getPrioritasDisplayName(provider.prioritasFilter!)}'),
                        onDeleted: () {
                          provider.setPrioritasFilter(null);
                          provider.loadRekomendasi();
                        },
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  provider.clearFilters();
                  provider.loadRekomendasi();
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRekomendasiCard(RekomendasiPenempatan rekomendasi, RekomendasiProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          context.push('/optimization/recommendations/${rekomendasi.id}');
        },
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
                          rekomendasi.barang?.namaBarang ?? 'Barang ID: ${rekomendasi.barangId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (rekomendasi.barang != null) ...[
                          Text(
                            rekomendasi.barang!.kodeBarang,
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          rekomendasi.areaGudang?.namaArea ?? 'Area ID: ${rekomendasi.areaGudangRekomendasi}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        if (rekomendasi.areaGudang != null) ...[
                          Text(
                            rekomendasi.areaGudang!.kodeArea,
                            style: TextStyle(
                              color: Colors.green[700],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusChip(rekomendasi.status),
                      const SizedBox(height: 4),
                      _buildPrioritasChip(rekomendasi.prioritas),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (rekomendasi.koordinatXSpesifik != null && rekomendasi.koordinatYSpesifik != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Koordinat: (${rekomendasi.koordinatXSpesifik!.toStringAsFixed(2)}, ${rekomendasi.koordinatYSpesifik!.toStringAsFixed(2)})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 8),
              
              Text(
                rekomendasi.alasan,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  if (rekomendasi.confidenceScore != null) ...[
                    Icon(Icons.trending_up, size: 16, color: Colors.orange[700]),
                    const SizedBox(width: 4),
                    Text(
                      'Score: ${(rekomendasi.confidenceScore! * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Icon(Icons.settings, size: 16, color: Colors.purple[700]),
                  const SizedBox(width: 4),
                  Text(
                    rekomendasi.algoritma,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.purple[700],
                    ),
                  ),
                ],
              ),
              
              if (rekomendasi.status == 'menunggu') ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: provider.isUpdatingStatus ? null : () {
                          _updateStatus(rekomendasi.id, 'disetujui', provider);
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Setujui'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: provider.isUpdatingStatus ? null : () {
                          _updateStatus(rekomendasi.id, 'ditolak', provider);
                        },
                        icon: const Icon(Icons.close),
                        label: const Text('Tolak'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Rekomendasi'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Semua Status')),
                    DropdownMenuItem(value: 'menunggu', child: Text('Menunggu')),
                    DropdownMenuItem(value: 'disetujui', child: Text('Disetujui')),
                    DropdownMenuItem(value: 'ditolak', child: Text('Ditolak')),
                    DropdownMenuItem(value: 'diimplementasi', child: Text('Implementasi')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedPrioritas,
                  decoration: const InputDecoration(
                    labelText: 'Prioritas',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Semua Prioritas')),
                    DropdownMenuItem(value: 'tinggi', child: Text('Tinggi')),
                    DropdownMenuItem(value: 'sedang', child: Text('Sedang')),
                    DropdownMenuItem(value: 'rendah', child: Text('Rendah')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedPrioritas = value;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = Provider.of<RekomendasiProvider>(context, listen: false);
              provider.applyFilters(
                status: _selectedStatus,
                prioritas: _selectedPrioritas,
              );
              Navigator.pop(context);
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(int id, String status, RekomendasiProvider provider) async {
    final success = await provider.updateRekomendasiStatus(
      id: id,
      status: status,
      catatan: status == 'disetujui' ? 'Disetujui melalui aplikasi mobile' : 'Ditolak melalui aplikasi mobile',
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status berhasil diubah menjadi ${_getStatusDisplayName(status)}'),
          backgroundColor: Colors.green,
        ),
      );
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

  String _getPrioritasDisplayName(String prioritas) {
    switch (prioritas) {
      case 'tinggi':
        return 'Tinggi';
      case 'sedang':
        return 'Sedang';
      case 'rendah':
        return 'Rendah';
      default:
        return prioritas;
    }
  }
}