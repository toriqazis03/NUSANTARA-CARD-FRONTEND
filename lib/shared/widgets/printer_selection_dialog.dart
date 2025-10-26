import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../core/services/thermal_printer_service.dart';

class PrinterSelectionDialog extends StatefulWidget {
  final Function(BluetoothInfo) onPrinterSelected;

  const PrinterSelectionDialog({
    super.key,
    required this.onPrinterSelected,
  });

  @override
  State<PrinterSelectionDialog> createState() => _PrinterSelectionDialogState();
}

class _PrinterSelectionDialogState extends State<PrinterSelectionDialog> {
  final ThermalPrinterService _printerService = ThermalPrinterService.instance;
  List<BluetoothInfo> _devices = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkBluetooth();
  }

  Future<void> _checkBluetooth() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get paired bluetooth devices
      final devices = await _printerService.getAvailableDevices();
      
      setState(() {
        _devices = devices;
        _isLoading = false;
      });

      if (devices.isEmpty) {
        setState(() {
          _error = 'Tidak ada perangkat bluetooth yang dipasangkan. Pasangkan printer thermal terlebih dahulu di pengaturan bluetooth.';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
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
                  'Pilih Printer',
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

            // Content
            if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Mencari printer bluetooth...'),
                ],
              )
            else if (_error != null)
              Column(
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
                    onPressed: _checkBluetooth,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              )
            else if (_devices.isEmpty)
              Column(
                children: [
                  Icon(
                    Icons.bluetooth_disabled,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tidak ada printer yang tersedia.\nPastikan printer bluetooth sudah dipasangkan dengan perangkat ini.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _checkBluetooth,
                    child: const Text('Refresh'),
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih printer bluetooth:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final device = _devices[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.print),
                            title: Text(
                              device.name,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(device.macAdress),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPrinterSelected(device);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

            if (!_isLoading && _error == null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _checkBluetooth,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}