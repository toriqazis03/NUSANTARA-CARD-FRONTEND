import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../data/log_aktivitas_model.dart';
import '../presentation/log_aktivitas_provider.dart';

class LogAktivitasScreen extends StatefulWidget {
  const LogAktivitasScreen({super.key});

  @override
  State<LogAktivitasScreen> createState() => _LogAktivitasScreenState();
}

class _LogAktivitasScreenState extends State<LogAktivitasScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String? _selectedAksi;
  String? _selectedModelType;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LogAktivitasProvider>();
      provider.loadLogAktivitas();
      provider.loadAksiTypes();
      provider.loadModelTypes();
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      context.read<LogAktivitasProvider>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Aktivitas'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        automaticallyImplyLeading: true,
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
        ],
      ),
      body: Consumer<LogAktivitasProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              _buildSearchBar(provider),
              _buildFilterChips(provider),
              Expanded(
                child: _buildContent(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(LogAktivitasProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: CustomTextField(
        controller: _searchController,
        label: 'Cari log aktivitas...',
        hint: 'Masukkan kata kunci pencarian',
        prefixIcon: Icons.search,
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  provider.search('');
                },
              )
            : null,
        onChanged: (value) {
          if (value.isEmpty) {
            provider.search('');
          } else {
            provider.search(value);
          }
        },
      ),
    );
  }

  Widget _buildFilterChips(LogAktivitasProvider provider) {
    final List<Widget> chips = [];

    if (_selectedAksi != null) {
      chips.add(
        Chip(
          label: Text('Aksi: ${provider.getAksiDisplayName(_selectedAksi!)}'),
          onDeleted: () {
            setState(() {
              _selectedAksi = null;
            });
            provider.filterByAksi(null);
          },
        ),
      );
    }

    if (_selectedModelType != null) {
      chips.add(
        Chip(
          label: Text('Model: ${provider.getModelTypeDisplayName(_selectedModelType!)}'),
          onDeleted: () {
            setState(() {
              _selectedModelType = null;
            });
            provider.filterByModelType(null);
          },
        ),
      );
    }

    if (_selectedDateRange != null) {
      chips.add(
        Chip(
          label: Text(
            'Tanggal: ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}',
          ),
          onDeleted: () {
            setState(() {
              _selectedDateRange = null;
            });
            provider.filterByDateRange(null, null);
          },
        ),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: chips,
      ),
    );
  }

  Widget _buildContent(LogAktivitasProvider provider) {
    if (provider.isLoading && provider.logAktivitasList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.logAktivitasList.isEmpty) {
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
              provider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Coba Lagi',
              onPressed: () => provider.refresh(),
            ),
          ],
        ),
      );
    }

    if (provider.logAktivitasList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada log aktivitas',
              style: TextStyle(fontSize: 16),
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
        itemCount: provider.logAktivitasList.length + 
                   (provider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.logAktivitasList.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final logAktivitas = provider.logAktivitasList[index];
          return _buildLogAktivitasCard(logAktivitas);
        },
      ),
    );
  }

  Widget _buildLogAktivitasCard(LogAktivitas logAktivitas) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showLogAktivitasDetail(logAktivitas),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildAksiChip(logAktivitas.aksi),
                  const Spacer(),
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(logAktivitas.tanggal),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                logAktivitas.deskripsi,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (logAktivitas.user != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      logAktivitas.user?.name ?? logAktivitas.user?.email ?? 'Unknown User',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
              if (logAktivitas.modelType != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.category,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.read<LogAktivitasProvider>()
                          .getModelTypeDisplayName(logAktivitas.modelType!),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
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

  Widget _buildAksiChip(String aksi) {
    Color color;
    switch (aksi.toLowerCase()) {
      case 'create':
        color = Colors.green;
        break;
      case 'update':
        color = Colors.blue;
        break;
      case 'delete':
        color = Colors.red;
        break;
      case 'login':
        color = Colors.purple;
        break;
      case 'logout':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        context.read<LogAktivitasProvider>().getAksiDisplayName(aksi),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => _FilterDialog(
        selectedAksi: _selectedAksi,
        selectedModelType: _selectedModelType,
        selectedDateRange: _selectedDateRange,
        onFilterApplied: (aksi, modelType, dateRange) {
          setState(() {
            _selectedAksi = aksi;
            _selectedModelType = modelType;
            _selectedDateRange = dateRange;
          });

          final provider = context.read<LogAktivitasProvider>();
          provider.filterByAksi(aksi);
          provider.filterByModelType(modelType);
          
          if (dateRange != null) {
            provider.filterByDateRange(
              DateFormat('yyyy-MM-dd').format(dateRange.start),
              DateFormat('yyyy-MM-dd').format(dateRange.end),
            );
          } else {
            provider.filterByDateRange(null, null);
          }
        },
      ),
    );
  }

  void _showLogAktivitasDetail(LogAktivitas logAktivitas) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LogAktivitasDetailScreen(
          logAktivitasId: logAktivitas.id,
        ),
      ),
    );
  }
}

class _FilterDialog extends StatefulWidget {
  final String? selectedAksi;
  final String? selectedModelType;
  final DateTimeRange? selectedDateRange;
  final Function(String?, String?, DateTimeRange?) onFilterApplied;

