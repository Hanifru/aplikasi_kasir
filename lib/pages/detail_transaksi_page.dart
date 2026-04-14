import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';

class DetailTransaksiPage extends StatefulWidget {
  final Map<String, dynamic> transaksi;

  const DetailTransaksiPage({super.key, required this.transaksi});

  @override
  State<DetailTransaksiPage> createState() => _DetailTransaksiPageState();
}

class _DetailTransaksiPageState extends State<DetailTransaksiPage> {
  List<Map<String, dynamic>> _details = [];
  bool _isLoading = true;
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.transaksi['status'] ?? 'SUKSES';
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final data = await DatabaseHelper.instance
        .getDetailTransaksi(widget.transaksi['id_transaksi']);
    setState(() {
      _details = data;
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
    return DateFormat('dd MMMM yyyy, HH:mm').format(date);
  }

  Future<void> _handleBatal() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pembatalan'),
        content: const Text(
            'Apakah Anda yakin ingin membatalkan transaksi ini? Stok akan dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('TIDAK'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('YAKIN'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance
          .cancelTransaksi(widget.transaksi['id_transaksi']);
      setState(() {
        _status = 'BATAL';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi Berhasil Dibatalkan')),
        );
        Navigator.pop(context, true); // Return to list and refresh
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final trx = widget.transaksi;
    final isBatal = _status == 'BATAL';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        backgroundColor: isBatal ? Colors.red[50] : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummarySection(trx, isBatal),
                        const SizedBox(height: 24),
                        const Text(
                          'DAFTAR ITEM',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const Divider(),
                        _buildItemsList(),
                      ],
                    ),
                  ),
                ),
                if (!isBatal)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: _handleBatal,
                      icon: const Icon(Icons.cancel),
                      label: const Text('BATAL TRANSAKSI'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildSummarySection(Map<String, dynamic> trx, bool isBatal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isBatal ? Colors.red[50] : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isBatal ? Colors.red : Colors.blue, width: 0.5),
      ),
      child: Column(
        children: [
          _summaryRow('ID Transaksi', trx['nomor_transaksi'] ?? '-'),
          _summaryRow('Tanggal', _formatDate(trx['tgl_transaksi'])),
          _summaryRow('Kasir', trx['nama_user'] ?? '-'),
          const Divider(),
          _summaryRow('Total Harga', _formatCurrency(trx['total_harga']),
              bold: true),
          _summaryRow('Bayar', _formatCurrency(trx['bayar'])),
          _summaryRow('Kembalian', _formatCurrency(trx['kembalian']), color: Colors.green),
          _summaryRow('Status', isBatal ? 'DIBATALKAN' : 'SUKSES',
              color: isBatal ? Colors.red : Colors.blue, bold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _details.length,
      itemBuilder: (context, index) {
        final d = _details[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(d['nama_barang'] ?? ''),
          subtitle: Text('${d['jumlah']} x ${_formatCurrency(d['harga_at_time'])}'),
          trailing: Text(
            _formatCurrency(d['subtotal']),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
