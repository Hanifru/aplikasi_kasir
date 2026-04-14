import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/models/barang_model.dart';
import 'dart:io';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  final _searchController = TextEditingController();
  List<BarangModel> _barangList = [];
  List<BarangModel> _filteredList = [];
  final Map<int, int> _cart = {}; // Map id_barang -> quantity
  final Map<int, BarangModel> _cartItems = {}; // Map id_barang -> model for display

  @override
  void initState() {
    super.initState();
    _fetchBarang();
  }

  Future<void> _fetchBarang() async {
    final data = await DatabaseHelper.instance.queryAll('BARANG');
    setState(() {
      _barangList = data.map((e) => BarangModel.fromMap(e)).toList();
      _filteredList = _barangList;
    });
  }

  void _filter(String query) {
    setState(() {
      _filteredList = _barangList
          .where((item) =>
              item.namaBarang!.toLowerCase().contains(query.toLowerCase()) ||
              item.kodeBarcode!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _addToCart(BarangModel item) {
    setState(() {
      final id = item.idBarang!;
      if (_cart.containsKey(id)) {
        _cart[id] = _cart[id]! + 1;
      } else {
        _cart[id] = 1;
        _cartItems[id] = item;
      }
    });
  }

  int get _totalItems => _cart.values.fold(0, (sum, q) => sum + q);
  int get _totalBayar => _cart.entries.fold(0, (sum, entry) {
        final item = _cartItems[entry.key];
        return sum + ((item?.hargaJual ?? 0) * entry.value);
      });

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  void _showCartDetails() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                children: [
                  const Text('Detail Keranjang',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _cart.length,
                      itemBuilder: (context, index) {
                        final id = _cart.keys.elementAt(index);
                        final item = _cartItems[id]!;
                        final qty = _cart[id]!;

                        return ListTile(
                          title: Text(item.namaBarang ?? ''),
                          subtitle: Text(
                              '${_formatCurrency(item.hargaJual!)} x $qty'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () {
                                  setModalState(() {
                                    setState(() {
                                      if (_cart[id]! > 1) {
                                        _cart[id] = _cart[id]! - 1;
                                      } else {
                                        _cart.remove(id);
                                        _cartItems.remove(id);
                                      }
                                    });
                                  });
                                  if (_cart.isEmpty) Navigator.pop(context);
                                },
                              ),
                              Text('$qty'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () {
                                  setModalState(() {
                                    setState(() {
                                      _cart[id] = _cart[id]! + 1;
                                    });
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(_formatCurrency(_totalBayar),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                        _showPaymentDialog();
                      },
                      child: const Text('Bayar'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPaymentDialog() {
    final bayarController =
        TextEditingController(text: _totalBayar.toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pembayaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total Tagihan: ${_formatCurrency(_totalBayar)}'),
              const SizedBox(height: 16),
              TextField(
                controller: bayarController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal Bayar',
                  border: OutlineInputBorder(),
                  prefixText: 'Rp ',
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final bayar = int.tryParse(bayarController.text) ?? 0;
                if (bayar < _totalBayar) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Uang bayar kurang!')),
                  );
                  return;
                }
                await _saveTransaksi(bayar);
                if (context.mounted) {
                  Navigator.pop(context);
                  _successDialog(bayar - _totalBayar);
                }
              },
              child: const Text('Konfirmasi'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveTransaksi(int bayar) async {
    final now = DateTime.now();
    final nomorTrx = 'TRX-${DateFormat('yyyyMMdd-HHmmss').format(now)}';
    final total = _totalBayar;
    final kembalian = bayar - total;

    final transaksiData = {
      'nomor_transaksi': nomorTrx,
      'tgl_transaksi': now.toIso8601String(),
      'total_harga': total,
      'bayar': bayar,
      'kembalian': kembalian,
      'id_toko': 1, // Assume default toko id
      'id_kasir': 1, // Assume default user id
      'status': 'SUKSES',
    };

    final List<Map<String, dynamic>> detailsData = _cart.entries.map((e) {
      final item = _cartItems[e.key]!;
      return {
        'id_barang': e.key,
        'jumlah': e.value,
        'harga_at_time': item.hargaJual,
        'subtotal': item.hargaJual! * e.value,
      };
    }).toList();

    await DatabaseHelper.instance.saveTransaksi(transaksiData, detailsData);

    setState(() {
      _cart.clear();
      _cartItems.clear();
    });
    _fetchBarang(); // Refresh stock
  }

  void _successDialog(int kembalian) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Transaksi Berhasil!',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Kembalian: ${_formatCurrency(kembalian)}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'Cari barang (nama/barcode)...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _filteredList.length,
              itemBuilder: (context, index) {
                final item = _filteredList[index];
                final inCart = _cart[item.idBarang] ?? 0;

                return GestureDetector(
                  onTap: () => _addToCart(item),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(10)),
                                  color: Color(0xFFF1F2F6),
                                ),
                                child: item.foto != null
                                    ? ClipRRect(
                                        borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(10)),
                                        child: Image.file(File(item.foto!),
                                            fit: BoxFit.cover),
                                      )
                                    : const Icon(Icons.image_not_supported_outlined,
                                        size: 50, color: Colors.grey),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.namaBarang ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  Text(item.kodeBarcode ?? '',
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.grey)),
                                  const SizedBox(height: 4),
                                  Text(_formatCurrency(item.hargaJual ?? 0),
                                      style: const TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  Text('Stok: ${item.stok}',
                                      style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (inCart > 0)
                          Positioned(
                            top: 5,
                            right: 5,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$inCart',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_cart.isNotEmpty)
            GestureDetector(
              onTap: _showCartDetails,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withAlpha(128),
                        blurRadius: 5,
                        spreadRadius: 2)
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$_totalItems Item',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        Text(_formatCurrency(_totalBayar),
                            style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                      ],
                    ),
                    const Row(
                      children: [
                        Text('Lihat Keranjang'),
                        Icon(Icons.keyboard_arrow_up),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
