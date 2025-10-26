import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/optimization_provider.dart';

class OptimizationLogsScreen extends StatefulWidget {
  const OptimizationLogsScreen({super.key});

  @override
  State<OptimizationLogsScreen> createState() => _OptimizationLogsScreenState();
}

class _OptimizationLogsScreenState extends State<OptimizationLogsScreen> {
  String? _selectedStatus;
  String? _selectedStartDate;
  String? _selectedEndDate;
  final _scrollController = ScrollController();
  int _currentPage = 1;
  final int _perPage = 10;

  final List<String> _statusOptions = [
    'sedang_berjalan',
    'selesai',
    'dibatalkan',
    'error',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLogs();
    });
    
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _loadMoreLogs();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadLogs() {
    final provider = Provider.of<OptimizationProvider>(context, listen: false);
    provider.loadOptimizationLogs(
      page: 1,
      perPage: _perPage,
      status: _selectedStatus,
      startDate: _selectedStartDate,
      endDate: _selectedEndDate,
    );
    _currentPage = 1;
  }

  void _loadMoreLogs() {
    final provider = Provider.of<OptimizationProvider>(context, listen: false);
    final pagination = provider.logsPagination;
    
    if (pagination != null && 
        _currentPage < pagination['last_page'] && 
        !provider.isLoadingLogs) {
      _currentPage++;
      provider.loadOptimizationLogs(
        page: _currentPage,
        perPage: _perPage,
        status: _selectedStatus,
        startDate: _selectedStartDate,
        endDate: _selectedEndDate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Optimasi'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Consumer<OptimizationProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Filter chips
              if (_hasActiveFilters())
                Container(
                  padding: const EdgeInsets.all(8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (_selectedStatus != null)
                          _buildFilterChip(
                            'Status: $_selectedStatus',
                            () => setState(() {
                              _selectedStatus = null;
                              _loadLogs();
                            }),
                          ),
                        if (_selectedStartDate != null)
                          _buildFilterChip(
                            'Dari: $_selectedStartDate',
                            () => setState(() {
                              _selectedStartDate = null;
                              _loadLogs();
                            }),
                          ),
                        if (_selectedEndDate != null)
                          _buildFilterChip(
                            'Sampai: $_selectedEndDate',
                            () => setState(() {
                              _selectedEndDate = null;
                              _loadLogs();
                            }),
                          ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedStatus = null;
                              _selectedStartDate = null;
                              _selectedEndDate = null;
                            });
                            _loadLogs();
                          },
                          icon: const Icon(Icons.clear),
                          label: const Text('Hapus Filter'),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Error message
              if (provider.errorMessage != null)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.errorMessage!,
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

              // Logs list
              Expanded(
                child: provider.optimizationLogs.isEmpty && !provider.isLoadingLogs
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Tidak ada riwayat optimasi',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => _loadLogs(),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.optimizationLogs.length + 
                          (provider.isLoadingLogs ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index < provider.optimizationLogs.length) {
                            final log = provider.optimizationLogs[index];
                            return _buildLogCard(log);
                          } else {
                            // Loading indicator for pagination
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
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

  Widget _buildFilterChip(String label, VoidCallback onDeleted) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        deleteIcon: const Icon(Icons.close, size: 18),
        onDeleted: onDeleted,
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedStatus != null || 
           _selectedStartDate != null || 
           _selectedEndDate != null;
  }

  Widget _buildLogCard(log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(log.status),
                  color: _getStatusColor(log.status),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    log.algoritma,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(log.status),
              ],
            ),
            const SizedBox(height: 8),
            
            Text('Target: ${log.targetOptimasi}'),
            Text('Dimulai: ${_formatDateTime(log.waktuMulai)}'),
            
            if (log.waktuSelesai != null)
              Text('Selesai: ${_formatDateTime(log.waktuSelesai!)}'),
            
            if (log.progressPercentage != null)
              Text('Progress: ${log.progressPercentage!.toStringAsFixed(1)}%'),
              
            if (log.recommendationsCount > 0)
              Text('Rekomendasi: ${log.recommendationsCount}'),
            
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    // Load this optimization in provider and navigate to detail
                    final provider = Provider.of<OptimizationProvider>(context, listen: false);
                    provider.loadOptimization(log.id);
                    context.pop();
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('Lihat Detail'),
                ),
                if (log.recommendationsCount > 0) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      context.push('/optimization/recommendations');
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('Rekomendasi'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getStatusText(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'sedang_berjalan':
      case 'running':
        return Icons.play_circle;
      case 'selesai':
      case 'completed':
        return Icons.check_circle;
      case 'dibatalkan':
      case 'cancelled':
        return Icons.cancel;
      case 'error':
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'sedang_berjalan':
      case 'running':
        return Colors.blue;
      case 'selesai':
      case 'completed':
        return Colors.green;
      case 'dibatalkan':
      case 'cancelled':
        return Colors.orange;
      case 'error':
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'sedang_berjalan':
      case 'running':
        return 'Berjalan';
      case 'selesai':
      case 'completed':
        return 'Selesai';
      case 'dibatalkan':
      case 'cancelled':
        return 'Dibatalkan';
      case 'error':
      case 'failed':
        return 'Error';
      default:
        return status.toUpperCase();
    }
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Filter Riwayat Optimasi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    hintText: 'Pilih status',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: _statusOptions.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(_getStatusText(status)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                const Text('Tanggal Mulai:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: const InputDecoration(
                    hintText: 'yyyy-mm-dd',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(text: _selectedStartDate ?? ''),
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedStartDate = date.toString().split(' ')[0];
                      });
                    }
                  },
                ),
                
                const SizedBox(height: 16),
                const Text('Tanggal Akhir:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: const InputDecoration(
                    hintText: 'yyyy-mm-dd',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(text: _selectedEndDate ?? ''),
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedEndDate = date.toString().split(' ')[0];
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedStatus = null;
                  _selectedStartDate = null;
                  _selectedEndDate = null;
                });
              },
              child: const Text('Reset'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                this.setState(() {});
                _loadLogs();
              },
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}