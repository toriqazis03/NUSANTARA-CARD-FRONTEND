import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/kategori_barang_provider.dart';

class KategoriBarangDetailScreen extends StatefulWidget {
  final String kategoriBarangId;

  const KategoriBarangDetailScreen({
    super.key,
    required this.kategoriBarangId,
  });

  @override
  State<KategoriBarangDetailScreen> createState() => _KategoriBarangDetailScreenState();
}

class _KategoriBarangDetailScreenState extends State<KategoriBarangDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KategoriBarangProvider>().getKategoriBarangById(widget.kategoriBarangId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kategori Barang'),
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
          Consumer<KategoriBarangProvider>(
            builder: (context, provider, child) {
              if (provider.selectedKategoriBarang != null) {
                return PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(value, provider.selectedKategoriBarang!),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(
                            provider.selectedKategoriBarang!.aktif ? Icons.toggle_off : Icons.toggle_on,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(provider.selectedKategoriBarang!.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<KategoriBarangProvider>(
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
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.getKategoriBarangById(widget.kategoriBarangId),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.selectedKategoriBarang == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Kategori barang tidak ditemukan',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return _buildDetailContent(provider.selectedKategoriBarang!);
        },
      ),
    );
  }

  Widget _buildDetailContent(KategoriBarang kategoriBarang) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: kategoriBarang.aktif ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.category,
                          size: 32,
                          color: kategoriBarang.aktif ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kategoriBarang.namaKategori,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kode: ${kategoriBarang.kodeKategori}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kategoriBarang.aktif ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          kategoriBarang.statusText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: kategoriBarang.aktif ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (kategoriBarang.deskripsi != null) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kategoriBarang.deskripsi!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Info Cards
          Row(
            children: [
              if (kategoriBarang.jumlahBarang != null) ...[
                Expanded(
                  child: _buildInfoCard(
                    'Total Barang',
                    kategoriBarang.jumlahBarang.toString(),
                    Icons.inventory_2,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: _buildInfoCard(
                  'Status',
                  kategoriBarang.statusText,
                  kategoriBarang.aktif ? Icons.check_circle : Icons.cancel,
                  kategoriBarang.aktif ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Detail Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Detail',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('ID', kategoriBarang.id.toString()),
                  _buildDetailRow('Nama Kategori', kategoriBarang.namaKategori),
                  _buildDetailRow('Kode Kategori', kategoriBarang.kodeKategori),
                  if (kategoriBarang.deskripsi != null)
                    _buildDetailRow('Deskripsi', kategoriBarang.deskripsi!),
                  _buildDetailRow('Status', kategoriBarang.statusText),
                  if (kategoriBarang.jumlahBarang != null)
                    _buildDetailRow('Jumlah Barang', '${kategoriBarang.jumlahBarang} items'),
                  _buildDetailRow('Dibuat', _formatDateTime(kategoriBarang.createdAt)),
                  _buildDetailRow('Diupdate', _formatDateTime(kategoriBarang.updatedAt)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push('/kategori-barang/${kategoriBarang.id}/edit');
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Kategori'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _toggleStatus(kategoriBarang),
                  icon: Icon(kategoriBarang.aktif ? Icons.toggle_off : Icons.toggle_on),
                  label: Text(kategoriBarang.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kategoriBarang.aktif ? Colors.orange : Colors.green,
                    side: BorderSide(
                      color: kategoriBarang.aktif ? Colors.orange : Colors.green,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Delete Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelete(kategoriBarang),
              icon: const Icon(Icons.delete),
              label: const Text('Hapus Kategori'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.all(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _handleMenuAction(String action, KategoriBarang kategoriBarang) {
    switch (action) {
      case 'edit':
        context.push('/kategori-barang/${kategoriBarang.id}/edit');
        break;
      case 'toggle':
        _toggleStatus(kategoriBarang);
        break;
      case 'delete':
        _confirmDelete(kategoriBarang);
        break;
    }
  }

  void _toggleStatus(KategoriBarang kategoriBarang) async {
    final provider = context.read<KategoriBarangProvider>();
    final success = await provider.toggleKategoriBarangStatus(kategoriBarang.id.toString());
    
    if (mounted) {
      if (success) {
        // Get the updated kategori barang from the provider
        final updatedKategoriBarang = provider.selectedKategoriBarang;
        if (updatedKategoriBarang != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Status kategori berhasil ${updatedKategoriBarang.aktif ? 'diaktifkan' : 'dinonaktifkan'}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${provider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmDelete(KategoriBarang kategoriBarang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus kategori "${kategoriBarang.namaKategori}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteKategoriBarang(kategoriBarang);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _deleteKategoriBarang(KategoriBarang kategoriBarang) async {
    final provider = context.read<KategoriBarangProvider>();
    final success = await provider.deleteKategoriBarang(kategoriBarang.id.toString());
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kategori berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop(); // Go back to list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${provider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}