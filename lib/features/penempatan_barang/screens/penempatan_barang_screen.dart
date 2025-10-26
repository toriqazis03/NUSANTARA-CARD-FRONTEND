import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/penempatan_barang_models.dart';
import '../providers/penempatan_barang_provider.dart';
import 'create_penempatan_barang_screen.dart';
import 'penempatan_barang_detail_screen.dart';

class PenempatanBarangScreen extends StatefulWidget {
  const PenempatanBarangScreen({super.key});

  @override
  State<PenempatanBarangScreen> createState() => _PenempatanBarangScreenState();
}

class _PenempatanBarangScreenState extends State<PenempatanBarangScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    context.read<PenempatanBarangProvider>().getPenempatanBarang(refresh: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      context.read<PenempatanBarangProvider>().loadNextPage();
    }
  }

  void _onSearch(String query) {
    context.read<PenempatanBarangProvider>().setSearchQuery(query.isNotEmpty ? query : null);
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => FilterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Penempatan Barang'),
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
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreatePenempatanBarangScreen(),
                ),
              ).then((_) => _loadData());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan kode/nama barang...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearch,
            ),
          ),

          // Filters Info
          Consumer<PenempatanBarangProvider>(
            builder: (context, provider, child) {
              final hasFilters = provider.selectedGudangId != null ||
                  provider.selectedAreaGudangId != null ||
                  provider.selectedStatus != null ||
                  provider.searchQuery != null;

              if (!hasFilters) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.filter_list, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Filter aktif: ${_getActiveFiltersText(provider)}',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        provider.clearFilters();
                        _searchController.clear();
                      },
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 8),

          // Content
          Expanded(
            child: Consumer<PenempatanBarangProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.penempatanList.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null && provider.penempatanList.isEmpty) {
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
                          onPressed: _loadData,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.penempatanList.isEmpty) {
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
                          'Tidak ada penempatan barang',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada data penempatan barang',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreatePenempatanBarangScreen(),
                              ),
                            ).then((_) => _loadData());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Penempatan'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _loadData(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.penempatanList.length + 
                        (provider.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= provider.penempatanList.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final penempatan = provider.penempatanList[index];
                      return PenempatanBarangCard(
                        penempatan: penempatan,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PenempatanBarangDetailScreen(
                                penempatanId: penempatan.id,
                              ),
                            ),
                          ).then((_) => _loadData());
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getActiveFiltersText(PenempatanBarangProvider provider) {
    final filters = <String>[];
    
    if (provider.selectedStatus != null) {
      filters.add('Status');
    }
    if (provider.selectedGudangId != null) {
      filters.add('Gudang');
    }
    if (provider.selectedAreaGudangId != null) {
      filters.add('Area');
    }
    if (provider.searchQuery != null) {
      filters.add('Pencarian');
    }
    
    return filters.join(', ');
  }
}

class PenempatanBarangCard extends StatelessWidget {
  final PenempatanBarang penempatan;
  final VoidCallback onTap;

  const PenempatanBarangCard({
    super.key,
    required this.penempatan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          penempatan.barang?.namaBarang ?? 'Nama Barang Tidak Tersedia',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kode: ${penempatan.barang?.kodeBarang ?? '-'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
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

              const SizedBox(height: 12),

              // Location info
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.blue[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${penempatan.areaGudang?.namaArea ?? 'Area Tidak Diketahui'} - ${penempatan.gudang?.namaGudang ?? 'Gudang Tidak Diketahui'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Quantity and volume
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.inventory, size: 16, color: Colors.green[600]),
                        const SizedBox(width: 4),
                        Text(
                          'Jumlah: ${penempatan.jumlah}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.straighten, size: 16, color: Colors.orange[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Volume: ${penempatan.totalVolume.toStringAsFixed(2)} m³',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Dates
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          'Ditempatkan: ${penempatan.formattedTanggalPenempatan}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Expiry date if exists
              if (penempatan.tanggalKadaluarsa != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: penempatan.isKadaluarsa ? Colors.red[600] : Colors.amber[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Kadaluarsa: ${penempatan.formattedTanggalKadaluarsa}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: penempatan.isKadaluarsa ? Colors.red[600] : null,
                        fontWeight: penempatan.isKadaluarsa ? FontWeight.bold : null,
                      ),
                    ),
                    if (penempatan.hariTersisa != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(${penempatan.hariTersisa! > 0 ? '${penempatan.hariTersisa} hari lagi' : 'Sudah kadaluarsa'})',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: penempatan.hariTersisa! <= 0 
                              ? Colors.red[600]
                              : penempatan.hariTersisa! <= 7 
                                  ? Colors.amber[600]
                                  : Colors.grey[600],
                          fontWeight: penempatan.hariTersisa! <= 7 ? FontWeight.bold : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ],

              // Notes if exists
              if (penempatan.keterangan != null && penempatan.keterangan!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.note, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          penempatan.keterangan!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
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
}

class FilterDialog extends StatefulWidget {
  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  String? selectedStatus;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PenempatanBarangProvider>();
    selectedStatus = provider.selectedStatus;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Penempatan Barang'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedStatus,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Pilih status',
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Semua Status')),
              DropdownMenuItem(value: 'ditempatkan', child: Text('Ditempatkan')),
              DropdownMenuItem(value: 'direservasi', child: Text('Direservasi')),
              DropdownMenuItem(value: 'diambil', child: Text('Diambil')),
            ],
            onChanged: (value) {
              setState(() {
                selectedStatus = value;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            context.read<PenempatanBarangProvider>().setStatusFilter(selectedStatus);
            Navigator.pop(context);
          },
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}