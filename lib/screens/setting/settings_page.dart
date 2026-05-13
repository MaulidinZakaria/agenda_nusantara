import 'package:agenda_nusantara/models/user.dart';
import 'package:agenda_nusantara/screens/auth/login_page.dart';
import 'package:agenda_nusantara/services/auth_service.dart';
import 'package:agenda_nusantara/utils/app_colors.dart';
import 'package:agenda_nusantara/widgets/buttons/primary_button.dart';
import 'package:agenda_nusantara/widgets/dialogs/confirm_dialog.dart';
import 'package:agenda_nusantara/widgets/textfields/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  final User user;
  const SettingsPage({
    super.key,
    required this.user,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _currentPwdController = TextEditingController();
  final _newPwdController = TextEditingController();
  final _confirmPwdController = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;
  bool _isOldPasswordHidden = true;
  bool _isNewPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;

  Future<void> _changePassword() async {
    final current = _currentPwdController.text.trim();

    final newPwd = _newPwdController.text.trim();

    final confirm = _confirmPwdController.text.trim();

    if (current.isEmpty || newPwd.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              10,
            ),
          ),
          content: const Text(
            'Semua field wajib diisi',
          ),
        ),
      );

      return;
    }

    if (newPwd == current) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text(
            'Password baru harus berbeda dari password saat ini',
          ),
        ),
      );

      return;
    }

    if (newPwd != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              10,
            ),
          ),
          content: const Text(
            'Password baru dan konfirmasi tidak cocok',
          ),
        ),
      );

      return;
    }

    setState(() => _loading = true);

    try {
      final isValid = await _authService.checkCredentials(
        widget.user.username,
        current,
      );

      if (!isValid.isSuccess) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                10,
              ),
            ),
            content: const Text(
              'Password sekarang tidak cocok',
            ),
          ),
        );

        return;
      }

      final result = await _authService.updateUserPassword(
        widget.user.username,
        newPwd,
      );

      if (result.isSuccess) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                10,
              ),
            ),
            content: const Text(
              'Password berhasil diubah',
            ),
          ),
        );

        _currentPwdController.clear();
        _newPwdController.clear();
        _confirmPwdController.clear();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                10,
              ),
            ),
            content: const Text(
              'Gagal mengubah password',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              10,
            ),
          ),
          content: const Text(
            'Terjadi kesalahan',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(
          () => _loading = false,
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showConfirmDialog(
      context: context,
      title: 'Logout',
      message: 'Apakah Anda yakin ingin keluar dari akun?',
      icon: Icons.logout_rounded,
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 4,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Pengaturan',
          style: GoogleFonts.inter(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1,
                      ),
                    ),
                    elevation: 0,
                    color: AppColors.surface,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.sync_lock_rounded,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  Text(
                                    'Ganti Password',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Password Saat Ini',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomTextField(
                                controller: _currentPwdController,
                                hintText: 'Masukkan password',
                                prefixIcon: Icons.lock,
                                obscureText: _isOldPasswordHidden,
                                suffixIcon: _isOldPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                onSuffixPressed: () {
                                  setState(() {
                                    _isOldPasswordHidden =
                                        !_isOldPasswordHidden;
                                  });
                                },
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Password Baru',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomTextField(
                                controller: _newPwdController,
                                hintText: 'Masukkan password',
                                prefixIcon: Icons.lock,
                                obscureText: _isNewPasswordHidden,
                                suffixIcon: _isNewPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                onSuffixPressed: () {
                                  setState(() {
                                    _isNewPasswordHidden =
                                        !_isNewPasswordHidden;
                                  });
                                },
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Konfirmasi Password',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomTextField(
                                controller: _confirmPwdController,
                                hintText: 'Masukkan password',
                                prefixIcon: Icons.lock,
                                obscureText: _isConfirmPasswordHidden,
                                suffixIcon: _isConfirmPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                onSuffixPressed: () {
                                  setState(() {
                                    _isConfirmPasswordHidden =
                                        !_isConfirmPasswordHidden;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          PrimaryButton(
                            text: 'Simpan Password',
                            onPressed: _changePassword,
                            isLoading: _loading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: const Border(
                    bottom: BorderSide(
                      color: AppColors.primary,
                      width: 3,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: OverflowBox(
                            maxHeight: 120,
                            alignment: Alignment.topCenter,
                            child: Image.asset(
                              'assets/images/devProfile.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Maulidin Zakaria',
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              )),
                          Text(
                            'NIM: 2241720160',
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.black54,
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Developer Aplikasi',
                            style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
