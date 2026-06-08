class JenisCatatan {
  final int idJenis;
  final String nama;
  final String deskripsi;
  final String tipe;
  final int poin;
  final String? foto;

  JenisCatatan({
    required this.idJenis,
    required this.nama,
    required this.deskripsi,
    required this.tipe,
    required this.poin,
    this.foto,
  });

  factory JenisCatatan.fromJson(Map<String, dynamic> json) {
    return JenisCatatan(
      idJenis: json['id_jenis'] ?? 0,
      nama: json['nama'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      tipe: json['tipe'] ?? '',
      poin: json['poin'] ?? 0,
      foto: json['foto'],
    );
  }
}
