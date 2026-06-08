import 'package:flutter/material.dart';
import '../models/siswa.dart';
import '../models/jenis_catatan.dart';
import '../services/api_service.dart';

class InputCatatanScreen extends StatefulWidget {
  final int idGuru;
  final String namaGuru;

  const InputCatatanScreen({
    super.key,
    required this.idGuru,
    required this.namaGuru,
  });

  @override
  State<InputCatatanScreen> createState() => _InputCatatanScreenState();
}

class _InputCatatanScreenState extends State<InputCatatanScreen> {
  List<Siswa> _listSiswa = [];
  List<JenisCatatan> _listJenis = [];
  Siswa? _selectedSiswa;
  JenisCatatan? _selectedJenis;
  String _selectedTipe = 'prestasi';
  final _keteranganController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final siswaList = await ApiService.getSiswa();
      final jenisList = await ApiService.getJenisCatatan(_selectedTipe);
      setState(() {
        _listSiswa = siswaList;
        _listJenis = jenisList;
        _selectedJenis = null;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: $e')),
        );
      }
    }
  }

  Future<void> _loadJenisCatatan() async {
    try {
      final jenisList = await ApiService.getJenisCatatan(_selectedTipe);
      setState(() {
        _listJenis = jenisList;
        _selectedJenis = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat jenis catatan: $e')),
        );
      }
    }
  }

  Future<void> _simpanCatatan() async {
    if (_selectedSiswa == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih siswa terlebih dahulu')),
      );
      return;
    }
    if (_selectedJenis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis catatan terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final result = await ApiService.tambahCatatan(
      idSiswa: _selectedSiswa!.id!,
      idGuru: widget.idGuru,
      idJenis: _selectedJenis!.idJenis,
      keterangan: _keteranganController.text.trim(),
    );

    setState(() => _isSaving = false);

    if (mounted) {
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_selectedJenis!.nama} (${_selectedTipe == "prestasi" ? "+" : "-"}${_selectedJenis!.poin} poin) → ${_selectedSiswa!.nama}'),
            backgroundColor: _selectedTipe == 'prestasi' ? const Color(0xFF2D6A4F) : const Color(0xFFC0392B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        setState(() {
          _selectedSiswa = null;
          _selectedJenis = null;
          _keteranganController.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${result['message']}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPrestasi = _selectedTipe == 'prestasi';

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
          'Input Catatan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D6A4F))))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tipe Switcher — simple segmented style
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1B4332).withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildSegment('prestasi', 'Prestasi', const Color(0xFF2D6A4F))),
                        Expanded(child: _buildSegment('pelanggaran', 'Pelanggaran', const Color(0xFFC0392B))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Pilih Siswa
                  _buildLabel('Siswa'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1B4332).withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Siswa>(
                        isExpanded: true,
                        hint: const Text('Pilih siswa', style: TextStyle(color: Color(0xFF6B7280))),
                        value: _selectedSiswa,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF6B7280)),
                        style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w600, fontSize: 15),
                        items: _listSiswa.map((siswa) {
                          return DropdownMenuItem(
                            value: siswa,
                            child: Text('${siswa.nama}  •  ${siswa.kelas}'),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedSiswa = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Pilih Jenis Catatan
                  _buildLabel(isPrestasi ? 'Jenis Prestasi' : 'Jenis Pelanggaran'),
                  const SizedBox(height: 8),
                  ..._listJenis.map((jenis) => _buildJenisItem(jenis, isPrestasi)),

                  const SizedBox(height: 28),

                  // Keterangan
                  _buildLabel('Keterangan (opsional)'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1B4332).withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _keteranganController,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
                      decoration: InputDecoration(
                        hintText: 'Catatan tambahan...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Tombol Simpan
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _simpanCatatan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPrestasi ? const Color(0xFF2D6A4F) : const Color(0xFFC0392B),
                        disabledBackgroundColor: (isPrestasi ? const Color(0xFF2D6A4F) : const Color(0xFFC0392B)).withOpacity(0.6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(
                              'Simpan ${isPrestasi ? "Prestasi" : "Pelanggaran"}',
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF6B7280),
      ),
    );
  }

  Widget _buildSegment(String tipe, String label, Color activeColor) {
    final isActive = _selectedTipe == tipe;
    return GestureDetector(
      onTap: () {
        if (_selectedTipe != tipe) {
          setState(() => _selectedTipe = tipe);
          _loadJenisCatatan();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : const Color(0xFF6B7280),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJenisItem(JenisCatatan jenis, bool isPrestasi) {
    final isSelected = _selectedJenis?.idJenis == jenis.idJenis;
    final accentColor = isPrestasi ? const Color(0xFF40916C) : const Color(0xFFC0392B);

    return GestureDetector(
      onTap: () => setState(() => _selectedJenis = jenis),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD8F3DC) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border(left: BorderSide(color: accentColor, width: 3))
              : null,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B4332).withOpacity(isSelected ? 0.07 : 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Dot indicator
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: isSelected ? accentColor : const Color(0xFF6B7280).withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                jenis.nama,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(isSelected ? 1 : 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${isPrestasi ? "+" : "-"}${jenis.poin}',
                style: TextStyle(
                  color: isSelected ? Colors.white : accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle_rounded, color: accentColor, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
