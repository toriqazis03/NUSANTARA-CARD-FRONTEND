import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../kategori_barang/providers/kategori_barang_provider.dart';
import '../models/models.dart';
import '../providers/barang_provider.dart';

class BarangManagementScreen extends StatefulWidget {
  const BarangManagementScreen({super.key});

  @override
  State<BarangManagementScreen> createState() => _BarangManagementScreenState();
}

class _BarangManagementScreenState extends State<BarangManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Delay loading to avoid setState during build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialData() async {
    if (!mounted || _isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    final barangProvider = context.read<BarangProvider>();
    final kategoriProvider = context.read<KategoriBarangProvider>();
    
    try {
      // Load kategori and barang concurrently for better performance
      await Future.wait([
        kategoriProvider.getActiveKategoriBarang(),
        barangProvider.refreshData(),
      ]);
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _refreshData() async {
    if (!mounted || _isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    final provider = context.read<BarangProvider>();
    
    try {
      await provider.getBarang(page: 1, isRefresh: true);
    } catch (e) {
      debugPrint('Error refreshing data: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      final provider = context.read<BarangProvider>();
      if (provider.hasNextPage && !provider.isLoadingMore) {
        provider.loadMoreBarang();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barang'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              // Jika tidak bisa pop, navigasi ke home
              context.go('/home');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.go('/barang/scan'),
            tooltip: 'Scan QR',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/barang/create'),
            tooltip: 'Tambah Barang',
          ),
        ],
      ),
      body: Consumer<BarangProvider>(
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
                        hintText: 'Cari nama atau kode barang...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  Future.microtask(() {
                                    provider.setSearchQuery('');
                                    _refreshData();
                                  });
                                },
                              )
                            : null,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (value) {
                        Future.microtask(() {
                          provider.setSearchQuery(value);
                          _refreshData();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Filter Row 1: Kategori dan Status
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildKategoriFilter(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: _buildAktifFilter(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Filter Row 2: Prioritas dan Mudah Pecah + Clear
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildPrioritasFilter(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: _buildMudahPecahFilter(),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 1,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _searchController.clear();
                              Future.microtask(() {
                                provider.clearFilters();
                                _refreshData();
                              });
                            },
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Clear'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                          '${provider.totalItems} barang',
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
              
              // Barang List
              Expanded(
                child: _buildBarangList(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKategoriFilter() {
    return Consumer2<BarangProvider, KategoriBarangProvider>(
      builder: (context, barangProvider, kategoriProvider, child) {
        return DropdownButtonFormField<int>(
          value: barangProvider.filterKategoriBarangIdInt,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Kategori',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Semua Kategori', style: TextStyle(fontSize: 12)),
            ),
            ...kategoriProvider.activeKategoriBarangList.map((kategori) =>
              DropdownMenuItem(
                value: kategori.id,
                child: Text(kategori.namaKategori, style: const TextStyle(fontSize: 12)),
              ),
            ),
          ],
          onChanged: (value) {
            Future.microtask(() {
              barangProvider.setFilterKategoriBarangId(value);
              if (mounted) {
                _refreshData();
              }
            });
          },
        );
      },
    );
  }

  Widget _buildAktifFilter() {
    return Consumer<BarangProvider>(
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
            Future.microtask(() {
              provider.setFilterAktif(value);
              if (mounted) {
                _refreshData();
              }
            });
          },
        );
      },
    );
  }

  Widget _buildPrioritasFilter() {
    return Consumer<BarangProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<String>(
          value: provider.filterPrioritas,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Prioritas',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Semua Prioritas', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'rendah', child: Text('Rendah', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'sedang', child: Text('Sedang', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'tinggi', child: Text('Tinggi', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            Future.microtask(() {
              provider.setFilterPrioritas(value);
              if (mounted) {
                _refreshData();
              }
            });
          },
        );
      },
    );
  }

  Widget _buildMudahPecahFilter() {
    return Consumer<BarangProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<bool>(
          value: provider.filterMudahPecah,
          isExpanded: true,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: const InputDecoration(
            labelText: 'Fragile',
            labelStyle: TextStyle(fontSize: 11),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Semua', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: true, child: Text('Ya', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: false, child: Text('Tidak', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (value) {
            Future.microtask(() {
              provider.setFilterMudahPecah(value);
              if (mounted) {
                _refreshData();
              }
            });
          },
        );
      },
    );
  }

  Widget _buildStatsSection(BarangStatsResponse stats) {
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
                  stats.totalBarang.toString(),
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Aktif',
                  stats.barangAktif.toString(),
                  Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Nonaktif',
                  stats.barangNonaktif.toString(),
                  Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCompactStatCard(
                  'Fragile',
                  stats.barangMudahPecah.toString(),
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

  Widget _buildBarangList(BarangProvider provider) {
    if (provider.isLoading && provider.barangList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.barangList.isEmpty) {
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
              'Terjadi kesalahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Future.microtask(() => provider.refreshData());
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.barangList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada barang',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambah barang baru untuk memulai',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.go('/barang/create'),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Barang'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<BarangProvider>().refreshData();
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: provider.barangList.length + (provider.isLoadingMore ? 1 : 0) + (provider.barangList.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Loading indicator at the end when loading more
          if (index == provider.barangList.length && provider.isLoadingMore) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          // Pagination info at the very end
          if (index == provider.barangList.length) {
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
                    if (!provider.hasNextPage && provider.barangList.isNotEmpty)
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

          final barang = provider.barangList[index];
          return _buildBarangCard(barang);
        },
      ),
    );
  }

  Widget _buildBarangCard(Barang barang) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: barang.aktif ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Center(
                child: Icon(
                  Icons.inventory_2,
                  color: barang.aktif ? Colors.green : Colors.red,
                ),
              ),
              if (barang.mudahPecah)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
        title: Text(
          barang.namaBarang,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kode: ${barang.kodeBarang}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            if (barang.namaKategori != null) ...[
              const SizedBox(height: 2),
              Text(
                'Kategori: ${barang.namaKategori}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                _buildPriorityChip(barang.prioritas),
                const SizedBox(width: 8),
                if (barang.mudahPecah)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Fragile',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              barang.statusText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: barang.aktif ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${barang.volume.toStringAsFixed(1)} cm³',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () => context.go('/barang/${barang.id}'),
      ),
    );
  }

  Widget _buildPriorityChip(String prioritas) {
    Color color;
    switch (prioritas.toLowerCase()) {
      case 'tinggi':
        color = Colors.red;
        break;
      case 'sedang':
        color = Colors.orange;
        break;
      case 'rendah':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        prioritas.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Urutkan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Nama Barang'),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  context.read<BarangProvider>().setSorting('nama_barang', 'asc');
                  _refreshData();
                });
              },
            ),
            ListTile(
              title: const Text('Kode Barang'),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  context.read<BarangProvider>().setSorting('kode_barang', 'asc');
                  _refreshData();
                });
              },
            ),
            ListTile(
              title: const Text('Tanggal Dibuat'),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  context.read<BarangProvider>().setSorting('created_at', 'desc');
                  _refreshData();
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}