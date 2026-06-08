import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_guru_screen.dart';
import 'home_siswa_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _idController = TextEditingController(); 
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isLoginGuru = false; 

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  // Premium Sapphire Luxury Colors for Student mode
  static const Color _siswaPrimary = Color(0xFF0F1E36);    // Premium Deep Navy
  static const Color _siswaAccent = Color(0xFF2563EB);     // High-end Sapphire Royal Blue
  static const Color _siswaSoftBg = Color(0xFFF4F7FC);     // Light Greyish Blue background

  // Premium Forest Green Colors for Teacher mode
  static const Color _guruPrimary = Color(0xFF1B4332);     // Deep Forest Green
  static const Color _guruAccent = Color(0xFF2D6A4F);      // Medium Rich Green
  static const Color _guruSoftBg = Color(0xFFF1F8F4) ;     // Soft Whisper Green background

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animController);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final idText = _idController.text.trim();
    final password = _passwordController.text.trim();

    if (idText.isEmpty || password.isEmpty) {
      _showSnackBar('${_isLoginGuru ? "NIP" : "NIS"} dan Password harus diisi');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = _isLoginGuru 
          ? await ApiService.loginGuru(idText, password)
          : await ApiService.login(idText, password);

      setState(() => _isLoading = false);

      if (mounted) {
        if (result['success'] == true) {
          final userData = result['data'];
          _navigateToHome(userData);
        } else {
          _showSnackBar(result['message']);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      String errorMessage = 'Koneksi bermasalah: $e';
      if (e.toString().contains('SocketException')) {
        errorMessage = 'Gagal terhubung ke server. Pastikan:\n1. Server Node.js sudah jalan\n2. IP di api_service.dart sudah benar\n3. HP & Laptop di Wi-Fi yang sama';
      }
      _showSnackBar(errorMessage);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _isLoginGuru ? _guruPrimary : _siswaAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _navigateToHome(dynamic userData) {
    int parsedId = int.tryParse(userData['id']?.toString() ?? '') ?? 
                   int.tryParse(userData['id_catatan']?.toString() ?? '') ?? 0;
    
    int parsedIdGuru = int.tryParse(userData['id_guru']?.toString() ?? '') ?? parsedId;

    Widget target;
    if (_isLoginGuru) {
      target = HomeGuruScreen(
        idGuru: parsedIdGuru,
        namaGuru: userData['nama'] ?? 'Guru',
      );
    } else {
      target = HomeSiswaScreen(
        idSiswa: parsedId,
        namaSiswa: userData['nama'] ?? 'Siswa',
        kelas: userData['kelas'] ?? '',
        nis: userData['nis'] ?? '',
      );
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = _isLoginGuru ? _guruPrimary : _siswaPrimary;
    final secondaryColor = _isLoginGuru ? _guruAccent : _siswaAccent;
    final softBgColor = _isLoginGuru ? _guruSoftBg : _siswaSoftBg;

    return Scaffold(
      backgroundColor: softBgColor,
      body: Stack(
        children: [
          // Background Header Dynamic Wave
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: MediaQuery.of(context).size.height * 0.40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
              ),
            ),
          ),
          
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    // App Logo Container with soft glow
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isLoginGuru ? Icons.admin_panel_settings_rounded : Icons.school_rounded,
                        size: 56,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'ZiePoint',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Monitoring Kedisiplinan Siswa'.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.8),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Login Card
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Role Switcher Segmented
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: softBgColor,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildTabBtn('Siswa', !_isLoginGuru, primaryColor),
                                ),
                                Expanded(
                                  child: _buildTabBtn('Guru', _isLoginGuru, primaryColor),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          
                          // Input ID (NIP/NIS)
                          _buildTextField(
                            controller: _idController,
                            label: _isLoginGuru ? 'NIP' : 'NIS',
                            icon: Icons.person_rounded,
                            keyboardType: TextInputType.number,
                            primaryColor: primaryColor,
                            fillColor: softBgColor,
                          ),
                          const SizedBox(height: 18),
                          
                          // Input Password
                          _buildTextField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock_rounded,
                            isPassword: true,
                            primaryColor: primaryColor,
                            fillColor: softBgColor,
                          ),
                          const SizedBox(height: 32),
                          
                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                disabledBackgroundColor: primaryColor.withOpacity(0.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading 
                                ? const SizedBox(
                                    height: 22, width: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : const Text(
                                    'Masuk Ke Akun',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBtn(String label, bool active, Color color) {
    return GestureDetector(
      onTap: () {
        if ((label == 'Guru' && !_isLoginGuru) || (label == 'Siswa' && _isLoginGuru)) {
          setState(() {
            _isLoginGuru = label == 'Guru';
            _idController.clear();
            _passwordController.clear();
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF6B7280),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    required Color primaryColor,
    required Color fillColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword && _obscurePassword,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A2E),
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: primaryColor, size: 20),
            suffixIcon: isPassword ? IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                color: const Color(0xFF6B7280),
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ) : null,
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor.withOpacity(0.5), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
