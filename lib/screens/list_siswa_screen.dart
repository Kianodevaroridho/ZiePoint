import 'package:flutter/material.dart';
import '../models/siswa.dart';
import '../services/api_service.dart';
import 'form_siswa_screen.dart';

class ListSiswaScreen extends StatefulWidget {
  const ListSiswaScreen({super.key});

  @override
  State<ListSiswaScreen> createState() => _ListSiswaScreenState();
}

class _ListSiswaScreenState extends State<ListSiswaScreen> {
  List<Siswa> _listSiswa = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getSiswa();
      setState(() {
        _listSiswa = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _hapusSiswa(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Siswa', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Yakin ingin menghapus data siswa ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final error = await ApiService.hapusSiswa(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error == null ? 'Berhasil dihapus' : 'Gagal: $error'),
            backgroundColor: error == null ? const Color(0xFF2D6A4F) : const Color(0xFFC0392B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      if (error == null) _loadData();
    }
  }

  void _showActions(Siswa siswa) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildInitialAvatar(siswa.nama, 20),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(siswa.nama, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        Text('${siswa.kelas} • ${siswa.nis}', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.edit_rounded, color: Color(0xFF2D6A4F), size: 22),
                title: const Text('Edit Data', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => FormSiswaScreen(siswa: siswa)),
                  );
                  if (result == true) _loadData();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFC0392B), size: 22),
                title: const Text('Hapus Data', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFC0392B))),
                onTap: () {
                  Navigator.pop(context);
                  _hapusSiswa(siswa.id!);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialAvatar(String nama, double radius) {
    final initial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFB7E4C7),
      child: Text(
        initial,
        style: TextStyle(
          color: const Color(0xFF1B4332),
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Siswa',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2D6A4F),
        elevation: 2,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormSiswaScreen()),
          );
          if (result == true) _loadData();
        },
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D6A4F))),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: Color(0xFF6B7280)),
            const SizedBox(height: 14),
            const Text('Gagal memuat data', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadData,
              child: const Text('Coba Lagi', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }

    if (_listSiswa.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded, size: 56, color: const Color(0xFF1B4332).withOpacity(0.15)),
            const SizedBox(height: 14),
            const Text('Belum ada data siswa', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            const Text('Tap + untuk menambah', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF2D6A4F),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _listSiswa.length,
        itemBuilder: (context, index) {
          final siswa = _listSiswa[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B4332).withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: _buildInitialAvatar(siswa.nama, 22),
              title: Text(
                siswa.nama,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1A1A2E)),
              ),
              subtitle: Text(
                '${siswa.kelas} • ${siswa.nis}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
              ),
              trailing: InkWell(
                onTap: () => _showActions(siswa),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.more_vert_rounded, color: Color(0xFF6B7280), size: 22),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
