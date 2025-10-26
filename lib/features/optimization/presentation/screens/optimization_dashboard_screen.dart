import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../presentation/providers/optimization_provider.dart';

class OptimizationDashboardScreen extends StatefulWidget {
  const OptimizationDashboardScreen({super.key});

  @override
  State<OptimizationDashboardScreen> createState() => _OptimizationDashboardScreenState();
}

class _OptimizationDashboardScreenState extends State<OptimizationDashboardScreen> {

  


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<OptimizationProvider>(context, listen: false);
      provider.loadWarehouseState();
      provider.loadAlgorithms();
      provider.loadOptimizationStatistics();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Optimasi Gudang'),
        backgroundColor: Colors.blue[700],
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
      ),
      body: Consumer<OptimizationProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await provider.loadWarehouseState();
              await provider.loadAlgorithms();
              if (provider.currentOptimization != null) {
                await provider.refreshOptimizationStatus();
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.errorMessage != null)
                    _buildErrorCard(provider.errorMessage!, provider),
                  
                  // Warehouse State Summary
                  _buildWarehouseStateCard(provider),
                  
                  const SizedBox(height: 16),
                  
                  // Current Optimization Status
                  if (provider.currentOptimization != null)
                    _buildCurrentOptimizationCard(provider),
                  
                  const SizedBox(height: 16),
                  
                  // Start New Optimization
                  if (!provider.hasRunningOptimization)
                    _buildStartOptimizationCard(provider),
                  
                  const SizedBox(height: 16),
                  
                  // Quick Actions
                  _buildQuickActionsCard(),
                  
                  const SizedBox(height: 16),
                  
                  // Statistics Card
                  _buildStatisticsCard(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorCard(String error, OptimizationProvider provider) {
    return Card(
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
    );
  }

  Widget _buildWarehouseStateCard(OptimizationProvider provider) {
    final warehouseState = provider.warehouseState;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warehouse, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Status Gudang',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (provider.isLoadingWarehouseState)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (warehouseState != null) ...[
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Total Area',
                      '${warehouseState.totalAreas}',
                      Icons.grid_view,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Total Barang',
                      '${warehouseState.totalItems}',
                      Icons.inventory,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Kapasitas Total',
                      '${_parseToDouble(warehouseState.totalCapacity).toStringAsFixed(1)}',
                      Icons.storage,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Utilisasi',
                      '${_parseToDouble(warehouseState.capacityUtilization).toStringAsFixed(1)}%',
                      Icons.analytics,
                      Colors.purple,
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Center(
                child: Text('Data gudang tidak tersedia'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentOptimizationCard(OptimizationProvider provider) {
    final optimization = provider.currentOptimization!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: Colors.green[700]),
                const SizedBox(width: 8),
                const Text(
                  'Status Optimasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                _buildStatusChip(optimization.status),
              ],
            ),
            const SizedBox(height: 16),
            
            Text('Algoritma: ${optimization.algoritma}'),
            Text('Target: ${optimization.targetOptimasi}'),
            Text('Dimulai: ${_formatDateTime(optimization.waktuMulai)}'),
            
            if (optimization.waktuSelesai != null)
              Text('Selesai: ${_formatDateTime(optimization.waktuSelesai!)}'),
            
            if (provider.hasRunningOptimization) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: optimization.progressPercentage != null 
                  ? _parseToDouble(optimization.progressPercentage) / 100 
                  : null,
              ),
              const SizedBox(height: 8),
              if (optimization.progressPercentage != null)
                Text('Progress: ${_parseToDouble(optimization.progressPercentage).toStringAsFixed(1)}%'),
              
              if (provider.getTimeRemaining() != null) ...[
                const SizedBox(height: 4),
                Text('Estimasi selesai: ${_formatDuration(provider.getTimeRemaining()!)}'),
              ],
            ],
            
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isLoading ? null : () {
                      provider.refreshOptimizationStatus();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ),
                const SizedBox(width: 12),
                if (provider.hasRunningOptimization)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : () async {
                        final success = await provider.cancelOptimization();
                        if (!mounted) return;
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success 
                              ? 'Optimasi berhasil dibatalkan' 
                              : 'Gagal membatalkan optimasi'),
                            backgroundColor: success ? Colors.orange : Colors.red,
                          ),
                        );
                      },
                      icon: const Icon(Icons.stop),
                      label: const Text('Batalkan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            if (optimization.recommendationsCount > 0) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push('/optimization/recommendations');
                  },
                  icon: const Icon(Icons.list),
                  label: Text('Lihat Rekomendasi (${optimization.recommendationsCount})'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String displayText;
    
    switch (status) {
      case 'sedang_berjalan':
      case 'running':
        color = Colors.orange;
        displayText = 'Berjalan';
        break;
      case 'selesai':
      case 'completed':
        color = Colors.green;
        displayText = 'Selesai';
        break;
      case 'failed':
      case 'error':
        color = Colors.red;
        displayText = 'Error';
        break;
      default:
        color = Colors.grey;
        displayText = status;
    }
    
    return Chip(
      label: Text(displayText),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color, fontSize: 12),
    );
  }

  Widget _buildStartOptimizationCard(OptimizationProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.play_circle, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Mulai Optimasi Baru',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Gunakan algoritma Simulated Annealing untuk mengoptimalkan penempatan barang di gudang.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push('/optimization/form');
                },
                icon: const Icon(Icons.settings),
                label: const Text('Konfigurasi & Mulai Optimasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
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

  Widget _buildQuickActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.quick_contacts_dialer, color: Colors.purple[700]),
                const SizedBox(width: 8),
                const Text(
                  'Aksi Cepat',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push('/optimization/recommendations');
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('Rekomendasi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push('/optimization/logs');
                    },
                    icon: const Icon(Icons.history),
                    label: const Text('Riwayat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }



  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  Widget _buildStatisticsCard(OptimizationProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.purple[700]),
                const SizedBox(width: 8),
                const Text(
                  'Statistik Optimasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: provider.isLoadingStatistics ? null : () {
                    provider.loadOptimizationStatistics();
                  },
                  icon: provider.isLoadingStatistics 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (provider.statistics != null) ...[
              _buildStatisticItem(
                'Total Optimasi',
                provider.statistics!['total_optimasi']?.toString() ?? '0',
                Icons.inventory,
                Colors.blue[700]!,
              ),
              const SizedBox(height: 8),
              _buildStatisticItem(
                'Optimasi Berhasil',
                provider.statistics!['optimasi_berhasil']?.toString() ?? '0',
                Icons.check_circle,
                Colors.green[700]!,
              ),
              const SizedBox(height: 8),
              _buildStatisticItem(
                'Optimasi Gagal',
                provider.statistics!['optimasi_gagal']?.toString() ?? '0',
                Icons.error,
                Colors.red[700]!,
              ),
              const SizedBox(height: 8),
              _buildStatisticItem(
                'Sedang Berjalan',
                provider.statistics!['optimasi_berjalan']?.toString() ?? '0',
                Icons.hourglass_empty,
                Colors.orange[700]!,
              ),
              const SizedBox(height: 8),
              _buildStatisticItem(
                'Rata-rata Waktu',
                '${_parseToDouble(provider.statistics!['rata_rata_waktu']).toStringAsFixed(2)}s',
                Icons.timer,
                Colors.purple[700]!,
              ),
            ] else ...[
              const Center(
                child: Text(
                  'Tekan refresh untuk memuat statistik',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}