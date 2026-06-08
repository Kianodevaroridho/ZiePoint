class CatatanSiswa {
  final int? id;
  final int idSiswa;
  final int idGuru;
  final int idJenis;
  final String? keterangan;
  final String? fotoBukti;
  final String? tanggal;
  // Joined fields
  final String? namaJenis;
  final String? deskripsi;
  final String? tipe;
  final int? poin;
  final String? fotoJenis;
  final String? namaGuru;
  final String? namaSiswa;
  final String? kelas;
  final String? nis;

  CatatanSiswa({
    this.id,
    required this.idSiswa,
    required this.idGuru,
    required this.idJenis,
    this.keterangan,
    this.fotoBukti,
    this.tanggal,
    this.namaJenis,
    this.deskripsi,
    this.tipe,
    this.poin,
    this.fotoJenis,
    this.namaGuru,
    this.namaSiswa,
    this.kelas,
    this.nis,
  });

  factory CatatanSiswa.fromJson(Map<String, dynamic> json) {
    return CatatanSiswa(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      idSiswa: json['id_siswa'] != null ? int.tryParse(json['id_siswa'].toString()) ?? 0 : 0,
      idGuru: json['id_guru'] != null ? int.tryParse(json['id_guru'].toString()) ?? 0 : 0,
      idJenis: json['id_jenis'] != null ? int.tryParse(json['id_jenis'].toString()) ?? 0 : 0,
      keterangan: json['keterangan']?.toString(),
      fotoBukti: json['foto_bukti']?.toString(),
      tanggal: json['tanggal']?.toString(),
      namaJenis: json['nama_jenis']?.toString(),
      deskripsi: json['deskripsi']?.toString(),
      tipe: json['tipe']?.toString(),
      poin: json['poin'] != null ? int.tryParse(json['poin'].toString()) : null,
      fotoJenis: json['foto_jenis']?.toString(),
      namaGuru: json['nama_guru']?.toString(),
      namaSiswa: json['nama_siswa']?.toString(),
      kelas: json['kelas']?.toString(),
      nis: json['nis']?.toString(),
    );
  }
}
