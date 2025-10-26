import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/area_gudang_provider.dart';

class AreaGudangDetailScreen extends StatefulWidget {
  final String areaId;

  const AreaGudangDetailScreen({
    super.key,
    required this.areaId,
  });

  @override
  State<AreaGudangDetailScreen> createState() => _AreaGudangDetailScreenState();
}

class _AreaGudangDetailScreenState extends State<AreaGudangDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AreaGudangProvider>().getAreaGudangById(widget.areaId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Area Gudang'),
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
        actions: [
          Consumer<AreaGudangProvider>(
            builder: (context, provider, child) {
              final areaGudang = provider.selectedAreaGudang;
              if (areaGudang == null) return const SizedBox();
              
              return PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: const Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit Area'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(
                      children: [
                        Icon(areaGudang.tersedia ? Icons.toggle_off : Icons.toggle_on),
                        const SizedBox(width: 8),
                        Text(areaGudang.tersedia ? 'Nonaktifkan' : 'Aktifkan'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Hapus Area', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) => _handleMenuAction(value, areaGudang, provider),
              );
            },
          ),
        ],
      ),
      body: Consumer<AreaGudangProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.getAreaGudangById(widget.areaId),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final areaGudang = provider.selectedAreaGudang;
          if (areaGudang == null) {
            return const Center(
              child: Text('Area gudang tidak ditemukan'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(areaGudang),
                const SizedBox(height: 20),
                _buildInfoSection(areaGudang),
                const SizedBox(height: 20),
                _buildKapasitasSection(areaGudang),
                const SizedBox(height: 20),
                _buildKoordinatSection(areaGudang),
                const SizedBox(height: 20),
                _buildActionButtons(areaGudang, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderSection(AreaGudang areaGudang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        areaGudang.namaArea,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kode: ${areaGudang.kodeArea}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Gudang: ${areaGudang.namaGudang}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildJenisAreaChip(areaGudang.jenisArea),
                    const SizedBox(height: 8),
                    _buildStatusChip(areaGudang.tersedia),
                  ],
                ),
              ],
            ),
            if (areaGudang.deskripsi != null && areaGudang.deskripsi!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Deskripsi:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                areaGudang.deskripsi!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(AreaGudang areaGudang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Umum',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('ID Area', areaGudang.id),
            const Divider(),
            _buildInfoRow('Jenis Area', _getJenisAreaDisplay(areaGudang.jenisArea)),
            const Divider(),
            _buildInfoRow('Status', areaGudang.tersedia ? 'Tersedia' : 'Tidak Tersedia'),
            const Divider(),
            _buildInfoRow('Dibuat', _formatDateTime(areaGudang.createdAt)),
            const Divider(),
            _buildInfoRow('Terakhir Diupdate', _formatDateTime(areaGudang.updatedAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildKapasitasSection(AreaGudang areaGudang) {
    final persentase = areaGudang.persentaseKapasitas;
    final color = _getKapasitasColor(persentase);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kapasitas Area',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Progress Circle
            Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      Center(
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            value: persentase / 100,
                            strokeWidth: 8,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          '${persentase.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildKapasitasRow(
                        'Kapasitas Maksimal',
                        areaGudang.kapasitasMaksimal.toString(),
                        Icons.inventory,
                        Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      _buildKapasitasRow(
                        'Terpakai',
                        areaGudang.kapasitasTerpakai.toString(),
                        Icons.inventory_2,
                        color,
                      ),
                      const SizedBox(height: 8),
                      _buildKapasitasRow(
                        'Tersisa',
                        (areaGudang.kapasitasMaksimal - areaGudang.kapasitasTerpakai).toString(),
                        Icons.add_box,
                        Colors.green,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getKapasitasIcon(persentase),
                    color: color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    areaGudang.statusKapasitas,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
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

  Widget _buildKoordinatSection(AreaGudang areaGudang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lokasi Koordinat',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildKoordinatCard(
                    'Koordinat X',
                    areaGudang.koordinatX.toString(),
                    Icons.east,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildKoordinatCard(
                    'Koordinat Y',
                    areaGudang.koordinatY.toString(),
                    Icons.north,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Koordinat Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Posisi: (${areaGudang.koordinatX}, ${areaGudang.koordinatY})',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _showKoordinatOnMap(areaGudang),
                    icon: const Icon(Icons.map),
                    tooltip: 'Lihat di Map',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKoordinatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AreaGudang areaGudang, AreaGudangProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aksi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push('/area-gudang/edit/${areaGudang.id}');
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Area'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isToggling ? null : () {
                      provider.toggleStatusAreaGudang(areaGudang.id);
                    },
                    icon: Icon(areaGudang.tersedia ? Icons.toggle_off : Icons.toggle_on),
                    label: Text(areaGudang.tersedia ? 'Nonaktifkan' : 'Aktifkan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: areaGudang.tersedia ? Colors.orange : Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showDeleteDialog(areaGudang, provider),
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Area'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJenisAreaChip(String jenisArea) {
    Color color;
    IconData icon;
    
    switch (jenisArea.toLowerCase()) {
      case 'rak':
        color = Colors.blue;
        icon = Icons.shelves;
        break;
      case 'lantai':
        color = Colors.green;
        icon = Icons.layers;
        break;
      case 'khusus':
        color = Colors.orange;
        icon = Icons.star;
        break;
      default:
        color = Colors.grey;
        icon = Icons.category;
    }
    
    return Chip(
      label: Text(
        jenisArea.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      avatar: Icon(icon, size: 16, color: color),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
    );
  }

  Widget _buildStatusChip(bool tersedia) {
    return Chip(
      label: Text(
        tersedia ? 'TERSEDIA' : 'TIDAK TERSEDIA',
        style: TextStyle(
          color: tersedia ? Colors.green : Colors.red,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: (tersedia ? Colors.green : Colors.red).withOpacity(0.1),
      side: BorderSide(
        color: (tersedia ? Colors.green : Colors.red).withOpacity(0.3),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKapasitasRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getKapasitasColor(double persentase) {
    if (persentase >= 90) return Colors.red;
    if (persentase >= 70) return Colors.orange;
    if (persentase >= 30) return Colors.yellow[700]!;
    return Colors.green;
  }

  IconData _getKapasitasIcon(double persentase) {
    if (persentase >= 90) return Icons.warning;
    if (persentase >= 70) return Icons.info;
    return Icons.check_circle;
  }

  String _getJenisAreaDisplay(String jenisArea) {
    switch (jenisArea.toLowerCase()) {
      case 'rak':
        return 'Rak Penyimpanan';
      case 'lantai':
        return 'Area Lantai';
      case 'khusus':
        return 'Area Khusus';
      default:
        return jenisArea;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _handleMenuAction(String action, AreaGudang areaGudang, AreaGudangProvider provider) {
    switch (action) {
      case 'edit':
        context.push('/area-gudang/edit/${areaGudang.id}');
        break;
      case 'toggle':
        provider.toggleStatusAreaGudang(areaGudang.id);
        break;
      case 'delete':
        _showDeleteDialog(areaGudang, provider);
        break;
    }
  }

  void _showKoordinatOnMap(AreaGudang areaGudang) {
    // TODO: Implement map view untuk menampilkan koordinat
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lokasi Area'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Area: ${areaGudang.namaArea}'),
            Text('Koordinat: (${areaGudang.koordinatX}, ${areaGudang.koordinatY})'),
            const SizedBox(height: 16),
            const Text('Map integration akan ditambahkan di versi berikutnya.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(AreaGudang areaGudang, AreaGudangProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Yakin ingin menghapus area "${areaGudang.namaArea}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteAreaGudang(areaGudang.id);
              if (mounted) {
                if (success) {
                  context.pop(); // Kembali ke list
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Area gudang berhasil dihapus'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus area: ${provider.deleteError}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}