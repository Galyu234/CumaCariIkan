import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Informasi Model AI',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // # bagian informasi model AI aktif
          // Model AI Aktif
          _buildInfoCard(
            header: 'MODEL AI AKTIF',
            headerIcon: Icons.auto_awesome_rounded,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.mintGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.psychology_rounded,
                    color: AppColors.mintGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gemini Multi-Model AI (Auto-Fallback)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Aktif & Terhubung',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0369A1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // # bagian spesifikasi teknis dan kemampuan Gemini AI
          // Spesifikasi
          _buildInfoCard(
            header: 'SPESIFIKASI',
            headerIcon: Icons.info_outline_rounded,
            child: Column(
              children: [
                _buildSpecRow('Tipe Model', 'Large Multimodal Model (LMM)'),
                const Divider(height: 16, color: AppColors.divider),
                _buildSpecRow('Penyedia', 'Google AI / Firebase AI Logic'),
                const Divider(height: 16, color: AppColors.divider),
                _buildSpecRow('Format Input', 'Teks + Gambar (Multimodal)'),
                const Divider(height: 16, color: AppColors.divider),
                _buildSpecRow('Format Output', 'JSON Terstruktur'),
                const Divider(height: 16, color: AppColors.divider),
                _buildSpecRow('Bahasa Respons', 'Bahasa Indonesia'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kemampuan
          _buildInfoCard(
            header: 'KEMAMPUAN',
            headerIcon: Icons.star_outline_rounded,
            child: Column(
              children: [
                _buildCapabilityItem(
                  Icons.phishing_rounded,
                  'Identifikasi spesies ikan dari gambar foto',
                ),
                const SizedBox(height: 10),
                _buildCapabilityItem(
                  Icons.science_outlined,
                  'Analisis taksonomi: nama umum, nama ilmiah, famili',
                ),
                const SizedBox(height: 10),
                _buildCapabilityItem(
                  Icons.water_drop_outlined,
                  'Klasifikasi habitat: air tawar, air laut, air payau',
                ),
                const SizedBox(height: 10),
                _buildCapabilityItem(
                  Icons.check_circle_outline_rounded,
                  'Estimasi keyakinan AI dalam persentase (%)',
                ),
                const SizedBox(height: 10),
                _buildCapabilityItem(
                  Icons.block_rounded,
                  'Deteksi objek non-ikan untuk menghindari kesalahan identifikasi',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Footer
          const Center(
            child: Text(
              'Model AI tidak dapat diubah oleh pengguna.\nVersi model dikelola oleh CumaCariIkan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textLight,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String header,
    required IconData headerIcon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(headerIcon, size: 14, color: AppColors.secondaryTeal),
              const SizedBox(width: 6),
              Text(
                header,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCapabilityItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: AppColors.secondaryTeal),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
