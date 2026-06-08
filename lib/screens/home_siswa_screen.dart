import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/catatan_siswa.dart';
import 'login_screen.dart';

class HomeSiswaScreen extends StatefulWidget {
  final int idSiswa;
  final String namaSiswa;
  final String kelas;
  final String nis;

  const HomeSiswaScreen({
    super.key,
    required this.idSiswa,
    required this.namaSiswa,
    required this.kelas,
    required this.nis,
  });

  @override
  State<HomeSiswaScreen> createState() => _HomeSiswaScreenState();
}

class _HomeSiswaScreenState extends State<HomeSiswaScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _totalPrestasi = 0;
  int _totalPelanggaran = 0;
  int _jumlahPrestasi = 0;
  int _jumlahPelanggaran = 0;
  List<CatatanSiswa> _riwayatCatatan = [];
  bool _isLoading = true;

  // Premium Palette "Sapphire Luxury Blue"
  static const Color _primaryNavy = Color(0xFF0F1E36);    // Dark Sapphire Navy for appBar/headers
  static const Color _accentBlue = Color(0xFF2563EB);     // Royal Accent Blue for selection/actions
  static const Color _iceBlue = Color(0xFFEBF3FF);        // Soft Ice Blue for premium card background
  static const Color _textDark = Color(0xFF1F2937);       // Soft charcoal black for headers
  static const Color _textMuted = Color(0xFF6B7280);      // Gray for secondary descriptions
  static const Color _bgScreen = Color(0xFFF4F7FC);       // Soft background color

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final ringkasan = await ApiService.getRingkasanPoin(widget.idSiswa);
      final riwayat = await ApiService.getCatatanSiswa(widget.idSiswa);
      setState(() {
        _totalPrestasi = int.tryParse(ringkasan['total_prestasi']?.toString() ?? '0') ?? 0;
        _totalPelanggaran = int.tryParse(ringkasan['total_pelanggaran']?.toString() ?? '0') ?? 0;
        _jumlahPrestasi = int.tryParse(ringkasan['jumlah_prestasi']?.toString() ?? '0') ?? 0;
        _jumlahPelanggaran = int.tryParse(ringkasan['jumlah_pelanggaran']?.toString() ?? '0') ?? 0;
        _riwayatCatatan = riwayat;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error load data: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _konfirmasiLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Keluar Akun',
          style: TextStyle(fontWeight: FontWeight.w700, color: _primaryNavy),
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi ZiePoint?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: _textMuted, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPoin = _totalPrestasi - _totalPelanggaran;

    return Scaffold(
      backgroundColor: _bgScreen,
      appBar: AppBar(
        backgroundColor: _primaryNavy,
        elevation: 0,
        title: const Text(
          'ZiePoint',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 22),
            tooltip: 'Keluar',
            onPressed: _konfirmasiLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(_accentBlue)))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: _accentBlue,
              child: Column(
                children: [
                  // TabBar Container — Ultra-minimalist melayang dengan icon saja & gradient indicator
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryNavy.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_primaryNavy, _accentBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: _textMuted,
                      dividerColor: Colors.transparent,
                      indicatorPadding: const EdgeInsets.all(4),
                      tabs: const [
                        Tab(icon: Icon(Icons.home_rounded, size: 22)),
                        Tab(icon: Icon(Icons.emoji_events_rounded, size: 22)),
                        Tab(icon: Icon(Icons.gavel_rounded, size: 22)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildHomeTab(totalPoin),
                        _buildListTab('prestasi'),
                        _buildListTab('pelanggaran'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHomeTab(int totalPoin) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Info Section — Clean & Minimalist
          Row(
            children: [
              _buildInitialAvatar(widget.namaSiswa, 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.namaSiswa,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.kelas}  •  NIS: ${widget.nis}',
                      style: const TextStyle(fontSize: 12, color: _textMuted, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Hero Poin Card — Premium ice blue box with decorative background icon
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: _iceBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _accentBlue.withOpacity(0.08), width: 1),
              boxShadow: [
                BoxShadow(
                  color: _primaryNavy.withOpacity(0.03),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Elegant Background Shield Graphic
                  Positioned(
                    right: -10,
                    bottom: -15,
                    child: Icon(
                      Icons.shield_rounded,
                      size: 110,
                      color: _accentBlue.withOpacity(0.05),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status Kedisiplinan',
                              style: TextStyle(fontSize: 11, color: _primaryNavy, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 10),
                            _buildPillBadge(totalPoin),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Akumulasi Poin',
                              style: TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$totalPoin',
                              style: TextStyle(
                                fontSize: 34, 
                                fontWeight: FontWeight.w800, 
                                color: totalPoin >= 0 ? _accentBlue : const Color(0xFFC0392B),
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 28),
          _buildSectionHeader('Ringkasan Catatan'),
          const SizedBox(height: 12),
          
          // Flat Stat Cards (Prestasi & Pelanggaran)
          Row(
            children: [
              Expanded(
                child: _buildFlatStatCard(
                  label: 'Prestasi',
                  value: '$_totalPrestasi Poin',
                  count: '$_jumlahPrestasi Kegiatan',
                  bgColor: _iceBlue,
                  textColor: const Color(0xFF1E40AF),
                  dotColor: _accentBlue,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildFlatStatCard(
                  label: 'Pelanggaran',
                  value: '$_totalPelanggaran Poin',
                  count: '$_jumlahPelanggaran Kasus',
                  bgColor: const Color(0xFFFEF2F2),
                  textColor: const Color(0xFFC0392B),
                  dotColor: const Color(0xFFC0392B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 28),
          _buildSectionHeader('Aktivitas Terakhir'),
          const SizedBox(height: 12),
          
          if (_riwayatCatatan.isEmpty)
            _buildEmptyState()
          else
            ..._riwayatCatatan.take(5).map((item) => _buildActivityRow(item)),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildListTab(String tipe) {
    final filtered = _riwayatCatatan.where((c) => c.tipe == tipe).toList();
    if (filtered.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildActivityRow(filtered[index]),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: _textDark,
      ),
    );
  }

  Widget _buildFlatStatCard({
    required String label,
    required String value,
    required String count,
    required Color bgColor,
    required Color textColor,
    required Color dotColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryNavy.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7, height: 7,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor),
          ),
          const SizedBox(height: 2),
          Text(
            count,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRow(CatatanSiswa item) {
    final isPrestasi = item.tipe == 'prestasi';
    final accentColor = isPrestasi ? const Color(0xFF1E40AF) : const Color(0xFFC0392B);
    final dotBg = isPrestasi ? _iceBlue : const Color(0xFFFEF2F2);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryNavy.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: dotBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPrestasi ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: accentColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.namaJenis ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: _textDark),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.namaGuru}  •  ${_formatSimpleDate(item.tanggal)}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isPrestasi ? '+' : '-'}${item.poin}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillBadge(int poin) {
    String label;
    Color color;
    Color bg;
    IconData icon;
    
    if (poin >= 100) { 
      label = "Teladan"; 
      color = const Color(0xFFB45309); // Deep Gold
      bg = const Color(0xFFFFFBEB);    // Soft Gold
      icon = Icons.workspace_premium_rounded;
    } else if (poin >= 50) { 
      label = "Berprestasi"; 
      color = const Color(0xFF047857); // Deep Emerald
      bg = const Color(0xFFECFDF5);    // Soft Emerald
      icon = Icons.stars_rounded;
    } else if (poin >= 0) { 
      label = "Disiplin"; 
      color = const Color(0xFF1D4ED8); // Deep Sapphire Blue
      bg = const Color(0xFFDBEAFE);    // Soft Sapphire Blue
      icon = Icons.verified_user_rounded;
    } else { 
      label = "Pembinaan"; 
      color = const Color(0xFFBE123C); // Deep Crimson Rose
      bg = const Color(0xFFFFF1F2);    // Soft Rose
      icon = Icons.gavel_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialAvatar(String nama, double radius) {
    final initial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _accentBlue.withOpacity(0.12), width: 1.5),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: _iceBlue,
        child: Text(
          initial,
          style: TextStyle(
            color: _primaryNavy,
            fontWeight: FontWeight.w800,
            fontSize: radius * 0.8,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.layers_clear_rounded, size: 48, color: _primaryNavy.withOpacity(0.1)),
            const SizedBox(height: 12),
            const Text(
              'Belum ada data catatan',
              style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSimpleDate(String? date) {
    if (date == null) return '-';
    try {
      final dt = DateTime.parse(date);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) { 
      return date; 
    }
  }
}
