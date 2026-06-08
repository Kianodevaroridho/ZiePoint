import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/siswa.dart';
import '../models/jenis_catatan.dart';
import '../models/catatan_siswa.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.18.20:3000';

  // GET - Ambil semua data siswa
  static Future<List<Siswa>> getSiswa() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/siswa'));
      debugPrint('GET /siswa -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((item) => Siswa.fromJson(item)).toList();
      } else {
        throw Exception('Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getSiswa: $e');
      throw Exception('Gagal mengambil data: $e');
    }
  }

  // POST - Tambah data siswa baru
  static Future<String?> tambahSiswa(Siswa siswa) async {
    try {
      final body = json.encode(siswa.toJson());
      debugPrint('POST /siswa -> body: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/siswa'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      debugPrint('POST /siswa -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // null = sukses, tidak ada error
      } else {
        return 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Error tambah siswa: $e');
      return 'Koneksi gagal: $e';
    }
  }

  // PUT - Update data siswa
  static Future<String?> updateSiswa(int id, Siswa siswa) async {
    try {
      final body = json.encode(siswa.toJson());
      debugPrint('PUT /siswa/$id -> body: $body');

      final response = await http.put(
        Uri.parse('$baseUrl/siswa/$id'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      debugPrint('PUT /siswa/$id -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        return null;
      } else {
        return 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Error update siswa: $e');
      return 'Koneksi gagal: $e';
    }
  }

  // DELETE - Hapus data siswa
  static Future<String?> hapusSiswa(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/siswa/$id'),
      );

      debugPrint('DELETE /siswa/$id -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        return null;
      } else {
        return 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Error hapus siswa: $e');
      return 'Koneksi gagal: $e';
    }
  }

  // GET - Ambil data jenis catatan berdasarkan tipe
  static Future<List<JenisCatatan>> getJenisCatatan(String tipe) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/jenis_catatan/$tipe'));
      debugPrint('GET /jenis_catatan/$tipe -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((item) => JenisCatatan.fromJson(item)).toList();
      } else {
        throw Exception('Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getJenisCatatan: $e');
      throw Exception('Gagal mengambil data: $e');
    }
  }

  // POST - Login Siswa
  static Future<Map<String, dynamic>> login(String nis, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nis': nis, 'password': password}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'NIS atau Password salah'};
      }
    } catch (e) {
      debugPrint('Error login: $e');
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // POST - Login Guru
  static Future<Map<String, dynamic>> loginGuru(String nip, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login_guru'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nip': nip, 'password': password}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'NIP atau Password salah'};
      }
    } catch (e) {
      debugPrint('Error login guru: $e');
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // =============================================
  // CATATAN SISWA API
  // =============================================

  // POST - Guru menambahkan catatan (prestasi/pelanggaran) ke siswa
  static Future<Map<String, dynamic>> tambahCatatan({
    required int idSiswa,
    required int idGuru,
    required int idJenis,
    String? keterangan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/catatan_siswa'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id_siswa': idSiswa.toString(),
          'id_guru': idGuru.toString(),
          'id_jenis': idJenis.toString(),
          'keterangan': keterangan ?? '',
        }),
      );

      debugPrint('POST /catatan_siswa -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint('Error tambah catatan: $e');
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // GET - Riwayat catatan per siswa
  static Future<List<CatatanSiswa>> getCatatanSiswa(int idSiswa) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/catatan_siswa/$idSiswa'));
      debugPrint('GET /catatan_siswa/$idSiswa -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((item) => CatatanSiswa.fromJson(item)).toList();
      } else {
        throw Exception('Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getCatatanSiswa: $e');
      throw Exception('Gagal mengambil data: $e');
    }
  }

  // GET - Ringkasan total poin siswa
  static Future<Map<String, dynamic>> getRingkasanPoin(int idSiswa) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/catatan_siswa/$idSiswa/ringkasan'));
      debugPrint('GET /catatan_siswa/$idSiswa/ringkasan -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'total_prestasi': 0, 'total_pelanggaran': 0, 'jumlah_prestasi': 0, 'jumlah_pelanggaran': 0};
      }
    } catch (e) {
      debugPrint('Error getRingkasanPoin: $e');
      return {'total_prestasi': 0, 'total_pelanggaran': 0, 'jumlah_prestasi': 0, 'jumlah_pelanggaran': 0};
    }
  }

  // GET - Riwayat catatan oleh guru tertentu
  static Future<List<CatatanSiswa>> getCatatanGuru(int idGuru) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/catatan_guru/$idGuru'));
      debugPrint('GET /catatan_guru/$idGuru -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((item) => CatatanSiswa.fromJson(item)).toList();
      } else {
        throw Exception('Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getCatatanGuru: $e');
      throw Exception('Gagal mengambil data: $e');
    }
  }

  // DELETE - Hapus catatan
  static Future<String?> hapusCatatan(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/catatan_siswa/$id'));
      debugPrint('DELETE /catatan_siswa/$id -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        return null;
      } else {
        return 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Error hapus catatan: $e');
      return 'Koneksi gagal: $e';
    }
  }
}
