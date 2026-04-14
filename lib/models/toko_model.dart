class TokoModel {
  final int? idToko;
  final String? namaToko;
  final String? alamat;
  final String? telepon;
  final String? slogan;
  final String? logo;
  final String? tiktok;
  final String? instagram;
  final String? facebook;
  final String? web;
  final String? telegramToken;
  final String? telegramChatId;

  TokoModel({
    this.idToko,
    this.namaToko,
    this.alamat,
    this.telepon,
    this.slogan,
    this.logo,
    this.tiktok,
    this.instagram,
    this.facebook,
    this.web,
    this.telegramToken,
    this.telegramChatId,
  });

  factory TokoModel.fromMap(Map<String, dynamic> map) {
    return TokoModel(
      idToko: map['id_toko'],
      namaToko: map['nama_toko'],
      alamat: map['alamat'],
      telepon: map['telepon'],
      slogan: map['slogan'],
      logo: map['logo'],
      tiktok: map['tiktok'],
      instagram: map['instagram'],
      facebook: map['facebook'],
      web: map['web'],
      telegramToken: map['telegram_token'],
      telegramChatId: map['telegram_chat_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_toko': idToko,
      'nama_toko': namaToko,
      'alamat': alamat,
      'telepon': telepon,
      'slogan': slogan,
      'logo': logo,
      'tiktok': tiktok,
      'instagram': instagram,
      'facebook': facebook,
      'web': web,
      'telegram_token': telegramToken,
      'telegram_chat_id': telegramChatId,
    };
  }
}
