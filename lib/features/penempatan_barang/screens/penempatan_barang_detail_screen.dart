import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/penempatan_barang_provider.dart';

class PenempatanBarangDetailScreen extends StatefulWidget {
  final int penempatanId;

  const PenempatanBarangDetailScreen({
    super.key,
    required this.penempatanId,
  });

  @override
  State<PenempatanBarangDetailScreen> createState() => _PenempatanBarangDetailScreenState();
}

class _PenempatanBarangDetailScreenState extends State<PenempatanBarangDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PenempatanBarangProvider>().getPenempatanBarangById(widget.penempatanId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Penempatan Barang'),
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
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Navigate to edit screen
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteConfirmation(),
          ),
        ],
      ),
      body: Consumer<PenempatanBarangProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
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
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.getPenempatanBarangById(widget.penempatanId);
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final penempatan = provider.selectedPenempatan;
          if (penempatan == null) {
            return const Center(
              child: Text('Data penempatan barang tidak ditemukan'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Basic Info Card
                Card(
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
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Informasi Barang',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(penempatan.status),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                penempatan.statusText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow('Nama Barang', penempatan.barang?.namaBarang ?? '-'),
                        _buildInfoRow('Kode Barang', penempatan.barang?.kodeBarang ?? '-'),
                        _buildInfoRow('Jumlah', '${penempatan.jumlah}'),
                        _buildInfoRow('Total Volume', '${penempatan.totalVolume.toStringAsFixed(2)} m³'),
                        if (penempatan.barang != null) ...[
                          _buildInfoRow('Dimensi', penempatan.barang!.dimensi),
                          _buildInfoRow('Prioritas', penempatan.barang!.prioritasText),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Location Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.green[600],
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Lokasi Penempatan',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow('Gudang', penempatan.gudang?.namaGudang ?? '-'),
                        _buildInfoRow('Area Gudang', penempatan.areaGudang?.namaArea ?? '-'),
                        _buildInfoRow('Kode Area', penempatan.areaGudang?.kodeArea ?? '-'),
                        if (penempatan.areaGudang != null) ...[
                          _buildInfoRow('Koordinat', 'X: ${penempatan.areaGudang!.koordinatX}, Y: ${penempatan.areaGudang!.koordinatY}'),
                          _buildInfoRow('Jenis Area', penempatan.areaGudang!.jenisArea),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Date Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: Colors.orange[600],
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Informasi Tanggal',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow('Tanggal Penempatan', penempatan.formattedTanggalPenempatan),
                        if (penempatan.tanggalKadaluarsa != null) ...[
                          _buildInfoRow('Tanggal Kadaluarsa', penempatan.formattedTanggalKadaluarsa!),
                          if (penempatan.hariTersisa != null) ...[
                            _buildInfoRow(
                              'Hari Tersisa',
                              penempatan.hariTersisa! > 0 
                                  ? '${penempatan.hariTersisa} hari'
                                  : 'Sudah kadaluarsa',
                              valueColor: penempatan.hariTersisa! <= 0 
                                  ? Colors.red
                                  : penempatan.hariTersisa! <= 7 
                                      ? Colors.orange
                                      : null,
                            ),
                          ],
                        ],
                        _buildInfoRow('Dibuat Pada', penempatan.createdAt.toString().substring(0, 19)),
                        _buildInfoRow('Diperbarui Pada', penempatan.updatedAt.toString().substring(0, 19)),
                      ],
                    ),
                  ),
                ),

                // Notes Card
                if (penempatan.keterangan != null && penempatan.keterangan!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.note,
                                color: Colors.purple[600],
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Keterangan',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Text(
                            penempatan.keterangan!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Area Capacity Card
                if (penempatan.areaGudang != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.analytics,
                                color: Colors.teal[600],
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Kapasitas Area',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  provider.getAreaCapacity(penempatan.areaGudangId);
                                },
                                child: const Text('Refresh'),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Consumer<PenempatanBarangProvider>(
                            builder: (context, provider, child) {
                              if (provider.isLoadingCapacity) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              final capacity = provider.areaCapacity;
                              if (capacity == null) {
                                return Column(
                                  children: [
                                    Text(
                                      'Belum ada data kapasitas',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: () {
                                        provider.getAreaCapacity(penempatan.areaGudangId);
                                      },
                                      child: const Text('Muat Data'),
                                    ),
                                  ],
                                );
                              }

                              return Column(
                                children: [
                                  _buildInfoRow('Kapasitas Total', '${capacity.kapasitasTotal.toStringAsFixed(2)} m³'),
                                  _buildInfoRow('Volume Terpakai', '${capacity.volumeTerpakai.toStringAsFixed(2)} m³'),
                                  _buildInfoRow('Volume Tersisa', '${capacity.volumeTersisa.toStringAsFixed(2)} m³'),
                                  _buildInfoRow('Persentase Penggunaan', '${capacity.persentasePenggunaan.toStringAsFixed(1)}%'),
                                  _buildInfoRow('Total Barang', '${capacity.totalBarang}'),
                                  const SizedBox(height: 16),
                                  LinearProgressIndicator(
                                    value: capacity.persentasePenggunaan / 100,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      capacity.persentasePenggunaan > 80
                                          ? Colors.red
                                          : capacity.persentasePenggunaan > 60
                                              ? Colors.orange
                                              : Colors.green,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ditempatkan':
        return Colors.green;
      case 'direservasi':
        return Colors.orange;
      case 'diambil':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Penempatan'),
        content: const Text('Apakah Anda yakin ingin menghapus penempatan barang ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              final success = await context
                  .read<PenempatanBarangProvider>()
                  .deletePenempatanBarang(widget.penempatanId);
              
              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Penempatan barang berhasil dihapus'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (mounted) {
                final error = context.read<PenempatanBarangProvider>().error;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(error ?? 'Gagal menghapus penempatan barang'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}