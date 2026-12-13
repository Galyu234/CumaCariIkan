import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';
import 'package:project_cumacariikan/core/routes/app_routes.dart';
import 'package:project_cumacariikan/core/utils/image_helper.dart';
import 'package:project_cumacariikan/core/widgets/empty_state.dart';
import 'package:project_cumacariikan/models/scan_model.dart';
import 'package:project_cumacariikan/providers/scan_provider.dart';

class ScanResultScreen extends StatelessWidget {
  final String scanId;

  const ScanResultScreen({super.key, required this.scanId});

  // # bagian pengambilan data hasil identifikasi dan fallback jika kosong
  @override
  Widget build(BuildContext context) {
    final scanProvider = Provider.of<ScanProvider>(context);
    final ScanModel? scanModel = scanProvider.getScanById(scanId);

    // Jika scan tidak ditemukan, tampilkan error state
    if (scanModel == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
            onPressed: () => context.go(AppRoutes.home),
          ),
          title: const Text(
            'Hasil Identifikasi AI',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EmptyState(
                icon: Icons.search_off_rounded,
                message: 'Data hasil identifikasi tidak ditemukan.\nSilakan lakukan pemindaian ulang.',
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_rounded, size: 18),
                label: const Text('Kembali ke Beranda'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mintGreen,
                  foregroundColor: AppColors.primaryDark,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Ambil image bytes dari cache
    final imageBytes = scanProvider.getImageBytesForScan(scanModel.id) ??
        scanProvider.lastScanImageBytes;

    final isFav = scanProvider.isFavorite(scanModel.id);
    final isNotFish = scanModel.isNotFish;
    final isUncertain = scanModel.isUncertain;

    // Confidence score display
    final confidenceScore = scanModel.confidencePercentage != null
        ? '${scanModel.confidencePercentage!.toStringAsFixed(1)}%'
        : scanModel.confidenceLabel;

    // Habitat label
    String habitatDisplay;
    switch (scanModel.habitat) {
      case 'Freshwater':
        habitatDisplay = 'Air Tawar';
        break;
      case 'Saltwater':
        habitatDisplay = 'Air Laut';
        break;
      case 'Brackish':
        habitatDisplay = 'Air Payau';
        break;
      default:
        habitatDisplay = scanModel.habitat ?? 'Tidak tersedia';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: const Text(
          'Hasil Identifikasi AI',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // # bagian tampilan status, foto ikan, dan persentase keyakinan AI
            // Status Notification Banner
            _buildStatusBanner(scanModel.status),
            const SizedBox(height: 16),

            // Image Card with badge
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildImage(scanModel.imageUrl, imageBytes),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.mintGreen.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppColors.mintGreen, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            'Keyakinan AI: $confidenceScore',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mintGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (isNotFish) ...[
              // Not Fish Card
              _buildNotFishCard(scanModel.description),
            ] else ...[
              // Species Title & Taxonomy Card
              _buildSpeciesInfoCard(scanModel, habitatDisplay, isUncertain),
              const SizedBox(height: 16),

              // Description Card
              _buildSectionCard(
                title: 'DESKRIPSI IKAN',
                child: Text(
                  scanModel.description ?? 'Informasi belum tersedia',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Physical Traits
              if (scanModel.physicalTraits.isNotEmpty) ...[
                _buildSectionCard(
                  title: 'KARAKTERISTIK FISIK',
                  child: Column(
                    children: scanModel.physicalTraits.map((trait) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(color: AppColors.secondaryTeal, fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                trait,
                                style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Ecological Data (Distribution, Size, Conservation)
              _buildSectionCard(
                title: 'INFORMASI EKOLOGI & SPESIES',
                child: Column(
                  children: [
                    _buildInfoRow('Persebaran Geografis', scanModel.distribution),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Ukuran Umum Spesies', scanModel.typicalSize),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Status Konservasi', scanModel.conservationStatus),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Interesting Facts
              if (scanModel.interestingFacts.isNotEmpty) ...[
                _buildSectionCard(
                  title: 'FAKTA MENARIK',
                  child: Column(
                    children: scanModel.interestingFacts.map((fact) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded, color: AppColors.warning, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                fact,
                                style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],

            // # bagian tombol simpan ke album favorit dan scan lagi
            // Action Buttons
            Row(
              children: [
                if (!isNotFish) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        scanProvider.toggleFavorite(scanModel.id);
                        final nowFav = scanProvider.isFavorite(scanModel.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              nowFav
                                  ? 'Berhasil disimpan ke album koleksi!'
                                  : 'Dihapus dari album koleksi',
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        isFav ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                        size: 18,
                        color: isFav ? AppColors.mintGreen : Colors.white,
                      ),
                      label: Text(isFav ? 'Tersimpan' : 'Simpan ke Album'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isFav ? const Color(0xFF0284C7) : AppColors.primaryDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.pushReplacement(AppRoutes.scanner),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Scan Lagi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryDark,
                      side: const BorderSide(color: AppColors.primaryDark, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String url, Uint8List? bytes) {
    return ImageHelper.buildImage(
      imageUrl: url,
      memoryBytes: bytes,
      fit: BoxFit.cover,
      fallback: Container(
        color: AppColors.primaryDark,
        child: const Center(
          child: Icon(Icons.phishing_rounded, color: AppColors.mintGreen, size: 48),
        ),
      ),
    );
  }

  Widget _buildStatusBanner(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    String title;

    switch (status) {
      case 'FISH_IDENTIFIED':
        bgColor = const Color(0xFFE0F2FE);
        textColor = const Color(0xFF0369A1);
        icon = Icons.verified_rounded;
        title = 'Spesies Berhasil Dikenali';
        break;
      case 'UNCERTAIN':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        icon = Icons.help_outline_rounded;
        title = 'Hasil Identifikasi Belum Pasti';
        break;
      default:
        bgColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        icon = Icons.cancel_outlined;
        title = 'Objek Terdeteksi Bukan Ikan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFishCard(String? description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: 40),
          const SizedBox(height: 12),
          const Text(
            'Objek Bukan Spesies Ikan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            description ??
                'Model AI mendeteksi bahwa objek utama dalam gambar ini bukan merupakan ikan. Pastikan gambar memuat seluruh tubuh ikan dengan pencahayaan yang cukup untuk hasil yang optimal.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeciesInfoCard(ScanModel scanModel, String habitatDisplay, bool isUncertain) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scanModel.commonName ?? 'Tidak Diketahui',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      scanModel.scientificName ?? 'Nama ilmiah belum tersedia',
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  habitatDisplay,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Famili: ',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              Text(
                scanModel.family ?? 'Informasi belum tersedia',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textLight,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value ?? 'Informasi belum tersedia',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
