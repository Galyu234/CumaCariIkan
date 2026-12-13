import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';
import 'package:project_cumacariikan/core/routes/app_routes.dart';
import 'package:project_cumacariikan/core/widgets/custom_button.dart';
import 'package:project_cumacariikan/providers/auth_provider.dart';
import 'package:project_cumacariikan/providers/scan_provider.dart';

class ImagePreviewScreen extends StatefulWidget {
  final String imagePath;

  const ImagePreviewScreen({super.key, required this.imagePath});

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  late String _currentImagePath;
  Uint8List? _imageBytes;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
    _loadImageBytes();
  }

  // # bagian pemuatan bytes gambar pratinjau dan pilih ulang dari galeri
  Future<void> _loadImageBytes() async {
    try {
      final xfile = XFile(_currentImagePath);
      final bytes = await xfile.readAsBytes();
      if (mounted) {
        setState(() => _imageBytes = bytes);
      }
    } catch (e) {
      debugPrint('Error loading image bytes: $e');
    }
  }

  Future<void> _pickAnotherImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (mounted) {
          setState(() {
            _currentImagePath = picked.path;
            _imageBytes = bytes;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking another image: $e');
    }
  }

  // # bagian proses reset state dan kirim gambar ke Gemini AI
  Future<void> _startIdentification() async {
    if (_imageBytes == null) {
      await _loadImageBytes();
    }
    if (!mounted) return;

    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto belum siap atau format tidak terbaca.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final scanProvider = Provider.of<ScanProvider>(context, listen: false);
    final uid = authProvider.currentFirebaseUser?.uid ?? 'guest_user';

    // Reset state scan sebelumnya sebelum memulai analisis baru
    scanProvider.clearCurrentScan();

    setState(() => _isAnalyzing = true);

    final scanResult = await scanProvider.identifyImage(
      rawBytes: _imageBytes!,
      imagePath: _currentImagePath,
      uid: uid,
    );

    if (!mounted) return;
    setState(() => _isAnalyzing = false);

    if (scanResult != null) {
      context.pushReplacement(AppRoutes.scanResult, extra: scanResult.id);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(scanProvider.errorMessage ?? 'Gagal mengidentifikasi gambar. Silakan coba lagi.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Pratinjau Foto',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Image Preview Area
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.mintGreen.withValues(alpha: 0.5), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: _buildPreviewImage(),
                ),
              ),
            ),

            // Controls & Identification Action
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isAnalyzing ? null : () => context.pop(),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Foto Ulang'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isAnalyzing ? null : _pickAnotherImage,
                          icon: const Icon(Icons.photo_library_rounded, size: 16),
                          label: const Text('Ganti Foto'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Identify Button
                  CustomButton(
                    text: _isAnalyzing ? 'Sedang Menganalisis...' : 'Identifikasi Sekarang',
                    icon: Icons.auto_awesome_rounded,
                    isLoading: _isAnalyzing,
                    onPressed: _startIdentification,
                  ),
                  if (_isAnalyzing) ...[
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Menganalisis citra ikan dengan Gemini AI...',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewImage() {
    if (_imageBytes != null) {
      return Image.memory(
        _imageBytes!,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      );
    }
    if (_currentImagePath.startsWith('http://') ||
        _currentImagePath.startsWith('https://') ||
        _currentImagePath.startsWith('blob:')) {
      return Image.network(
        _currentImagePath,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Container(
      color: const Color(0xFF1E293B),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.mintGreen),
      ),
    );
  }
}
