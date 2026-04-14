import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/models/barang_model.dart';
import 'package:aplikasi_kasir/pages/upsert_barang_page.dart';
import 'package:aplikasi_kasir/widgets/image_viewer_widget.dart';

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final _searchController = TextEditingController();
  List<BarangModel> _barangList = [];
  List<BarangModel> _filteredList = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final data = await DatabaseHelper.instance.queryAll('BARANG');
    setState(() {
      _barangList = data.map((map) => BarangModel.fromMap(map)).toList();
      _filteredList = _barangList;
      _searchController.clear();
    });
  }

  void _search(String query) {
    setState(() {
      _filteredList = _barangList
          .where((item) =>
              item.namaBarang!.toLowerCase().contains(query.toLowerCase()) ||
              item.kodeBarcode!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  int get _totalJenis => _barangList.length;
  int get _totalStok => _barangList.fold(0, (sum, item) => sum + (item.stok ?? 0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Barang'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStats(),
          Expanded(
            child: _filteredList.isEmpty
                ? const Center(child: Text('Gak ada barang nih'))
                : _buildGrid(),
          ),
          _buildSearch(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const UpsertBarangPage()),
          );
          if (result == true) _refresh();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStats() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.blue[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('Total Jenis', '$_totalJenis'),
          _statItem('Total Stok', '$_totalStok'),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
      ],
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _filteredList.length,
      itemBuilder: (context, index) {
        final item = _filteredList[index];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (item.foto != null) {
                      showImageViewer(context, item.foto!);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                      color: Color(0xFFF1F2F6),
                    ),
                    child: item.foto != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                            child: Image.file(File(item.foto!), fit: BoxFit.cover),
                          )
                        : const Icon(Icons.image_not_supported_outlined, size: 50, color: Colors.grey),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.namaBarang ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(item.kodeBarcode ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(item.hargaJual), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Stok: ${item.stok}', style: const TextStyle(fontSize: 12)),
                        IconButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => UpsertBarangPage(barang: item)),
                            );
                            if (result == true) _refresh();
                          },
                          icon: const Icon(Icons.edit, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearch() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari barang (nama/barcode)...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
        onChanged: _search,
      ),
    );
  }
}