  const _FilterDialog({
    required this.selectedAksi,
    required this.selectedModelType,
    required this.selectedDateRange,
    required this.onFilterApplied,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  String? _selectedAksi;
  String? _selectedModelType;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _selectedAksi = widget.selectedAksi;
    _selectedModelType = widget.selectedModelType;
    _selectedDateRange = widget.selectedDateRange;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Log Aktivitas'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAksiFilter(),
            const SizedBox(height: 16),
            _buildModelTypeFilter(),
            const SizedBox(height: 16),
            _buildDateRangeFilter(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              _selectedAksi = null;
              _selectedModelType = null;
              _selectedDateRange = null;
            });
          },
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onFilterApplied(
              _selectedAksi,
              _selectedModelType,
              _selectedDateRange,
            );
            Navigator.pop(context);
          },
          child: const Text('Terapkan'),
        ),
      ],
    );
  }

  Widget _buildAksiFilter() {
    return Consumer<LogAktivitasProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aksi',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedAksi,
              decoration: const InputDecoration(
                hintText: 'Pilih aksi',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Semua'),
                ),
                ...provider.aksiTypes.map(
                  (aksi) => DropdownMenuItem<String>(
                    value: aksi,
                    child: Text(provider.getAksiDisplayName(aksi)),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedAksi = value;
                });
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildModelTypeFilter() {
    return Consumer<LogAktivitasProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jenis Model',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedModelType,
              decoration: const InputDecoration(
                hintText: 'Pilih jenis model',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Semua'),
                ),
                ...provider.modelTypes.map(
                  (modelType) => DropdownMenuItem<String>(
                    value: modelType,
                    child: Text(provider.getModelTypeDisplayName(modelType)),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedModelType = value;
                });
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rentang Tanggal',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDateRange,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Icon(Icons.date_range, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedDateRange != null
                        ? '${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}'
                        : 'Pilih rentang tanggal',
                    style: TextStyle(
                      color: _selectedDateRange != null 
                          ? Colors.black 
                          : Colors.grey[600],
                    ),
                  ),
                ),
                if (_selectedDateRange != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _selectedDateRange = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }
}

class LogAktivitasDetailScreen extends StatefulWidget {
  final int logAktivitasId;

  const LogAktivitasDetailScreen({
    super.key,
    required this.logAktivitasId,
  });

  @override
  State<LogAktivitasDetailScreen> createState() => _LogAktivitasDetailScreenState();
}

class _LogAktivitasDetailScreenState extends State<LogAktivitasDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LogAktivitasProvider>()
          .loadLogAktivitasDetail(widget.logAktivitasId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Log Aktivitas'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Consumer<LogAktivitasProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingDetail) {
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
                    provider.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Coba Lagi',
                    onPressed: () => provider.loadLogAktivitasDetail(
                        widget.logAktivitasId),
                  ),
                ],
              ),
            );
          }

          final logAktivitas = provider.selectedLogAktivitas;
          if (logAktivitas == null) {
            return const Center(
              child: Text('Log aktivitas tidak ditemukan'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailCard(logAktivitas, provider),
                const SizedBox(height: 16),
                if (logAktivitas.dataLama != null || logAktivitas.dataBaru != null)
                  _buildDataCard(logAktivitas),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(LogAktivitas logAktivitas, LogAktivitasProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Aktivitas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              'ID',
              logAktivitas.id.toString(),
            ),
            _buildDetailRow(
              'Aksi',
              provider.getAksiDisplayName(logAktivitas.aksi),
            ),
            _buildDetailRow(
              'Deskripsi',
              logAktivitas.deskripsi,
            ),
            if (logAktivitas.modelType != null)
              _buildDetailRow(
                'Jenis Model',
                provider.getModelTypeDisplayName(logAktivitas.modelType!),
              ),
            if (logAktivitas.modelId != null)
              _buildDetailRow(
                'ID Model',
                logAktivitas.modelId.toString(),
              ),
            if (logAktivitas.user != null) ...[
              _buildDetailRow(
                'User',
                logAktivitas.user?.name ?? logAktivitas.user?.email ?? 'Unknown User',
              ),
              _buildDetailRow(
                'Email',
                logAktivitas.user!.email,
              ),
              if (logAktivitas.user!.role != null)
                _buildDetailRow(
                  'Role',
                  logAktivitas.user!.role!,
                ),
            ],
            _buildDetailRow(
              'Tanggal',
              DateFormat('dd MMMM yyyy, HH:mm:ss').format(logAktivitas.tanggal),
            ),
            _buildDetailRow(
              'Dibuat',
              DateFormat('dd MMMM yyyy, HH:mm:ss').format(logAktivitas.createdAt),
            ),
          ],
        ),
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
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard(LogAktivitas logAktivitas) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Perubahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (logAktivitas.dataLama != null) ...[
              const Text(
                'Data Lama:',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Text(
                  _formatJson(logAktivitas.dataLama!),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (logAktivitas.dataBaru != null) ...[
              const Text(
                'Data Baru:',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Text(
                  _formatJson(logAktivitas.dataBaru!),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatJson(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    data.forEach((key, value) {
      buffer.writeln('$key: $value');
    });
    return buffer.toString();
  }
}