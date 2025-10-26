import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/area_gudang_provider.dart';

class AreaGudangFormScreen extends StatefulWidget {
  final String? areaId; // null untuk create, ada value untuk edit

  const AreaGudangFormScreen({
    super.key,
    this.areaId,
  });

  @override
  State<AreaGudangFormScreen> createState() => _AreaGudangFormScreenState();
}

class _AreaGudangFormScreenState extends State<AreaGudangFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  
  // Controllers
  final _kodeAreaController = TextEditingController();
  final _namaAreaController = TextEditingController();
  final _kapasitasController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _koordinatXController = TextEditingController();
  final _koordinatYController = TextEditingController();
  
  // Form state
  String _selectedJenisArea = 'rak';
  String _selectedGudangId = '1'; // TODO: Load from actual gudang data
  double _selectedKoordinatX = 0.0;
  double _selectedKoordinatY = 0.0;
  
  // Map state
  final MapController _mapController = MapController();
  LatLng _mapCenter = const LatLng(-6.2088, 106.8456); // Jakarta default
  LatLng? _selectedLocation;
  
  bool _isEditMode = false;
  AreaGudang? _existingArea;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.areaId != null;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isEditMode) {
        _loadExistingData();
      } else {
        _getCurrentLocationAndSetDefault();
      }
    });
  }

  void _loadExistingData() {
    final provider = context.read<AreaGudangProvider>();
    provider.getAreaGudangById(widget.areaId!).then((_) {
      _existingArea = provider.selectedAreaGudang;
      if (_existingArea != null) {
        _populateForm(_existingArea!);
      }
    });
  }

  void _populateForm(AreaGudang area) {
    setState(() {
      _kodeAreaController.text = area.kodeArea;
      _namaAreaController.text = area.namaArea;
      _selectedJenisArea = area.jenisArea;
      _selectedGudangId = area.gudangId;
      _kapasitasController.text = area.kapasitasMaksimal.toString();
      _deskripsiController.text = area.deskripsi ?? '';
      _selectedKoordinatX = area.koordinatX;
      _selectedKoordinatY = area.koordinatY;
      _koordinatXController.text = area.koordinatX.toString();
      _koordinatYController.text = area.koordinatY.toString();
      
      // Set map location
      _selectedLocation = LatLng(area.koordinatY, area.koordinatX); // Y=lat, X=lng
      _mapCenter = _selectedLocation!;
    });
  }

  Future<void> _getCurrentLocationAndSetDefault() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setDefaultCoordinates();
        _showLocationDialog('Location services are disabled. Using default location.');
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setDefaultCoordinates();
          _showLocationDialog('Location permission denied. Using default location.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setDefaultCoordinates();
        _showLocationDialog('Location permissions are permanently denied. Using default location.');
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _mapCenter = LatLng(position.latitude, position.longitude);
        _selectedLocation = _mapCenter;
        _selectedKoordinatX = position.longitude;
        _selectedKoordinatY = position.latitude;
        _koordinatXController.text = _selectedKoordinatX.toString();
        _koordinatYController.text = _selectedKoordinatY.toString();
      });

      // Move map to current location
      _mapController.move(_mapCenter, 16.0);

    } catch (e) {
      debugPrint('Error getting location: $e');
      _setDefaultCoordinates();
      _showLocationDialog('Unable to get current location. Using default location.');
    }
  }

  void _setDefaultCoordinates() {
    setState(() {
      _selectedKoordinatX = _mapCenter.longitude;
      _selectedKoordinatY = _mapCenter.latitude;
      _koordinatXController.text = _selectedKoordinatX.toString();
      _koordinatYController.text = _selectedKoordinatY.toString();
      _selectedLocation = _mapCenter;
    });
  }

  void _showLocationDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    _kodeAreaController.dispose();
    _namaAreaController.dispose();
    _kapasitasController.dispose();
    _deskripsiController.dispose();
    _koordinatXController.dispose();
    _koordinatYController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Area Gudang' : 'Tambah Area Gudang'),
        backgroundColor: Theme.of(context).primaryColor,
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
        actions: [
          Consumer<AreaGudangProvider>(
            builder: (context, provider, child) {
              return TextButton(
                onPressed: (provider.isCreating || provider.isUpdating) 
                    ? null 
                    : _submitForm,
                child: Text(
                  _isEditMode ? 'UPDATE' : 'SIMPAN',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<AreaGudangProvider>(
        builder: (context, provider, child) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBasicInfoSection(),
                  const SizedBox(height: 20),
                  _buildKoordinatSection(),
                  const SizedBox(height: 20),
                  _buildMapSection(),
                  const SizedBox(height: 20),
                  _buildKapasitasSection(),
                  const SizedBox(height: 20),
                  _buildDeskripsiSection(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Dasar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Kode Area
            TextFormField(
              controller: _kodeAreaController,
              decoration: const InputDecoration(
                labelText: 'Kode Area *',
                hintText: 'Masukkan kode area',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.qr_code),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kode area tidak boleh kosong';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Nama Area
            TextFormField(
              controller: _namaAreaController,
              decoration: const InputDecoration(
                labelText: 'Nama Area *',
                hintText: 'Masukkan nama area',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama area tidak boleh kosong';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Jenis Area
            DropdownButtonFormField<String>(
              value: _selectedJenisArea,
              decoration: const InputDecoration(
                labelText: 'Jenis Area *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(value: 'rak', child: Text('Rak Penyimpanan')),
                DropdownMenuItem(value: 'lantai', child: Text('Area Lantai')),
                DropdownMenuItem(value: 'khusus', child: Text('Area Khusus')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedJenisArea = value!;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Gudang
            DropdownButtonFormField<String>(
              value: _selectedGudangId,
              decoration: const InputDecoration(
                labelText: 'Gudang *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.warehouse),
              ),
              items: const [
                // TODO: Load from actual gudang data
                DropdownMenuItem(value: '1', child: Text('Gudang Utama')),
                DropdownMenuItem(value: '2', child: Text('Gudang Cabang')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedGudangId = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKoordinatSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Koordinat Lokasi',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pilih lokasi pada map di bawah atau masukkan koordinat manual',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _koordinatXController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Koordinat X (Longitude)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.east, color: Colors.red),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Koordinat X tidak boleh kosong';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Koordinat X harus berupa angka';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      final x = double.tryParse(value);
                      if (x != null) {
                        setState(() {
                          _selectedKoordinatX = x;
                          _selectedLocation = LatLng(_selectedKoordinatY, x);
                        });
                        _updateMapLocation();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _koordinatYController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Koordinat Y (Latitude)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.north, color: Colors.blue),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Koordinat Y tidak boleh kosong';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Koordinat Y harus berupa angka';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      final y = double.tryParse(value);
                      if (y != null) {
                        setState(() {
                          _selectedKoordinatY = y;
                          _selectedLocation = LatLng(y, _selectedKoordinatX);
                        });
                        _updateMapLocation();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.map, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Map Picker',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _getCurrentLocationAndSetDefault,
                  icon: const Icon(Icons.gps_fixed, size: 18),
                  label: const Text('GPS', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _centerMapToSelected,
                  icon: const Icon(Icons.my_location, size: 18),
                  label: const Text('Center', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap pada map untuk memilih koordinat area gudang. Gunakan tombol GPS untuk lokasi saat ini.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            
            // Map Container
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _mapCenter,
                    initialZoom: 15.0,
                    onTap: _onMapTap,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.ncs.warehouse',
                    ),
                    MarkerLayer(
                      markers: _selectedLocation != null
                          ? [
                              Marker(
                                point: _selectedLocation!,
                                child: Icon(
                                  Icons.location_pin,
                                  color: Theme.of(context).primaryColor,
                                  size: 40,
                                ),
                              ),
                            ]
                          : [],
                    ),
                  ],
                ),
              ),
            ),
            
            if (_selectedLocation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Terpilih: (${_selectedLocation!.longitude.toStringAsFixed(6)}, ${_selectedLocation!.latitude.toStringAsFixed(6)})',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontFamily: 'monospace',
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
    );
  }

  Widget _buildKapasitasSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kapasitas Area',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _kapasitasController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kapasitas Maksimal *',
                hintText: 'Masukkan kapasitas maksimal',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.inventory),
                suffixText: 'unit',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kapasitas tidak boleh kosong';
                }
                final kapasitas = int.tryParse(value);
                if (kapasitas == null || kapasitas <= 0) {
                  return 'Kapasitas harus berupa angka positif';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeskripsiSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deskripsi (Opsional)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Area',
                hintText: 'Masukkan deskripsi area gudang (opsional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(AreaGudangProvider provider) {
    final isLoading = provider.isCreating || provider.isUpdating;
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        child: isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Menyimpan...'),
                ],
              )
            : Text(
                _isEditMode ? 'UPDATE AREA GUDANG' : 'SIMPAN AREA GUDANG',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedLocation = point;
      _selectedKoordinatX = point.longitude;
      _selectedKoordinatY = point.latitude;
      _koordinatXController.text = point.longitude.toString();
      _koordinatYController.text = point.latitude.toString();
    });
  }

  void _updateMapLocation() {
    if (_selectedLocation != null) {
      _mapController.move(_selectedLocation!, _mapController.camera.zoom);
    }
  }

  void _centerMapToSelected() {
    if (_selectedLocation != null) {
      _mapController.move(_selectedLocation!, 15.0);
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      // Scroll to first error
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }

    final provider = context.read<AreaGudangProvider>();

    try {
      bool success;
      
      if (_isEditMode) {
        // Update existing area
        final request = UpdateAreaGudangRequest(
          kodeArea: _kodeAreaController.text,
          namaArea: _namaAreaController.text,
          jenisArea: _selectedJenisArea,
          gudangId: _selectedGudangId,
          koordinatX: _selectedKoordinatX,
          koordinatY: _selectedKoordinatY,
          kapasitasMaksimal: int.parse(_kapasitasController.text),
          deskripsi: _deskripsiController.text.isNotEmpty ? _deskripsiController.text : null,
        );
        
        success = await provider.updateAreaGudang(widget.areaId!, request);
        
        if (mounted) {
          if (success) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Area gudang berhasil diupdate'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal mengupdate area: ${provider.updateError}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // Create new area
        final request = CreateAreaGudangRequest(
          kodeArea: _kodeAreaController.text,
          namaArea: _namaAreaController.text,
          jenisArea: _selectedJenisArea,
          gudangId: _selectedGudangId,
          koordinatX: _selectedKoordinatX,
          koordinatY: _selectedKoordinatY,
          kapasitasMaksimal: int.parse(_kapasitasController.text),
          deskripsi: _deskripsiController.text.isNotEmpty ? _deskripsiController.text : null,
        );
        
        success = await provider.createAreaGudang(request);
        
        if (mounted) {
          if (success) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Area gudang berhasil ditambahkan'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal menambahkan area: ${provider.createError}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}