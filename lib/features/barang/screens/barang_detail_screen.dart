import 'dart:convert';
import 'dart:typed_data';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/services/thermal_printer_service.dart';
import '../../../shared/widgets/printer_selection_dialog.dart';
import '../models/models.dart';
import '../providers/barang_provider.dart';

class BarangDetailScreen extends StatefulWidget {
  final String barangId;

  const BarangDetailScreen({
    super.key,
    required this.barangId,
  });

  @override
  State<BarangDetailScreen> createState() => _BarangDetailScreenState();
}

class _BarangDetailScreenState extends State<BarangDetailScreen> {
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _loadBarangDetail();
    });
  }

  void _loadBarangDetail() {
    final provider = context.read<BarangProvider>();
    provider.getBarangById(widget.barangId);
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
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
          Consumer<BarangProvider>(
            builder: (context, provider, child) {
              if (provider.selectedBarang != null) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Print Barcode Button
                    IconButton(
                      onPressed: () => _showPrintBarcodeDialog(provider.selectedBarang!),
                      icon: const Icon(Icons.qr_code),
                      tooltip: 'Print Code 128 Barcode',
                    ),
                    // Menu Button
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleMenuAction(value, provider.selectedBarang!),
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
                      value: 'toggle_status',
                      child: Row(
                        children: [
                          Icon(
                            provider.selectedBarang!.aktif ? Icons.toggle_off : Icons.toggle_on,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(provider.selectedBarang!.aktif ? 'Nonaktifkan' : 'Aktifkan'),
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
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Consumer<BarangProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.selectedBarang == null) {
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
                    onPressed: _loadBarangDetail,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (provider.selectedBarang == null) {
            return const Center(
              child: Text('Barang tidak ditemukan'),
            );
          }

          final barang = provider.selectedBarang!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Basic Information Card
                _buildBasicInfoCard(barang),
                
                const SizedBox(height: 16),
                
                // Specifications Card
                _buildSpecificationsCard(barang),
                
                const SizedBox(height: 16),
                
                // Status & Priority Card
                _buildStatusCard(barang),
                
                const SizedBox(height: 16),
                
                // Timestamps Card
                _buildTimestampsCard(barang),
                
                const SizedBox(height: 24),
                
                // Action Buttons
                _buildActionButtons(barang, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBasicInfoCard(Barang barang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Dasar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Nama Barang', barang.namaBarang),
            _buildDetailRow('Kode Barang', barang.kodeBarang),
            if (barang.namaKategori != null)
              _buildDetailRow('Kategori', barang.namaKategori!),
            if (barang.deskripsi != null && barang.deskripsi!.isNotEmpty)
              _buildDetailRow('Deskripsi', barang.deskripsi!),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationsCard(Barang barang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.straighten, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Spesifikasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementCard(
                    'Panjang',
                    '${barang.panjang.toStringAsFixed(1)} cm',
                    Icons.straighten,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMeasurementCard(
                    'Lebar',
                    '${barang.lebar.toStringAsFixed(1)} cm',
                    Icons.straighten,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementCard(
                    'Tinggi',
                    '${barang.tinggi.toStringAsFixed(1)} cm',
                    Icons.straighten,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMeasurementCard(
                    'Volume',
                    '${barang.volume.toStringAsFixed(1)} cm³',
                    Icons.view_in_ar,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementCard(
                    'Berat',
                    '${barang.berat.toStringAsFixed(1)} kg',
                    Icons.fitness_center,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: SizedBox()), // Empty space for alignment
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: Colors.blue),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(Barang barang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.flag_outlined, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Status & Prioritas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatusChip(
                    'Status',
                    barang.statusText,
                    barang.aktif ? Colors.green : Colors.red,
                    barang.aktif ? Icons.check_circle : Icons.cancel,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPriorityChip(barang.prioritas),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatusChip(
                    'Mudah Pecah',
                    barang.mudahPecah ? 'Ya' : 'Tidak',
                    barang.mudahPecah ? Colors.orange : Colors.green,
                    barang.mudahPecah ? Icons.warning : Icons.check,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: SizedBox()), // Empty space for alignment
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(String prioritas) {
    Color color;
    IconData icon;
    
    switch (prioritas.toLowerCase()) {
      case 'tinggi':
        color = Colors.red;
        icon = Icons.priority_high;
        break;
      case 'sedang':
        color = Colors.orange;
        icon = Icons.remove;
        break;
      case 'rendah':
        color = Colors.green;
        icon = Icons.low_priority;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 8),
          Text(
            prioritas.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Prioritas',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimestampsCard(Barang barang) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Waktu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Dibuat', _formatDateTime(barang.createdAt)),
            _buildDetailRow('Diperbarui', _formatDateTime(barang.updatedAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Barang barang, BarangProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => context.go('/barang/${barang.id}/edit'),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Barang'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _toggleStatus(barang, provider),
                icon: Icon(barang.aktif ? Icons.toggle_off : Icons.toggle_on),
                label: Text(barang.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: barang.aktif ? Colors.orange : Colors.green,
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
            onPressed: () => _deleteBarang(barang, provider),
            icon: const Icon(Icons.delete),
            label: const Text('Hapus Barang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          const Text(': ', style: TextStyle(fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action, Barang barang) {
    switch (action) {
      case 'edit':
        context.go('/barang/${barang.id}/edit');
        break;
      case 'toggle_status':
        _toggleStatus(barang, context.read<BarangProvider>());
        break;
      case 'delete':
        _deleteBarang(barang, context.read<BarangProvider>());
        break;
    }
  }

  void _toggleStatus(Barang barang, BarangProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${barang.aktif ? 'Nonaktifkan' : 'Aktifkan'} Barang'),
        content: Text(
          'Apakah Anda yakin ingin ${barang.aktif ? 'menonaktifkan' : 'mengaktifkan'} barang "${barang.namaBarang}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.toggleBarangStatus(barang.id.toString());
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Barang berhasil ${barang.aktif ? 'dinonaktifkan' : 'diaktifkan'}',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: barang.aktif ? Colors.orange : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(barang.aktif ? 'Nonaktifkan' : 'Aktifkan'),
          ),
        ],
      ),
    );
  }

  void _deleteBarang(Barang barang, BarangProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: Text(
          'Apakah Anda yakin ingin menghapus barang "${barang.namaBarang}"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteBarang(barang.id.toString());
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Barang berhasil dihapus'),
                    backgroundColor: Colors.green,
                  ),
                );
                context.go('/barang');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showPrintBarcodeDialog(Barang barang) {
    showDialog(
      context: context,
      builder: (context) => _BarcodeDialog(barang: barang),
    );
  }
}

class _BarcodeDialog extends StatefulWidget {
  final Barang barang;

  const _BarcodeDialog({required this.barang});

  @override
  State<_BarcodeDialog> createState() => _BarcodeDialogState();
}

class _BarcodeDialogState extends State<_BarcodeDialog> {
  QrCodeResponse? _qrCodeResponse;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generateBarcode();
  }

  Future<void> _generateBarcode() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final provider = context.read<BarangProvider>();
    final response = await provider.generateBarangQrCode(widget.barang.id.toString());

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response != null) {
          _qrCodeResponse = response;
        } else {
          _error = 'Gagal generate Code 128 barcode';
        }
      });
    }
  }

  Uint8List? _decodeBase64Image(String? base64String) {
    if (base64String == null || base64String.isEmpty) {
      return null;
    }
    
    try {
      // Check if it's SVG format
      if (base64String.startsWith('data:image/svg+xml;base64,')) {
        print('DEBUG: Code 128 barcode is SVG format, cannot decode directly');
        // For SVG, we'll need to use fallback Code 128 generation
        return null;
      }
      
      // Remove data:image/png;base64, prefix if exists
      String cleanBase64 = base64String.replaceFirst(RegExp(r'data:image/[^;]+;base64,'), '');
      return base64Decode(cleanBase64);
    } catch (e) {
      print('Error decoding base64: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Code 128 Barcode',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Barang Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.barang.namaBarang,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kode: ${widget.barang.kodeBarang}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (widget.barang.namaKategori != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Kategori: ${widget.barang.namaKategori}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Code 128 Barcode Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: _buildBarcodeContent(),
            ),
            const SizedBox(height: 16),
            
            // Barcode Data Info
            if (_qrCodeResponse != null)
              Text(
                'Barcode: ${_qrCodeResponse!.barcode}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 24),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _qrCodeResponse != null ? () {
                      Navigator.pop(context);
                      _shareBarcode();
                    } : null,
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _qrCodeResponse != null ? () {
                      Navigator.pop(context);
                      _printBarcode();
                    } : null,
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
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

  Widget _buildBarcodeContent() {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Generating Code 128 Barcode...'),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error,
                size: 48,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red[600]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _generateBarcode,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_qrCodeResponse != null) {
      final imageData = _decodeBase64Image(_qrCodeResponse!.qrCode);
      
      if (imageData != null) {
        // Display base64 image from server (if server returns Code 128 image)
        return Image.memory(
          imageData,
          width: 300,
          height: 100,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return _buildFallbackBarcode();
          },
        );
      } else {
        // Fallback to Code 128 BarcodeWidget if base64 decode fails
        return _buildFallbackBarcode();
      }
    }

    return const SizedBox(height: 100);
  }

  Widget _buildFallbackBarcode() {
    return BarcodeWidget(
      barcode: Barcode.code128(),
      data: _qrCodeResponse?.barcode ?? widget.barang.kodeBarang,
      width: 300,
      height: 100,
      backgroundColor: Colors.white,
      color: Colors.black,
      errorBuilder: (context, error) {
        return const Center(
          child: Text(
            'Error displaying Code 128 Barcode',
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  void _shareBarcode() {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share Code 128 Barcode - Feature coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _printBarcode() {
    if (_qrCodeResponse == null) return;

    // Store necessary data before showing dialog
    final qrResponse = _qrCodeResponse!;
    final barang = widget.barang;
    final currentContext = context;

    showDialog(
      context: context,
      builder: (dialogContext) => PrinterSelectionDialog(
        onPrinterSelected: (device) {
          print('DEBUG: Printer selected: ${device.name}');
          print('DEBUG: Widget mounted at selection: $mounted');
          print('DEBUG: Current context mounted: ${currentContext.mounted}');
          
          // Use a standalone function that doesn't rely on widget state
          _connectAndPrintStandalone(
            device: device,
            qrResponse: qrResponse,
            barang: barang,
            originalContext: currentContext,
          );
        },
      ),
    );
  }

  static Future<void> _connectAndPrintStandalone({
    required BluetoothInfo device,
    required QrCodeResponse qrResponse,
    required Barang barang,
    required BuildContext originalContext,
  }) async {
    print('DEBUG: _connectAndPrintStandalone called with device: ${device.name} (${device.macAdress})');
    print('DEBUG: Original context mounted: ${originalContext.mounted}');
    
    if (!originalContext.mounted) {
      print('DEBUG: Original context not mounted, using global navigator');
    }

    try {
      final printerService = ThermalPrinterService.instance;
      
      print('DEBUG: Trying to connect to printer: ${device.name} (${device.macAdress})');
      
      // Show connecting dialog using the original context if available, otherwise use global navigator
      final contextToUse = originalContext.mounted ? originalContext : 
          (originalContext.mounted ? originalContext : null);
          
      if (contextToUse != null) {
        showDialog(
          context: contextToUse,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('Menghubungkan ke ${device.name}...'),
              ],
            ),
          ),
        );
      }

      // Connect to printer
      print('DEBUG: Attempting connection...');
      final connected = await printerService.connectToPrinter(device);
      print('DEBUG: Connection result: $connected');
      
      if (!connected) {
        if (contextToUse?.mounted == true) {
          Navigator.pop(contextToUse!); // Close connecting dialog
          _showErrorMessageStatic(contextToUse, 'Gagal terhubung ke printer ${device.name}.\n\nPastikan:\n• Printer sudah di-pair dengan perangkat\n• Printer dalam jangkauan\n• Printer dalam mode siap');
        }
        return;
      }

      print('DEBUG: Connected successfully, preparing Code 128 barcode...');

      // Check if Code 128 barcode is available and handle different formats
      String? printableBarcodeCode;
      String barcodeSource = '';
      
      if (qrResponse.qrCode != null && qrResponse.qrCode!.isNotEmpty) {
        if (qrResponse.qrCode!.startsWith('data:image/svg+xml;base64,')) {
          print('DEBUG: Server returned SVG Code 128 barcode, converting to PNG for printing');
          barcodeSource = 'converted from server SVG';
          
          // Extract barcode/code data to generate PNG QR
          final qrData = qrResponse.barcode.isNotEmpty 
              ? qrResponse.barcode 
              : '${barang.kodeBarang}|${barang.namaBarang}';
              
          try {
            final qrValidationResult = QrValidator.validate(
              data: qrData,
              version: QrVersions.auto,
              errorCorrectionLevel: QrErrorCorrectLevel.L,
            );
            
            if (qrValidationResult.status == QrValidationStatus.valid) {
              final qrCode = qrValidationResult.qrCode!;
              final painter = QrPainter.withQr(
                qr: qrCode,
                color: const Color(0xFF000000),
                emptyColor: const Color(0xFFFFFFFF),
                gapless: false,
              );
              
              final picData = await painter.toImageData(200);
              if (picData != null) {
                final bytes = picData.buffer.asUint8List();
                printableBarcodeCode = base64Encode(bytes);
              }
            }
          } catch (e) {
            print('DEBUG: SVG to PNG conversion failed: $e');
          }
        } else if (qrResponse.qrCode!.startsWith('data:image/png;base64,')) {
          print('DEBUG: Server returned PNG Code 128 barcode, using directly');
          barcodeSource = 'server PNG';
          printableBarcodeCode = qrResponse.qrCode!.replaceFirst('data:image/png;base64,', '');
        }
      }
      
      // If no valid barcode from server, generate locally
      if (printableBarcodeCode == null) {
        print('DEBUG: Generating Code 128 barcode locally for printing');
        barcodeSource = 'local generation';
        
        try {
          final qrData = '${barang.kodeBarang}|${barang.namaBarang}';
          final qrValidationResult = QrValidator.validate(
            data: qrData,
            version: QrVersions.auto,
            errorCorrectionLevel: QrErrorCorrectLevel.L,
          );
          
          if (qrValidationResult.status == QrValidationStatus.valid) {
            final qrCode = qrValidationResult.qrCode!;
            final painter = QrPainter.withQr(
              qr: qrCode,
              color: const Color(0xFF000000),
              emptyColor: const Color(0xFFFFFFFF),
              gapless: false,
            );
            
            final picData = await painter.toImageData(200);
            if (picData != null) {
              final bytes = picData.buffer.asUint8List();
              printableBarcodeCode = base64Encode(bytes);
            }
          }
        } catch (e) {
          print('DEBUG: Local Code 128 barcode generation failed: $e');
        }
      }
      
      if (printableBarcodeCode == null) {
        if (contextToUse?.mounted == true) {
          Navigator.pop(contextToUse!); // Close connecting dialog
          _showErrorMessageStatic(contextToUse, 'Gagal mempersiapkan Code 128 barcode untuk printing.\n\nTidak bisa convert SVG atau generate barcode lokal.');
        }
        await printerService.disconnectPrinter();
        return;
      }

      print('DEBUG: Printing Code 128 barcode ($barcodeSource)...');
      print('DEBUG: Code 128 Barcode length: ${printableBarcodeCode.length}');
      
      // Print Code 128 barcode
      final printed = await printerService.printBarangQr(
        namaBarang: barang.namaBarang,
        kodeBarang: barang.kodeBarang,
        kategori: barang.namaKategori ?? '',
        qrCodeBase64: printableBarcodeCode,
        barcode: qrResponse.barcode.isNotEmpty ? qrResponse.barcode : barang.kodeBarang,
      );

      print('DEBUG: Print result: $printed');

      if (contextToUse?.mounted == true) {
        Navigator.pop(contextToUse!); // Close connecting dialog

        if (printed) {
          _showSuccessMessageStatic(contextToUse, 'Code 128 Barcode berhasil dicetak ke ${device.name}!\n($barcodeSource)');
        } else {
          _showErrorMessageStatic(contextToUse, 'Gagal mencetak Code 128 barcode.\n\nPossible issues:\n• Format barcode tidak valid\n• Printer kehabisan kertas\n• Koneksi terputus saat printing');
        }
      }

      // Disconnect printer
      await printerService.disconnectPrinter();

    } catch (e) {
      print('DEBUG: Error in _connectAndPrintStandalone: $e');
      print('DEBUG: Error stack trace: ${StackTrace.current}');
      
      final contextToUse = originalContext.mounted ? originalContext : null;
      
      if (contextToUse != null) {
        // Try to close connecting dialog if it's still open
        try {
          Navigator.pop(contextToUse);
        } catch (_) {
          print('DEBUG: Could not close dialog, might already be closed');
        }
        
        _showErrorMessageStatic(contextToUse, 'Error saat menghubungkan ke printer:\n$e');
      }
      
      // Ensure printer is disconnected
      try {
        await ThermalPrinterService.instance.disconnectPrinter();
      } catch (_) {}
    }
  }

  static void _showErrorMessageStatic(BuildContext context, String message) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void _showSuccessMessageStatic(BuildContext context, String message) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

}