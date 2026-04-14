import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  String _filterType = 'Harian'; // Harian, Bulanan, Custom

  Map<String, dynamic> _summary = {
    'omset': 0,
    'total_trx': 0,
    'modal': 0,
    'profit': 0,
  };
  List<Map<String, dynamic>> _categoryStats = [];
  List<Map<String, dynamic>> _topSellers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _setFilter('Harian');
  }

  void _setFilter(String type) {
    setState(() {
      _filterType = type;
      final now = DateTime.now();
      if (type == 'Harian') {
        _startDate = DateTime(now.year, now.month, now.day);
        _endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
      } else if (type == 'Bulanan') {
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      }
    });
    _fetchData();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _filterType = 'Custom';
        _startDate = picked.start;
        _endDate = DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
      });
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final startStr = _startDate.toIso8601String();
    final endStr = _endDate.toIso8601String();

    final summary = await DatabaseHelper.instance.getReportSummary(startStr, endStr);
    final categories = await DatabaseHelper.instance.getCategoryStats(startStr, endStr);
    final sellers = await DatabaseHelper.instance.getTopSellingItems(startStr, endStr);

    setState(() {
      _summary = summary;
      _categoryStats = categories;
      _topSellers = sellers;
      _isLoading = false;
    });
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchData,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSummaryGrid(),
                          const SizedBox(height: 24),
                          _buildSectionTitle('Penjualan per Kategori'),
                          _buildCategoryStats(),
                          const SizedBox(height: 24),
                          _buildSectionTitle('Barang Paling Laris'),
                          _buildTopSellers(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _filterButton('Harian'),
          _filterButton('Bulanan'),
          _filterButton('Custom', isCustom: true),
        ],
      ),
    );
  }

  Widget _filterButton(String label, {bool isCustom = false}) {
    final isSelected = _filterType == label;
    return GestureDetector(
      onTap: isCustom ? _pickDateRange : () => _setFilter(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _statCard('Total Omset', _formatCurrency(_summary['omset']), Colors.blue, Icons.payments),
        _statCard('Total Profit', _formatCurrency(_summary['profit']), Colors.green, Icons.trending_up),
        _statCard('Total Transaksi', '${_summary['total_trx']}', Colors.orange, Icons.shopping_bag),
        _statCard('Total Modal', _formatCurrency(_summary['modal']), Colors.red, Icons.inventory),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCategoryStats() {
    if (_categoryStats.isEmpty) {
      return _emptyState('Belum ada data kategori');
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: _categoryStats.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item['kategori'] ?? 'Tanpa Kategori'),
                Text(_formatCurrency(item['total_omset']), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopSellers() {
    if (_topSellers.isEmpty) {
      return _emptyState('Belum ada data barang');
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: _topSellers.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.blue[100],
                  child: Text('${index + 1}', style: const TextStyle(fontSize: 10, color: Colors.blue)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(item['nama_barang'] ?? '')),
                Text('${item['total_qty']} Terjual', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _emptyState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Center(child: Text(msg, style: const TextStyle(color: Colors.grey))),
    );
  }
}
