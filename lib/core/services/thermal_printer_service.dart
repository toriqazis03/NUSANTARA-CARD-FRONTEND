import 'dart:convert';

import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class ThermalPrinterService {
  static ThermalPrinterService? _instance;
  static ThermalPrinterService get instance => _instance ??= ThermalPrinterService._();
  
  ThermalPrinterService._();

  /// Get list of available bluetooth printers
  Future<List<BluetoothInfo>> getAvailableDevices() async {
    try {
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return devices;
    } catch (e) {
      print('Error getting devices: $e');
      return [];
    }
  }

  /// Connect to a bluetooth printer
  Future<bool> connectToPrinter(BluetoothInfo device) async {
    try {
      print('ThermalPrinterService: Connecting to ${device.name} (${device.macAdress})');
      
      // Check if already connected
      final isAlreadyConnected = await PrintBluetoothThermal.connectionStatus;
      if (isAlreadyConnected) {
        print('ThermalPrinterService: Already connected to printer');
        return true;
      }
      
      final connected = await PrintBluetoothThermal.connect(macPrinterAddress: device.macAdress);
      print('ThermalPrinterService: Connection result: $connected');
      
      // Double check connection status
      if (connected) {
        final status = await PrintBluetoothThermal.connectionStatus;
        print('ThermalPrinterService: Final connection status: $status');
        return status;
      }
      
      return connected;
    } catch (e) {
      print('ThermalPrinterService: Error connecting to printer: $e');
      return false;
    }
  }

  /// Disconnect from printer
  Future<void> disconnectPrinter() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } catch (e) {
      print('Error disconnecting from printer: $e');
    }
  }

  /// Check if printer is connected
  Future<bool> get isConnected async {
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (e) {
      return false;
    }
  }

  /// Print barang QR code with receipt format
  Future<bool> printBarangQr({
    required String namaBarang,
    required String kodeBarang,
    required String kategori,
    required String qrCodeBase64,
    required String barcode,
  }) async {
    try {
      print('ThermalPrinterService: Starting print job');
      print('ThermalPrinterService: Barang: $namaBarang');
      print('ThermalPrinterService: QR Code length: ${qrCodeBase64.length}');
      
      // Check connection status first
      final isConnected = await PrintBluetoothThermal.connectionStatus;
      print('ThermalPrinterService: Printer connected: $isConnected');
      
      if (!isConnected) {
        print('ThermalPrinterService: ERROR - Printer not connected');
        return false;
      }
      
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);
      List<int> bytes = [];

      // Print header
      bytes += generator.text(
        'NCS MOBILE',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
          bold: true,
        ),
      );
      
      bytes += generator.text(
        'Warehouse Management',
        styles: const PosStyles(align: PosAlign.center),
      );
      
      bytes += generator.hr();
      bytes += generator.feed(1);

      // Print barang info
      bytes += generator.text(
        'INFORMASI BARANG',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
        ),
      );
      
      bytes += generator.feed(1);
      bytes += generator.text('Nama: $namaBarang');
      bytes += generator.text('Kode: $kodeBarang');
      bytes += generator.text('Kategori: $kategori');
      bytes += generator.text('Barcode: $barcode');
      bytes += generator.feed(1);

      // Print QR code if available
      if (qrCodeBase64.isNotEmpty) {
        try {
          // Decode base64 QR code
          final qrBytes = base64Decode(qrCodeBase64);
          final qrImage = img.decodeImage(qrBytes);
          
          if (qrImage != null) {
            // Resize image to fit thermal printer (max 384px for 58mm paper)
            final resized = img.copyResize(
              qrImage, 
              width: 200, 
              height: 200,
              interpolation: img.Interpolation.nearest,
            );
            
            // Convert to black and white for better thermal printing
            final bw = img.grayscale(resized);
            final contrast = img.adjustColor(bw, contrast: 2.0);
            
            bytes += generator.text(
              'QR CODE:',
              styles: const PosStyles(
                align: PosAlign.center,
                bold: true,
              ),
            );
            bytes += generator.feed(1);
            
            // Print the image
            bytes += generator.imageRaster(contrast);
            bytes += generator.feed(1);
          }
        } catch (e) {
          print('Error processing QR image: $e');
          // Print fallback text if QR image fails
          bytes += generator.text(
            'QR CODE: $barcode',
            styles: const PosStyles(align: PosAlign.center),
          );
          bytes += generator.feed(1);
        }
      }

      // Print footer
      bytes += generator.hr();
      bytes += generator.text(
        'Dicetak: ${DateTime.now().toString().substring(0, 19)}',
        styles: const PosStyles(align: PosAlign.center),
      );
      
      bytes += generator.feed(2);
      bytes += generator.cut();

      // Send to printer
      print('ThermalPrinterService: Sending ${bytes.length} bytes to printer');
      final result = await PrintBluetoothThermal.writeBytes(bytes);
      print('ThermalPrinterService: Print result: $result');
      return result;
      
    } catch (e) {
      print('Error printing: $e');
      return false;
    }
  }

  /// Print simple text receipt
  Future<bool> printText(String text) async {
    try {
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);
      List<int> bytes = [];

      bytes += generator.text(
        text,
        styles: const PosStyles(align: PosAlign.center),
      );
      
      bytes += generator.feed(2);
      bytes += generator.cut();

      final result = await PrintBluetoothThermal.writeBytes(bytes);
      return result;
      
    } catch (e) {
      print('Error printing text: $e');
      return false;
    }
  }
}