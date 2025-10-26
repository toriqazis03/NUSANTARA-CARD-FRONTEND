import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/kategori_barang_provider.dart';

class KategoriBarangManagementScreen extends StatefulWidget {
  const KategoriBarangManagementScreen({super.key});

  @override
  State<KategoriBarangManagementScreen> createState() => _KategoriBarangManagementScreenState();
}

class _KategoriBarangManagementScreenState extends State<KategoriBarangManagementScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final kategoriBarangProvider = context.read<KategoriBarangProvider>();
    
    kategoriBarangProvider.refresh();
    
    // Try to load stats but don't block if endpoint doesn't exist
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        kategoriBarangProvider.getKategoriBarangStats();
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      final provider = context.read<KategoriBarangProvider>();
      if (provider.hasNextPage && !provider.isLoadingMore) {
        provider.loadMore();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori Barang'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<KategoriBarangProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Search and Filter Section
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau kode kategori...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.setSearchQuery(null);
                                  provider.getKategoriBarang(page: 1, isRefresh: true);
                                },
                              )
                            : null,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (value) {
                        provider.setSearchQuery(value);
                        provider.getKategoriBarang(page: 1, isRefresh: true);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Filter Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildAktifFilter(),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 1,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              provider.setSearchQuery(null);
                              provider.setFilterAktif(null);
                              _searchController.clear();
                              provider.getKategoriBarang(page: 1, isRefresh: true);
                            },
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Clear'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Action Buttons
                    Row(
                      children: [
                        Text(
                          '${provider.totalItems} kategori',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _showSortDialog(),
                          icon: const Icon(Icons.sort),
                          label: Text('Sort: ${provider.sortBy}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Stats Section
              if (provider.stats != null) _buildStatsSection(provider.stats!),
              
              // Kategori Barang List
              Expanded(
                child: _buildKategoriBarangList(provider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/kategori-barang/create');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAktifFilter() {
    return Consumer<KategoriBarangProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<bool>(
          value: provider.filterAktif,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Status',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Semua', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: true, child: Text('Aktif', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: false, child: Text('Nonaktif', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            provider.setFilterAktif(value);
            provider.getKategoriBarang(page: 1, isRefresh: true);
          },
        );
      },
    );
  }

  Widget _buildStatsSection(KategoriBarangStatsResponse stats) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                'Statistik',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildCompactStatCard(
                  'Total',
                  stats.totalKategori.toString(),
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Aktif',
                  stats.kategoriAktif.toString(),
                  Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Nonaktif',
                  stats.kategoriNonaktif.toString(),
                  Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Barang',
                  stats.totalBarangPerKategori.toString(),
                  Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriBarangList(KategoriBarangProvider provider) {
    if (provider.isLoading && provider.kategoriBarangList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.kategoriBarangList.isEmpty) {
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
              onPressed: () => provider.refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.kategoriBarangList.isEmpty) {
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
              'Belum ada kategori barang',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan kategori barang pertama Anda',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: provider.kategoriBarangList.length + (provider.isLoadingMore ? 1 : 0) + (provider.kategoriBarangList.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Loading indicator at the end when loading more
          if (index == provider.kategoriBarangList.length && provider.isLoadingMore) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          // Pagination info at the very end
          if (index == provider.kategoriBarangList.length) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Halaman ${provider.currentPage} dari ${provider.totalPages}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (!provider.hasNextPage && provider.kategoriBarangList.isNotEmpty)
                      Text(
                        'Semua data telah dimuat',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          final kategoriBarang = provider.kategoriBarangList[index];
          return _buildKategoriBarangCard(kategoriBarang);
        },
      ),
    );
  }

  Widget _buildKategoriBarangCard(KategoriBarang kategoriBarang) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: kategoriBarang.aktif ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.category,
            color: kategoriBarang.aktif ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          kategoriBarang.namaKategori,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kode: ${kategoriBarang.kodeKategori}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            if (kategoriBarang.deskripsi != null) ...[
              const SizedBox(height: 2),
              Text(
                kategoriBarang.deskripsi!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (kategoriBarang.jumlahBarang != null) ...[
              const SizedBox(height: 2),
              Text(
                '${kategoriBarang.jumlahBarang} barang',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: kategoriBarang.aktif ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                kategoriBarang.statusText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: kategoriBarang.aktif ? Colors.green : Colors.red,
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(value, kategoriBarang),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility, size: 16),
                      SizedBox(width: 8),
                      Text('Lihat Detail'),
                    ],
                  ),
                ),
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
                        kategoriBarang.aktif ? Icons.toggle_off : Icons.toggle_on,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(kategoriBarang.aktif ? 'Nonaktifkan' : 'Aktifkan'),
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
            ),
          ],
        ),
        onTap: () {
          context.push('/kategori-barang/${kategoriBarang.id}');
        },
      ),
    );
  }

  void _handleMenuAction(String action, KategoriBarang kategoriBarang) {
    switch (action) {
      case 'view':
        context.push('/kategori-barang/${kategoriBarang.id}');
        break;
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
        final updatedKategoriBarang = provider.kategoriBarangList
            .firstWhere((item) => item.id == kategoriBarang.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status kategori berhasil ${updatedKategoriBarang.aktif ? 'diaktifkan' : 'dinonaktifkan'}'),
            backgroundColor: Colors.green,
          ),
        );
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

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final provider = context.read<KategoriBarangProvider>();
        String selectedSortBy = provider.sortBy;
        String selectedSortOrder = provider.sortOrder;
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Urutkan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Urutkan berdasarkan:'),
                  RadioListTile<String>(
                    title: const Text('Nama Kategori'),
                    value: 'nama_kategori',
                    groupValue: selectedSortBy,
                    onChanged: (value) => setState(() => selectedSortBy = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Kode Kategori'),
                    value: 'kode_kategori',
                    groupValue: selectedSortBy,
                    onChanged: (value) => setState(() => selectedSortBy = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Status'),
                    value: 'aktif',
                    groupValue: selectedSortBy,
                    onChanged: (value) => setState(() => selectedSortBy = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Tanggal Dibuat'),
                    value: 'created_at',
                    groupValue: selectedSortBy,
                    onChanged: (value) => setState(() => selectedSortBy = value!),
                  ),
                  const SizedBox(height: 16),
                  const Text('Urutan:'),
                  RadioListTile<String>(
                    title: const Text('A-Z / Terbaru'),
                    value: 'asc',
                    groupValue: selectedSortOrder,
                    onChanged: (value) => setState(() => selectedSortOrder = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Z-A / Terlama'),
                    value: 'desc',
                    groupValue: selectedSortOrder,
                    onChanged: (value) => setState(() => selectedSortOrder = value!),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () {
                    provider.setSortParameters(selectedSortBy, selectedSortOrder);
                    provider.getKategoriBarang(page: 1, isRefresh: true);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Terapkan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}