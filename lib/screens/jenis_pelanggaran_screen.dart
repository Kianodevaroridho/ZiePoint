import 'package:flutter/material.dart';
import '../models/jenis_catatan.dart';
import '../services/api_service.dart';

class JenisPelanggaranScreen extends StatefulWidget {
  const JenisPelanggaranScreen({super.key});

  @override
  State<JenisPelanggaranScreen> createState() => _JenisPelanggaranScreenState();
}

class _JenisPelanggaranScreenState extends State<JenisPelanggaranScreen> {
  List<JenisCatatan> _listPelanggaran = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final data = await ApiService.getJenisCatatan('pelanggaran');
      setState(() { _listPelanggaran = data; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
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
          'Kriteria Pelanggaran',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _buildBody(),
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

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF2D6A4F),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _listPelanggaran.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daftar Kriteria Pelanggaran',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_listPelanggaran.length} kriteria poin penalti',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            );
          }

          final item = _listPelanggaran[index - 1];
          return _buildItem(item);
        },
      ),
    );
  }

  Widget _buildItem(JenisCatatan item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4332).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Red dot
          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFC0392B),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          // Name
          Expanded(
            child: Text(
              item.nama,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A1A2E)),
            ),
          ),
          const SizedBox(width: 8),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFC0392B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '-${item.poin}',
              style: const TextStyle(color: Color(0xFFC0392B), fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
