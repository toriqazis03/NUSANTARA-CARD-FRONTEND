import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/area_gudang_provider.dart';

class AreaGudangManagementScreen extends StatefulWidget {
  const AreaGudangManagementScreen({super.key});

  @override
  State<AreaGudangManagementScreen> createState() => _AreaGudangManagementScreenState();
}

class _AreaGudangManagementScreenState extends State<AreaGudangManagementScreen> {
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
    final areaGudangProvider = context.read<AreaGudangProvider>();
    
    areaGudangProvider.refreshData();
    
    // Try to load stats but don't block if endpoint doesn't exist
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        areaGudangProvider.getAreaGudangStats();
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      final provider = context.read<AreaGudangProvider>();
      if (provider.hasNextPage && !provider.isLoadingMore) {
        provider.loadNextPage();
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
        title: const Text('Manajemen Area Gudang'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AreaGudangProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: () => provider.refreshData(),
            child: Column(
              children: [
                // Search dan Filter Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari area gudang...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.clearSearch();
                                    provider.getAreaGudang(page: 1, isRefresh: true);
                                  },
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onChanged: (query) {
                          setState(() {});
                          provider.setSearchQuery(query);
                        },
                        onSubmitted: (query) {
                          provider.getAreaGudang(page: 1, isRefresh: true);
                        },
                      ),
                      const SizedBox(height: 12),
                      // Filter Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildGudangFilter(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildJenisAreaFilter(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTersediaFilter(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Action Buttons
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              provider.clearAllFiltersAndSearch();
                              _searchController.clear();
                              provider.getAreaGudang(page: 1, isRefresh: true);
                            },
                            icon: const Icon(Icons.clear),
                            label: const Text('Reset Filter'),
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
                
                // Area Gudang List
                Expanded(
                  child: _buildAreaGudangList(provider),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/area-gudang/create');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildGudangFilter() {
    return Consumer<AreaGudangProvider>(
      builder: (context, areaProvider, child) {
        return DropdownButtonFormField<String>(
          value: areaProvider.filterGudangId,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Gudang',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Semua', style: TextStyle(fontSize: 12))),
            // TODO: Load actual gudang data when GudangProvider is available
            DropdownMenuItem(value: '1', child: Text('Utama', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: '2', child: Text('Cabang', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            areaProvider.setFilterGudangId(value);
            areaProvider.getAreaGudang(page: 1, isRefresh: true);
          },
        );
      },
    );
  }

  Widget _buildJenisAreaFilter() {
    return Consumer<AreaGudangProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<String>(
          value: provider.filterJenisArea,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Jenis',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Semua', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'rak', child: Text('Rak', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'lantai', child: Text('Lantai', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'khusus', child: Text('Khusus', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            provider.setFilterJenisArea(value);
            provider.getAreaGudang(page: 1, isRefresh: true);
          },
        );
      },
    );
  }

  Widget _buildTersediaFilter() {
    return Consumer<AreaGudangProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<bool>(
          value: provider.filterTersedia,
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
            DropdownMenuItem(value: true, child: Text('Tersedia', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: false, child: Text('Tidak', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            provider.setFilterTersedia(value);
            provider.getAreaGudang(page: 1, isRefresh: true);
          },
        );
      },
    );
  }

  Widget _buildStatsSection(AreaGudangStatsResponse stats) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistik Area Gudang',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Area',
                  stats.totalArea.toString(),
                  Icons.dashboard,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatCard(
                  'Tersedia',
                  stats.totalAreaTersedia.toString(),
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatCard(
                  'Kapasitas',
                  '${stats.persentaseKapasitas.toStringAsFixed(1)}%',
                  Icons.storage,
                  _getKapasitasColor(stats.persentaseKapasitas),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 18,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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

  Color _getKapasitasColor(double persentase) {
    if (persentase >= 90) return Colors.red;
    if (persentase >= 70) return Colors.orange;
    if (persentase >= 30) return Colors.yellow[700]!;
    return Colors.green;
  }

  Widget _buildAreaGudangList(AreaGudangProvider provider) {
    if (provider.isLoading && provider.areaGudangList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.areaGudangList.isEmpty) {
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
              onPressed: () => provider.refreshData(),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.areaGudangList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Belum ada area gudang',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              'Tap tombol + untuk menambah area gudang baru',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: provider.areaGudangList.length + (provider.hasNextPage ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= provider.areaGudangList.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final areaGudang = provider.areaGudangList[index];
        return _buildAreaGudangCard(areaGudang, provider);
      },
    );
  }

  Widget _buildAreaGudangCard(AreaGudang areaGudang, AreaGudangProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          context.push('/area-gudang/detail/${areaGudang.id}');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kode: ${areaGudang.kodeArea}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Gudang: ${areaGudang.namaGudang}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                      const SizedBox(height: 4),
                      _buildStatusChip(areaGudang.tersedia),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Kapasitas Info
              Row(
                children: [
                  Expanded(
                    child: _buildKapasitasIndicator(areaGudang),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${areaGudang.kapasitasTerpakai}/${areaGudang.kapasitasMaksimal}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Koordinat Info
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Koordinat: (${areaGudang.koordinatX}, ${areaGudang.koordinatY})',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  // Quick Actions
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: provider.isToggling ? null : () {
                          provider.toggleStatusAreaGudang(areaGudang.id);
                        },
                        icon: Icon(
                          areaGudang.tersedia ? Icons.toggle_on : Icons.toggle_off,
                          color: areaGudang.tersedia ? Colors.green : Colors.grey,
                        ),
                        tooltip: 'Toggle Status',
                      ),
                      IconButton(
                        onPressed: () {
                          context.push('/area-gudang/edit/${areaGudang.id}');
                        },
                        icon: const Icon(Icons.edit),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        onPressed: () => _showDeleteConfirmDialog(areaGudang, provider),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Hapus',
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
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

  Widget _buildKapasitasIndicator(AreaGudang areaGudang) {
    final persentase = areaGudang.persentaseKapasitas / 100;
    final color = _getKapasitasColor(areaGudang.persentaseKapasitas);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kapasitas: ${areaGudang.persentaseKapasitas.toStringAsFixed(1)}%',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: persentase,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Urutkan Area Gudang'),
        content: Consumer<AreaGudangProvider>(
          builder: (context, provider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(
                  title: const Text('Nama Area'),
                  value: 'nama_area',
                  groupValue: provider.sortBy,
                  onChanged: (value) {
                    provider.setSorting(value!, provider.sortOrder);
                  },
                ),
                RadioListTile(
                  title: const Text('Kode Area'),
                  value: 'kode_area',
                  groupValue: provider.sortBy,
                  onChanged: (value) {
                    provider.setSorting(value!, provider.sortOrder);
                  },
                ),
                RadioListTile(
                  title: const Text('Jenis Area'),
                  value: 'jenis_area',
                  groupValue: provider.sortBy,
                  onChanged: (value) {
                    provider.setSorting(value!, provider.sortOrder);
                  },
                ),
                RadioListTile(
                  title: const Text('Kapasitas'),
                  value: 'kapasitas_maksimal',
                  groupValue: provider.sortBy,
                  onChanged: (value) {
                    provider.setSorting(value!, provider.sortOrder);
                  },
                ),
                const Divider(),
                RadioListTile(
                  title: const Text('Ascending (A-Z)'),
                  value: 'asc',
                  groupValue: provider.sortOrder,
                  onChanged: (value) {
                    provider.setSorting(provider.sortBy, value!);
                  },
                ),
                RadioListTile(
                  title: const Text('Descending (Z-A)'),
                  value: 'desc',
                  groupValue: provider.sortOrder,
                  onChanged: (value) {
                    provider.setSorting(provider.sortBy, value!);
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
              Navigator.pop(context);
              context.read<AreaGudangProvider>().getAreaGudang(page: 1, isRefresh: true);
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(AreaGudang areaGudang, AreaGudangProvider provider) {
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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success 
                        ? 'Area gudang berhasil dihapus'
                        : 'Gagal menghapus area gudang: ${provider.deleteError}',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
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