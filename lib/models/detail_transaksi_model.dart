class DetailTransaksiModel {
  final int? idDetail;
  final int? idTransaksi;
  final int? idBarang;
  final int? jumlah;
  final int? hargaAtTime;
  final int? subtotal;

  DetailTransaksiModel({
    this.idDetail,
    this.idTransaksi,
    this.idBarang,
    this.jumlah,
    this.hargaAtTime,
    this.subtotal,
  });

  factory DetailTransaksiModel.fromMap(Map<String, dynamic> map) {
    return DetailTransaksiModel(
      idDetail: map['id_detail'],
      idTransaksi: map['id_transaksi'],
      idBarang: map['id_barang'],
      jumlah: map['jumlah'],
      hargaAtTime: map['harga_at_time'],
      subtotal: map['subtotal'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_detail': idDetail,
      'id_transaksi': idTransaksi,
      'id_barang': idBarang,
      'jumlah': jumlah,
      'harga_at_time': hargaAtTime,
      'subtotal': subtotal,
    };
  }
}
