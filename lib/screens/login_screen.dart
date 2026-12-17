import 'package:flutter/material.dart';
import '../models/eduspin_models.dart';
import '../services/storage_service.dart';

class LoginScreen extends StatefulWidget {
  final ValueChanged<TeacherSession> onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegister = false;
  bool _obscurePassword = true;
  String? _errorMsg;
  String? _infoMsg;
  bool _loading = false;

  final _usernameCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    setState(() {
      _isRegister = register;
      _errorMsg = null;
      _infoMsg = null;
    });
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _errorMsg = null;
      _infoMsg = null;
    });

    final cleanUser = _usernameCtrl.text.trim();
    final pass = _passwordCtrl.text;

    if (cleanUser.isEmpty || pass.isEmpty) {
      setState(() => _errorMsg = 'Mohon isi username dan sandi.');
      return;
    }

    setState(() => _loading = true);
    try {
      if (!_isRegister) {
        final matched = await StorageService.loginAccount(cleanUser, pass);
        if (matched == null) {
          setState(() {
            _errorMsg =
                'Username atau sandi salah, atau akun belum terdaftar. Klik "Buat Akun" jika belum punya.';
          });
          return;
        }
        await StorageService.saveSession(matched);
        widget.onLoginSuccess(matched);
      } else {
        if (cleanUser.length < 3) {
          setState(() => _errorMsg = 'Username minimal 3 karakter.');
          return;
        }
        if (pass.length < 4) {
          setState(() => _errorMsg = 'Sandi minimal 4 karakter.');
          return;
        }
        if (pass != _confirmCtrl.text) {
          setState(() => _errorMsg = 'Konfirmasi sandi tidak cocok.');
          return;
        }

        final newAcc = TeacherSession(
          username: cleanUser,
          password: pass,
          name: _nameCtrl.text.trim().isEmpty ? cleanUser : _nameCtrl.text.trim(),
        );

        final created = await StorageService.registerAccount(newAcc);
        if (!created) {
          setState(() {
            _errorMsg = 'Username tersebut sudah digunakan. Silakan pilih username lain.';
          });
          return;
        }

        setState(() => _infoMsg = 'Akun berhasil dibuat. Mengalihkan ke dasbor...');
        await StorageService.saveSession(newAcc);
        widget.onLoginSuccess(newAcc);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFA78BFA)),
      prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFF7C3AED)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFAF8FF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDDD6FE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDDD6FE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF6F2FF),
              Color(0xFFFFFFFF),
              Color(0xFFFFF9EB),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFEDE9FE), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F5B21B6),
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFDDD6FE), width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A6D28D9),
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/logo-eduspin.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFEDE9FE),
                              child: const Icon(
                                Icons.casino_rounded,
                                size: 42,
                                color: Color(0xFF6D28D9),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PORTAL MEDIA MENGAJAR',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: Color(0xFF6D28D9),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text.rich(
                        TextSpan(
                          text: 'EduSpin ',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2E1065),
                          ),
                          children: [
                            TextSpan(
                              text: '&',
                              style: TextStyle(color: Color(0xFFF59E0B)),
                            ),
                            TextSpan(text: ' Roll'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isRegister
                            ? 'Buat akun baru agar soal dan materi tersimpan sesuai username dan sandi.'
                            : 'Masuk dengan username dan sandi untuk memuat data Anda.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EEFF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _switchMode(false),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: !_isRegister ? const Color(0xFF6D28D9) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: !_isRegister
                                        ? const [
                                            BoxShadow(
                                              color: Color(0x266D28D9),
                                              blurRadius: 6,
                                              offset: Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.login_rounded,
                                        size: 15,
                                        color: !_isRegister ? Colors.white : const Color(0xFF5B21B6),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Masuk',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: !_isRegister ? Colors.white : const Color(0xFF5B21B6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _switchMode(true),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _isRegister ? const Color(0xFF6D28D9) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: _isRegister
                                        ? const [
                                            BoxShadow(
                                              color: Color(0x266D28D9),
                                              blurRadius: 6,
                                              offset: Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person_add_alt_1_rounded,
                                        size: 15,
                                        color: _isRegister ? Colors.white : const Color(0xFF5B21B6),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Buat Akun',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: _isRegister ? Colors.white : const Color(0xFF5B21B6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_errorMsg != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Text(
                            _errorMsg!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                      ],
                      if (_infoMsg != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFCD34D)),
                          ),
                          child: Text(
                            _infoMsg!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'USERNAME',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Colors.deepPurple.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _usernameCtrl,
                        decoration: _fieldDecoration(
                          hintText: 'Masukkan username...',
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'NAMA TAMPILAN (OPSIONAL)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: Colors.deepPurple.shade900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _nameCtrl,
                          decoration: _fieldDecoration(
                            hintText: 'Contoh: Ibu Putri',
                            prefixIcon: Icons.badge_outlined,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'SANDI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Colors.deepPurple.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        decoration: _fieldDecoration(
                          hintText: 'Masukkan sandi...',
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                              size: 18,
                              color: const Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'KONFIRMASI SANDI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: Colors.deepPurple.shade900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _confirmCtrl,
                          obscureText: _obscurePassword,
                          decoration: _fieldDecoration(
                            hintText: 'Ulangi sandi...',
                            prefixIcon: Icons.lock_outline_rounded,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6D28D9), Color(0xFF7E22CE)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x336D28D9),
                                blurRadius: 12,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _loading ? null : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _isRegister ? 'Buat Akun & Mulai' : 'Masuk ke Dasbor',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFEDE9FE)),
                      const SizedBox(height: 12),
                      const Text(
                        'Data soal & materi tersimpan sesuai username dan sandi akun',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}