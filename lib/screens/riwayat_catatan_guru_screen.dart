import 'package:flutter/material.dart';
import '../models/catatan_siswa.dart';
import '../services/api_service.dart';

class RiwayatCatatanGuruScreen extends StatefulWidget {
  final int idGuru;
  final String namaGuru;

  const RiwayatCatatanGuruScreen({
    super.key,
    required this.idGuru,
    required this.namaGuru,
  });

  @override
  State<RiwayatCatatanGuruScreen> createState() => _RiwayatCatatanGuruScreenState();
}

class _RiwayatCatatanGuruScreenState extends State<RiwayatCatatanGuruScreen> {
  List<CatatanSiswa> _riwayat = [];
  bool _isLoading = true;
  String? _error;
  String _filterTipe = 'semua'; // semua, prestasi, pelanggaran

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
      final data = await ApiService.getCatatanGuru(widget.idGuru);
      setState(() {
        _riwayat = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _hapusCatatan(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Catatan', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Yakin ingin menghapus catatan ini?'),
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
      final error = await ApiService.hapusCatatan(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error == null ? 'Catatan dihapus' : 'Gagal: $error'),
            backgroundColor: error == null ? const Color(0xFF2D6A4F) : const Color(0xFFC0392B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      if (error == null) _loadData();
    }
  }

  List<CatatanSiswa> get _filteredRiwayat {
    if (_filterTipe == 'semua') return _riwayat;
    return _riwayat.where((c) => c.tipe == _filterTipe).toList();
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
          'Riwayat Catatan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: Colors.white,
            child: Row(
              children: [
                _buildFilter('Semua', 'semua'),
                const SizedBox(width: 8),
                _buildFilter('Prestasi', 'prestasi'),
                const SizedBox(width: 8),
                _buildFilter('Pelanggaran', 'pelanggaran'),
              ],
            ),
          ),
          // List
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildFilter(String label, String tipe) {
    final isActive = _filterTipe == tipe;
    return GestureDetector(
      onTap: () => setState(() => _filterTipe = tipe),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1B4332) : const Color(0xFFF1F8F4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D6A4F))));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: Color(0xFF6B7280)),
            const SizedBox(height: 14),
            const Text('Gagal memuat data', style: TextStyle(fontWeight: FontWeight.w600)),
            TextButton(
              onPressed: _loadData,
              child: const Text('Coba Lagi', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }

    final list = _filteredRiwayat;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded, size: 56, color: const Color(0xFF1B4332).withOpacity(0.12)),
            const SizedBox(height: 14),
            const Text('Belum ada riwayat', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF2D6A4F),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: list.length,
        itemBuilder: (context, i) => _buildCard(list[i]),
      ),
    );
  }

  Widget _buildCard(CatatanSiswa item) {
    final isPrestasi = item.tipe == 'prestasi';
    final badgeColor = isPrestasi ? const Color(0xFF40916C) : const Color(0xFFC0392B);

    return Dismissible(
      key: Key(item.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFC0392B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        _hapusCatatan(item.id!);
        return false;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama siswa
                  Text(
                    item.namaSiswa ?? '-',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.kelas ?? ""} • ${item.nis ?? ""}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 8),
                  // Nama jenis
                  Text(
                    item.namaJenis ?? '-',
                    style: TextStyle(fontSize: 13, color: badgeColor, fontWeight: FontWeight.w600),
                  ),
                  if (item.tanggal != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatTanggal(item.tanggal!),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Badge poin
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${isPrestasi ? "+" : "-"}${item.poin ?? 0}',
                style: TextStyle(color: badgeColor, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTanggal(String tanggal) {
    try {
      final dt = DateTime.parse(tanggal);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return tanggal;
    }
  }
}
