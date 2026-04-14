import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/pages/detail_transaksi_page.dart';

class RiwayatTransaksiPage extends StatefulWidget {
  const RiwayatTransaksiPage({super.key});

  @override
  State<RiwayatTransaksiPage> createState() => _RiwayatTransaksiPageState();
}

class _RiwayatTransaksiPageState extends State<RiwayatTransaksiPage> {
  List<Map<String, dynamic>> _transaksiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRiwayat();
  }

  Future<void> _fetchRiwayat() async {
    final data = await DatabaseHelper.instance.getTransaksiWithUser();
    setState(() {
      _transaksiList = data;
      _isLoading = false;
    });
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            onPressed: _fetchRiwayat,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transaksiList.isEmpty
              ? const Center(child: Text('Belum ada transaksi'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _transaksiList.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final trx = _transaksiList[index];
                    final isBatal = trx['status'] == 'BATAL';

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      color: isBatal ? Colors.red[50] : Colors.white,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        title: Row(
                          children: [
                            Text(
                              trx['nomor_transaksi'] ?? '',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration:
                                    isBatal ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            if (isBatal)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'BATAL',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(_formatDate(trx['tgl_transaksi'])),
                            Text('Kasir: ${trx['nama_user']}'),
                            const SizedBox(height: 4),
                            Text(
                              _formatCurrency(trx['total_harga']),
                              style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.chevron_right, color: Colors.blue),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailTransaksiPage(transaksi: trx),
                              ),
                            );
                            if (result == true) _fetchRiwayat();
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
