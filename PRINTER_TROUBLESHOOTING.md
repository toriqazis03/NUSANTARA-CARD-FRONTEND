# Panduan Troubleshooting Printer

## Masalah: Tidak bisa tersambung ke printer

### Langkah-langkah debugging:

1. **Pastikan Printer Sudah Di-pair**
   - Buka Settings Android > Bluetooth
   - Pastikan printer thermal sudah di-pair (paired devices)
   - Jika belum, lakukan pairing terlebih dahulu

2. **Cek Jarak dan Power**
   - Pastikan printer dalam jangkauan bluetooth (< 10 meter)
   - Pastikan printer sudah menyala dan ready (lampu indikator)
   - Pastikan battery printer tidak low

3. **Cek Permission Android**
   - Pastikan app memiliki permission:
     - Bluetooth
     - Location (diperlukan untuk bluetooth scanning)
   - Restart app setelah memberikan permission

4. **Cek Console Log**
   - Buka developer console/debug log
   - Lihat pesan debug yang dimulai dengan "DEBUG:" dan "ThermalPrinterService:"
   - Catat error message untuk troubleshooting

### Error Messages yang Umum:

#### "Gagal terhubung ke printer"
- **Penyebab**: Printer tidak di-pair atau tidak dalam jangkauan
- **Solusi**: Pair printer di settings bluetooth Android, pastikan jarak dekat

#### "QR Code tidak tersedia dari server (qr_code: null)"
- **Penyebab**: Server tidak mengembalikan base64 QR code
- **Solusi**: App akan otomatis generate QR code lokal sebagai fallback

#### "Gagal mencetak QR code"
- **Penyebab**: 
  - Printer kehabisan kertas
  - Koneksi bluetooth terputus saat printing
  - Format data QR tidak valid
- **Solusi**: Cek kertas printer, reconnect bluetooth

#### "Connection result: false"
- **Penyebab**: MAC address salah atau printer tidak ready
- **Solusi**: 
  - Unpair dan pair ulang printer
  - Restart printer
  - Pastikan printer tidak terhubung ke device lain

### Tips Debugging:

1. **Test Koneksi Sederhana**
   - Coba connect ke printer dari app bluetooth lain dulu
   - Pastikan printer bisa menerima print job dari device lain

2. **Restart Sequence**
   - Restart app
   - Restart printer
   - Clear bluetooth cache di Android settings
   - Unpair dan pair ulang printer

3. **Check Console Log**
   ```
   DEBUG: Trying to connect to printer: [Printer Name] ([MAC Address])
   ThermalPrinterService: Connecting to [Printer Name] ([MAC Address])
   ThermalPrinterService: Connection result: true/false
   ThermalPrinterService: Printer connected: true/false
   ```

4. **Alternative MAC Address**
   - Beberapa printer memiliki MAC address yang berbeda di settings vs yang terdeteksi
   - Coba cari printer dengan nama yang sama tapi MAC berbeda

### Printer Yang Direkomendasikan:
- Printer thermal 58mm dengan bluetooth
- Support ESC/POS commands
- Brands yang tested: Epson, Zebra, HOIN, Xprinter

### Debug Mode:
Untuk melihat log detail, enable developer options di Android dan gunakan `flutter logs` atau lihat console di development mode.