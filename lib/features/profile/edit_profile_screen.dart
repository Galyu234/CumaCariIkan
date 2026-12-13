import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:project_cumacariikan/core/constants/app_colors.dart';
import 'package:project_cumacariikan/core/constants/app_constants.dart';
import 'package:project_cumacariikan/core/utils/image_helper.dart';
import 'package:project_cumacariikan/core/widgets/custom_button.dart';
import 'package:project_cumacariikan/core/widgets/custom_textfield.dart';
import 'package:project_cumacariikan/providers/auth_provider.dart';
import 'package:project_cumacariikan/providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  Uint8List? _newPhotoBytes;
  bool _isLoading = false;
  bool _showPasswordSection = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // # bagian inisialisasi form dan pengambilan data profil akun
  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController = TextEditingController(
      text: authProvider.userModel?.name ??
          authProvider.currentFirebaseUser?.displayName ??
          '',
    );
    _emailController = TextEditingController(
      text: authProvider.userModel?.email ??
          authProvider.currentFirebaseUser?.email ??
          '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // # bagian pemilihan foto profil dari galeri perangkat
  Future<void> _pickProfilePhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (mounted) {
          setState(() => _newPhotoBytes = bytes);
        }
      }
    } catch (e) {
      debugPrint('Error picking profile photo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memilih foto. Silakan coba lagi.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // # bagian proses simpan profil, foto, dan ganti password Firebase Auth
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final uid = authProvider.currentFirebaseUser?.uid;

    if (uid == null) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi login tidak valid. Silakan login ulang.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    try {
      // 1. Update profil (nama + foto)
      final savedPhotoUrl = await profileProvider.updateProfile(
        uid: uid,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        newPhotoBytes: _newPhotoBytes,
      );

      if (savedPhotoUrl == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(profileProvider.errorMessage ?? 'Gagal memperbarui profil.'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Perbarui state profil lokal secara langsung agar Avatar & Nama di Beranda langsung berubah
      authProvider.updateLocalUserProfile(
        name: _nameController.text.trim(),
        photoUrl: savedPhotoUrl != null && savedPhotoUrl.isNotEmpty ? savedPhotoUrl : null,
      );

      // 2. Update display name di Firebase Auth
      try {
        await authProvider.currentFirebaseUser?.updateDisplayName(
          _nameController.text.trim(),
        );
      } catch (_) {}

      // 3. Ganti password jika diisi
      if (_showPasswordSection &&
          _newPasswordController.text.isNotEmpty &&
          _currentPasswordController.text.isNotEmpty) {
        try {
          final user = authProvider.currentFirebaseUser!;
          final credential = EmailAuthProvider.credential(
            email: user.email!,
            password: _currentPasswordController.text,
          );
          await user.reauthenticateWithCredential(credential);
          await user.updatePassword(_newPasswordController.text);
        } on FirebaseAuthException catch (e) {
          if (mounted) {
            String msg;
            switch (e.code) {
              case 'wrong-password':
                msg = 'Password saat ini salah.';
                break;
              case 'weak-password':
                msg = 'Password baru terlalu lemah. Gunakan minimal 6 karakter.';
                break;
              case 'requires-recent-login':
                msg = 'Sesi terlalu lama. Silakan logout dan login kembali, lalu coba ubah password.';
                break;
              default:
                msg = 'Gagal mengubah password: ${e.message ?? e.code}';
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: AppColors.error),
            );
            setState(() => _isLoading = false);
            return;
          }
        }
      }

      // Refresh user profile
      await authProvider.fetchUserProfile(uid);

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final photoUrl = authProvider.userModel?.photoUrl;
    final avatarProvider = ImageHelper.buildImageProvider(
      photoUrl,
      memoryBytes: _newPhotoBytes,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Avatar with camera icon
                Center(
                  child: GestureDetector(
                    onTap: _pickProfilePhoto,
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.mintGreen, width: 3),
                            color: avatarProvider == null ? AppColors.primaryDark : null,
                            image: avatarProvider != null
                                ? DecorationImage(
                                    image: avatarProvider,
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: avatarProvider == null
                              ? const Icon(Icons.person_rounded, color: Colors.white, size: 40)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryDark,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ketuk untuk ganti foto',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                // # bagian form edit nama, email read-only, dan ganti password
                // Nama
                CustomTextField(
                  controller: _nameController,
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  prefixIcon: Icons.person_outline,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Nama tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),

                // Email (read-only)
                CustomTextField(
                  controller: _emailController,
                  label: 'Email (tidak dapat diubah)',
                  hint: '',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  readOnly: true,
                ),
                const SizedBox(height: 24),

                // Ganti Password Toggle
                InkWell(
                  onTap: () => setState(() => _showPasswordSection = !_showPasswordSection),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.secondaryTeal),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Ganti Password',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          _showPasswordSection
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),

                if (_showPasswordSection) ...[
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _currentPasswordController,
                    label: 'Password Saat Ini',
                    hint: 'Masukkan password saat ini',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscureCurrentPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureCurrentPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureCurrentPassword = !_obscureCurrentPassword),
                    ),
                    validator: (val) {
                      if (_showPasswordSection && _newPasswordController.text.isNotEmpty) {
                        if (val == null || val.isEmpty) {
                          return 'Masukkan password saat ini untuk verifikasi';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _newPasswordController,
                    label: 'Password Baru',
                    hint: 'Minimal 6 karakter',
                    prefixIcon: Icons.lock_reset_rounded,
                    obscureText: _obscureNewPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureNewPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureNewPassword = !_obscureNewPassword),
                    ),
                    validator: (val) {
                      if (val != null && val.isNotEmpty && val.length < 6) {
                        return 'Password minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _confirmPasswordController,
                    label: 'Konfirmasi Password Baru',
                    hint: 'Masukkan ulang password baru',
                    prefixIcon: Icons.lock_reset_rounded,
                    obscureText: _obscureConfirmPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                    ),
                    validator: (val) {
                      if (_newPasswordController.text.isNotEmpty) {
                        if (val == null || val.isEmpty) {
                          return 'Konfirmasi password tidak boleh kosong';
                        }
                        if (val != _newPasswordController.text) {
                          return 'Password tidak cocok';
                        }
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 32),

                CustomButton(
                  text: 'Simpan Perubahan',
                  onPressed: _handleSave,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
