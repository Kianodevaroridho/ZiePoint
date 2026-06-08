import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'list_siswa_screen.dart';
import 'jenis_prestasi_screen.dart';
import 'jenis_pelanggaran_screen.dart';
import 'input_catatan_screen.dart';
import 'riwayat_catatan_guru_screen.dart';

class HomeGuruScreen extends StatelessWidget {
  final int idGuru;
  final String namaGuru;

  const HomeGuruScreen({
    super.key,
    required this.idGuru,
    required this.namaGuru,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        elevation: 0,
        title: const Text(
          'ZiePoint',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 22),
            tooltip: 'Keluar',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'Keluar Akun',
                    style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B4332)),
                  ),
                  content: const Text('Apakah Anda yakin ingin keluar dari aplikasi ZiePoint?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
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

              if (confirm == true && context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section — clean, calm
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              decoration: const BoxDecoration(
                color: Color(0xFF1B4332),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat bertugas,',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    namaGuru,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Section
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Menu',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Menu Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.15,
                    children: [
                      _buildMenuCard(
                        context,
                        icon: Icons.edit_note_rounded,
                        title: 'Input Catatan',
                        subtitle: 'Beri poin siswa',
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (context) => InputCatatanScreen(idGuru: idGuru, namaGuru: namaGuru),
                        )),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.history_rounded,
                        title: 'Riwayat',
                        subtitle: 'Catatan yang dibuat',
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (context) => RiwayatCatatanGuruScreen(idGuru: idGuru, namaGuru: namaGuru),
                        )),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.people_rounded,
                        title: 'Daftar Siswa',
                        subtitle: 'Kelola data siswa',
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const ListSiswaScreen(),
                        )),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.emoji_events_rounded,
                        title: 'Prestasi',
                        subtitle: 'Kriteria & poin',
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const JenisPrestasiScreen(),
                        )),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.gavel_rounded,
                        title: 'Pelanggaran',
                        subtitle: 'Kriteria & penalti',
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const JenisPelanggaranScreen(),
                        )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B4332).withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFD8F3DC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF2D6A4F), size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
