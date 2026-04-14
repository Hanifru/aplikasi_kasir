import 'package:flutter/material.dart';
import 'package:aplikasi_kasir/pages/barang_page.dart';
import 'package:aplikasi_kasir/pages/transaksi_page.dart';
import 'package:aplikasi_kasir/pages/riwayat_transaksi_page.dart';
import 'package:aplikasi_kasir/pages/user_page.dart';
import 'package:aplikasi_kasir/pages/pengaturan_toko_page.dart';
import 'package:aplikasi_kasir/pages/laporan_page.dart';
import 'package:aplikasi_kasir/pages/login_page.dart';
import 'package:aplikasi_kasir/utils/session_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _userName = 'Admin';

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final userData = await SessionManager.getUserData();
    setState(() {
      _userName = userData['name'] ?? 'Admin';
    });
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('YA'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SessionManager.logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildMenuGrid(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.store,
              color: Colors.deepPurple,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Toko Saya',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3436),
                ),
              ),
              Text(
                'Selamat Pagi, $_userName',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF636E72),
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    final List<Map<String, dynamic>> menus = [
      {
        'title': 'Data Barang',
        'icon': Icons.inventory_2_outlined,
        'color': const Color(0xFF0984E3),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BarangPage()),
        ),
      },
      {
        'title': 'Kasir',
        'icon': Icons.point_of_sale_outlined,
        'color': const Color(0xFF00B894),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TransaksiPage()),
        ),
      },
      {
        'title': 'Data User',
        'icon': Icons.group_outlined,
        'color': const Color(0xFFE17055),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const UserPage()),
        ),
      },
      {
        'title': 'Riwayat',
        'icon': Icons.receipt_long_outlined,
        'color': const Color(0xFF6C5CE7),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RiwayatTransaksiPage()),
        ),
      },
      {
        'title': 'Pengaturan',
        'icon': Icons.settings_outlined,
        'color': const Color(0xFF636E72),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PengaturanTokoPage()),
        ),
      },
      {
        'title': 'Laporan',
        'icon': Icons.analytics_outlined,
        'color': const Color(0xFFD63031),
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LaporanPage()),
        ),
      },
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 1.1,
      ),
      itemCount: menus.length,
      itemBuilder: (context, index) {
        final menu = menus[index];
        return _buildMenuCard(context, menu);
      },
    );
  }

  Widget _buildMenuCard(BuildContext context, Map<String, dynamic> menu) {
    return InkWell(
      onTap: menu['onTap'],
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: menu['color'].withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: menu['color'].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                menu['icon'],
                color: menu['color'],
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              menu['title'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3436),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
