class BarangModel {
  final int? idBarang;
  final String? kodeBarcode;
  final String? namaBarang;
  final int? hargaBeli;
  final int? hargaJual;
  final int? stok;
  final String? foto;
  final String? kategori;

  BarangModel({
    this.idBarang,
    this.kodeBarcode,
    this.namaBarang,
    this.hargaBeli,
    this.hargaJual,
    this.stok,
    this.foto,
    this.kategori,
  });

  factory BarangModel.fromMap(Map<String, dynamic> map) {
    return BarangModel(
      idBarang: map['id_barang'],
      kodeBarcode: map['kode_barcode'],
      namaBarang: map['nama_barang'],
      hargaBeli: map['harga_beli'],
      hargaJual: map['harga_jual'],
      stok: map['stok'],
      foto: map['foto'],
      kategori: map['kategori'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_barang': idBarang,
      'kode_barcode': kodeBarcode,
      'nama_barang': namaBarang,
      'harga_beli': hargaBeli,
      'harga_jual': hargaJual,
      'stok': stok,
      'foto': foto,
      'kategori': kategori,
    };
  }
}
