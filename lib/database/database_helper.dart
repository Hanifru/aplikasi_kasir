import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('kasir.db');
    await _ensureAdminUser(_database!);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Tabel Profil Toko
    await db.execute('''
    CREATE TABLE TOKO (
        id_toko INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_toko TEXT,
        alamat TEXT,
        telepon TEXT,
        slogan TEXT,
        logo TEXT,
        tiktok TEXT,
        instagram TEXT,
        facebook TEXT,
        web TEXT,
        telegram_token TEXT,
        telegram_chat_id TEXT
    )
    ''');

    // Tabel Pengguna
    await db.execute('''
    CREATE TABLE USER (
        id_user INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_user TEXT,
        username TEXT UNIQUE,
        password TEXT,
        role TEXT
    )
    ''');

    // Akun Admin Default (admin / admin123)
    await db.insert('USER', {
      'nama_user': 'Administrator',
      'username': 'admin',
      'password': 'admin123',
      'role': 'Admin'
    });

    // Tabel Master Barang
    await db.execute('''
    CREATE TABLE BARANG (
        id_barang INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_barcode TEXT,
        nama_barang TEXT,
        harga_beli INTEGER,
        harga_jual INTEGER,
        stok INTEGER,
        foto TEXT,
        kategori TEXT
    )
    ''');

    // Tabel Header Transaksi
    await db.execute('''
    CREATE TABLE TRANSAKSI (
        id_transaksi INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_transaksi TEXT,
        id_toko INTEGER,
        id_kasir INTEGER,
        tgl_transaksi TEXT,
        total_harga INTEGER,
        bayar INTEGER,
        kembalian INTEGER,
        status TEXT DEFAULT 'SUKSES',
        FOREIGN KEY (id_toko) REFERENCES TOKO (id_toko),
        FOREIGN KEY (id_kasir) REFERENCES USER (id_user)
    )
    ''');

    // Tabel Detail Item Transaksi
    await db.execute('''
    CREATE TABLE DETAIL_TRANSAKSI (
        id_detail INTEGER PRIMARY KEY AUTOINCREMENT,
        id_transaksi INTEGER,
        id_barang INTEGER,
        jumlah INTEGER,
        harga_at_time INTEGER,
        subtotal INTEGER,
        FOREIGN KEY (id_transaksi) REFERENCES TRANSAKSI (id_transaksi),
        FOREIGN KEY (id_barang) REFERENCES BARANG (id_barang)
    )
    ''');
  }

  Future<void> _ensureAdminUser(Database db) async {
    final List<Map<String, dynamic>> maps = await db.query(
      'USER',
      where: 'username = ?',
      whereArgs: ['admin'],
    );

    if (maps.isEmpty) {
      await db.insert('USER', {
        'nama_user': 'Administrator',
        'username': 'admin',
        'password': 'admin123',
        'role': 'Admin',
      });
    }
  }

  // --- Operasi CRUD Dasar ---

  // Create
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert(table, data);
  }

  // Read All
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await instance.database;
    return await db.query(table);
  }

  // Update
  Future<int> update(String table, String idColumn, int idValue, Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.update(
      table,
      data,
      where: '$idColumn = ?',
      whereArgs: [idValue],
    );
  }

  // Delete
  Future<int> delete(String table, String idColumn, int idValue) async {
    final db = await instance.database;
    return await db.delete(
      table,
      where: '$idColumn = ?',
      whereArgs: [idValue],
    );
  }

  // --- Transaksi Logic ---

  Future<void> saveTransaksi(Map<String, dynamic> transaksiData, List<Map<String, dynamic>> detailsData) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. Insert Transaksi
      int idTransaksi = await txn.insert('TRANSAKSI', transaksiData);

      // 2. Insert Detail Transaksi & Update Stok
      for (var detail in detailsData) {
        detail['id_transaksi'] = idTransaksi;
        await txn.insert('DETAIL_TRANSAKSI', detail);

        // Update Stok
        await txn.execute('''
          UPDATE BARANG 
          SET stok = stok - ? 
          WHERE id_barang = ?
        ''', [detail['jumlah'], detail['id_barang']]);
      }
    });
  }

  // --- Riwayat & Detail Transaksi Logic ---

  Future<List<Map<String, dynamic>>> getTransaksiWithUser() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT T.*, U.nama_user 
      FROM TRANSAKSI T 
      INNER JOIN USER U ON T.id_kasir = U.id_user 
      ORDER BY T.id_transaksi DESC
    ''');
  }

  // --- Auth Logic ---

  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final db = await instance.database;
    final results = await db.query(
      'USER',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getDetailTransaksi(int idTransaksi) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT D.*, B.nama_barang 
      FROM DETAIL_TRANSAKSI D 
      INNER JOIN BARANG B ON D.id_barang = B.id_barang 
      WHERE D.id_transaksi = ?
    ''', [idTransaksi]);
  }

  Future<void> cancelTransaksi(int idTransaksi) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. Update Status Transaksi
      await txn.update(
        'TRANSAKSI',
        {'status': 'BATAL'},
        where: 'id_transaksi = ?',
        whereArgs: [idTransaksi],
      );

      // 2. Ambil Detail Transaksi untuk Kembalikan Stok
      final details = await txn.query(
        'DETAIL_TRANSAKSI',
        where: 'id_transaksi = ?',
        whereArgs: [idTransaksi],
      );

      // 3. Kembalikan Stok Barang
      for (var d in details) {
        int idBarang = d['id_barang'] as int;
        int jumlah = d['jumlah'] as int;

        await txn.execute('''
          UPDATE BARANG 
          SET stok = stok + ? 
          WHERE id_barang = ?
        ''', [jumlah, idBarang]);
      }
    });
  }

  // --- Laporan Logic ---

  Future<Map<String, dynamic>> getReportSummary(String start, String end) async {
    final db = await instance.database;
    
    // Omset & Total Trx
    final trxData = await db.rawQuery('''
      SELECT SUM(total_harga) as omset, COUNT(id_transaksi) as total_trx
      FROM TRANSAKSI 
      WHERE status = 'SUKSES' AND (tgl_transaksi BETWEEN ? AND ?)
    ''', [start, end]);

    // Modal (Cost)
    final modalData = await db.rawQuery('''
      SELECT SUM(D.jumlah * B.harga_beli) as total_modal
      FROM DETAIL_TRANSAKSI D
      JOIN BARANG B ON D.id_barang = B.id_barang
      JOIN TRANSAKSI T ON D.id_transaksi = T.id_transaksi
      WHERE T.status = 'SUKSES' AND (T.tgl_transaksi BETWEEN ? AND ?)
    ''', [start, end]);

    int omset = (trxData.first['omset'] as num?)?.toInt() ?? 0;
    int totalTrx = (trxData.first['total_trx'] as num?)?.toInt() ?? 0;
    int modal = (modalData.first['total_modal'] as num?)?.toInt() ?? 0;
    int profit = omset - modal;

    return {
      'omset': omset,
      'total_trx': totalTrx,
      'modal': modal,
      'profit': profit,
    };
  }

  Future<List<Map<String, dynamic>>> getCategoryStats(String start, String end) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT B.kategori, SUM(D.subtotal) as total_omset
      FROM DETAIL_TRANSAKSI D
      JOIN BARANG B ON D.id_barang = B.id_barang
      JOIN TRANSAKSI T ON D.id_transaksi = T.id_transaksi
      WHERE T.status = 'SUKSES' AND (T.tgl_transaksi BETWEEN ? AND ?)
      GROUP BY B.kategori
      ORDER BY total_omset DESC
    ''', [start, end]);
  }

  Future<List<Map<String, dynamic>>> getTopSellingItems(String start, String end) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT B.nama_barang, SUM(D.jumlah) as total_qty
      FROM DETAIL_TRANSAKSI D
      JOIN BARANG B ON D.id_barang = B.id_barang
      JOIN TRANSAKSI T ON D.id_transaksi = T.id_transaksi
      WHERE T.status = 'SUKSES' AND (T.tgl_transaksi BETWEEN ? AND ?)
      GROUP BY B.id_barang
      ORDER BY total_qty DESC
      LIMIT 10
    ''', [start, end]);
  }

  // Close Database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
