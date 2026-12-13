import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';

class FishDetailScreen extends StatefulWidget {
  final String scanId;

  const FishDetailScreen({super.key, required this.scanId});

  @override
  State<FishDetailScreen> createState() => _FishDetailScreenState();
}

class _FishDetailScreenState extends State<FishDetailScreen> {
  bool _isSaved = true;

  // Sample data fallback based on scanId
  Map<String, dynamic> _getFishData() {
    if (widget.scanId == 'kerapu-bebek') {
      return {
        'namaLokal': 'Kerapu Bebek',
        'namaLatin': 'Cromileptes altivelis',
        'famili': 'Serranidae',
        'kategori': 'Air Laut',
        'iucnStatus': 'Rentan (VU)',
        'confidence': '97.8% Estimasi AI',
        'panjang': '40 - 70 cm',
        'bobot': '3 - 6 kg',
        'kedalaman': '5 - 40 m',
        'statusBio': 'Konsumsi Utama',
        'deskripsi': 'Dikenal juga sebagai Kerapu Tikus karena bentuk moncongnya yang khas. Merupakan komoditas laut penting dengan habitat terumbu karang tropis.',
        'image': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?auto=format&fit=crop&q=80&w=500',
      };
    } else if (widget.scanId == 'cupang-halfmoon') {
      return {
        'namaLokal': 'Cupang Halfmoon',
        'namaLatin': 'Betta splendens',
        'famili': 'Osphronemidae',
        'kategori': 'Air Tawar',
        'iucnStatus': 'Risiko Rendah (LC)',
        'confidence': '98.5% Estimasi AI',
        'panjang': '5 - 7 cm',
        'bobot': '15 - 30 gr',
        'kedalaman': '0.5 - 2 m',
        'statusBio': 'Budidaya / Hias',
        'deskripsi': 'Spesies ikan air tawar yang memiliki ekor berbentuk setengah lingkaran simetris 180 derajat saat mengembang. Banyak dibudidayakan sebagai ikan hias lokal.',
        'image': 'https://images.unsplash.com/photo-1534043464124-3be32fe000c9?auto=format&fit=crop&q=80&w=500',
      };
    }
    // Default: Arwana Super Red
    return {
      'namaLokal': 'Arwana Super Red',
      'namaLatin': 'Scleropages formosus',
      'famili': 'Osteoglossidae',
      'kategori': 'Air Tawar',
      'iucnStatus': 'Terancam (EN)',
      'confidence': '99.1% Estimasi AI',
      'panjang': '60 - 90 cm',
      'bobot': '4 - 7 kg',
      'kedalaman': '1 - 5 m',
      'statusBio': 'Endemik Kapuas',
      'deskripsi': 'Ikan endemik Indonesia dari Sungai Kapuas, Kalimantan Barat. Memiliki sisik merah pekat bernilai konservasi dan ekonomi tinggi.',
      'image': 'https://images.unsplash.com/photo-1522069169874-c58ec4b76be5?auto=format&fit=crop&q=80&w=500',
    };
  }

  @override
  Widget build(BuildContext context) {
    final fish = _getFishData();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero Image AppBar with floating actions
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    fish['image'],
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.2),
                          Colors.black.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                  // Confidence tag
                  Positioned(
                    top: 50,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.mintGreen.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppColors.mintGreen, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            fish['confidence'],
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
                  // Title in bottom hero
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.mintGreen,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                fish['kategori'],
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                fish['iucnStatus'],
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fish['namaLokal'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          fish['namaLatin'],
                          style: const TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Stats Grid
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('Panjang', fish['panjang']),
                        _buildVerticalDivider(),
                        _buildStatColumn('Bobot', fish['bobot']),
                        _buildVerticalDivider(),
                        _buildStatColumn('Kedalaman', fish['kedalaman']),
                        _buildVerticalDivider(),
                        _buildStatColumn('Status Bio', fish['statusBio'], isAccent: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  const Text(
                    'DESKRIPSI SPESIES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLight,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fish['deskripsi'],
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Taksonomi Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KLASIFIKASI ILMIAH',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textLight,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildTaxonomyRow('Kerajaan', 'Animalia'),
                        _buildTaxonomyRow('Filum', 'Chordata'),
                        _buildTaxonomyRow('Kelas', 'Actinopterygii'),
                        _buildTaxonomyRow('Famili', fish['famili']),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Button (Simpan ke Album)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _isSaved = !_isSaved);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isSaved
                                  ? 'Disimpan ke Album Koleksi'
                                  : 'Dihapus dari Album Koleksi',
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        _isSaved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                        color: _isSaved ? AppColors.mintGreen : Colors.white,
                      ),
                      label: Text(
                        _isSaved ? 'Tersimpan di Album Koleksi' : 'Simpan ke Album Koleksi',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isSaved ? const Color(0xFF0284C7) : AppColors.primaryDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, {bool isAccent = false}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isAccent ? const Color(0xFF0284C7) : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 24,
      color: AppColors.border,
    );
  }

  Widget _buildTaxonomyRow(String rank, String taxon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            rank,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          Text(
            taxon,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

