import 'package:flutter/material.dart';

class BarangScreen extends StatelessWidget {
  const BarangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Kelola Barang',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari barang...',
                    border: InputBorder.none,
                    icon: Icon(
                      Icons.search,
                      color: Colors.grey[400],
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        // TODO: Show filter options
                      },
                      icon: Icon(
                        Icons.filter_list,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Category Filter
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryChip('Semua', true),
                    _buildCategoryChip('Elektronik', false),
                    _buildCategoryChip('Furniture', false),
                    _buildCategoryChip('Buku', false),
                    _buildCategoryChip('Alat Tulis', false),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Items List
              Expanded(
                child: ListView(
                  children: [
                    _buildItemCard(
                      name: 'Laptop Dell Inspiron',
                      code: 'LT001234',
                      category: 'Elektronik',
                      location: 'Area A-12',
                      quantity: 5,
                      status: 'Tersedia',
                      statusColor: Colors.green,
                    ),
                    _buildItemCard(
                      name: 'Mouse Wireless Logitech',
                      code: 'MS005678',
                      category: 'Elektronik',
                      location: 'Area B-08',
                      quantity: 12,
                      status: 'Tersedia',
                      statusColor: Colors.green,
                    ),
                    _buildItemCard(
                      name: 'Meja Kantor Kayu',
                      code: 'FK002468',
                      category: 'Furniture',
                      location: 'Area C-05',
                      quantity: 3,
                      status: 'Terbatas',
                      statusColor: Colors.orange,
                    ),
                    _buildItemCard(
                      name: 'Buku Panduan Flutter',
                      code: 'BK001357',
                      category: 'Buku',
                      location: 'Area D-12',
                      quantity: 25,
                      status: 'Tersedia',
                      statusColor: Colors.green,
                    ),
                    _buildItemCard(
                      name: 'Printer Canon',
                      code: 'PR003691',
                      category: 'Elektronik',
                      location: 'Area A-15',
                      quantity: 0,
                      status: 'Habis',
                      statusColor: Colors.red,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add new item
          _showAddItemDialog(context);
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          // TODO: Filter by category
        },
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFF2E3B82).withOpacity(0.1),
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF2E3B82) : Colors.grey[600],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
        side: BorderSide(
          color: isSelected ? const Color(0xFF2E3B82) : Colors.grey[300]!,
        ),
      ),
    );
  }

  Widget _buildItemCard({
    required String name,
    required String code,
    required String category,
    required String location,
    required int quantity,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      code,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              _buildInfoItem(Icons.category, category),
              const SizedBox(width: 16),
              _buildInfoItem(Icons.location_on, location),
              const SizedBox(width: 16),
              _buildInfoItem(Icons.inventory, 'Qty: $quantity'),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: View item details
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Detail',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Edit item
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E3B82),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Colors.grey[500],
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Barang'),
        content: const Text('Fitur tambah barang akan diimplementasikan dengan form lengkap.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}