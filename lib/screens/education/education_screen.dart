import 'package:flutter/material.dart';

import '../../models/informasi.dart';
import '../../services/education_bookmark_service.dart';
import '../../services/informasi_service.dart';
import '../../theme/sg_theme.dart';
import 'widgets/education_header.dart';
import 'informasi_detail_screen.dart';

class EducationScreen extends StatefulWidget {
  EducationScreen({
    super.key,
    required this.isActive,
    InformasiService? informationService,
    EducationBookmarkService? bookmarkService,
  }) : informationService = informationService ?? InformasiService(),
       bookmarkService = bookmarkService ?? EducationBookmarkService();

  final bool isActive;
  final InformasiService informationService;
  final EducationBookmarkService bookmarkService;

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  // 0 = Semua artikel, 1 = Balita, 2 = T1, 3 = T2, 4 = T3, 5 = Tersimpan
  int _selectedCategory = 0;
  int _selectedPhaseGuide = 0;

  List<Informasi> _articles = const [];
  String? _error;
  bool _loading = true;
  bool _loadingBookmarks = true;
  final Set<String> _bookmarkedIds = {};
  final List<Informasi> _savedArticles = [];
  final Set<String> _bookmarkingIds = {};
  String? _bookmarkError;

  /// Jumlah artikel pendamping (di luar artikel utama) per halaman.

  /// Jumlah artikel pendamping yang tampil di mode "Semua".

  static const List<EducationPhaseMeta> _phaseMetas = [
    EducationPhaseMeta(
      categoryIndex: 1,
      shortLabel: 'Balita',
      pillLabel: 'Gizi Balita',
      title: 'Gizi & Pertumbuhan Balita',
      subtitle: 'ASI Eksklusif, MPASI Protein Hewani & Kurva KMS',
      ageTag: '0–59 Bulan',
      icon: Icons.child_care_rounded,
      assetPath: 'assets/images/education/phase_balita.jpg',
      accent: Color(0xFF0F766E),
      badgeBg: Color(0xFFCCFBF1),
      gradientStart: Color(0xFFE6FAF3),
      gradientEnd: Color(0xFFF4FCF9),
      borderColor: Color(0xFFA7F3D0),
    ),
    EducationPhaseMeta(
      categoryIndex: 2,
      shortLabel: 'Trim 1',
      pillLabel: 'Trimester 1',
      title: 'Ibu Hamil Trimester 1',
      subtitle: 'Organogenesis, Asam Folat 600 mcg & Anti-Mual',
      ageTag: 'Minggu 1–12',
      icon: Icons.spa_rounded,
      assetPath: 'assets/images/education/phase_trim1.jpg',
      accent: Color(0xFFB45309),
      badgeBg: Color(0xFFFEF3C7),
      gradientStart: Color(0xFFFEF6DC),
      gradientEnd: Color(0xFFFFFBF0),
      borderColor: Color(0xFFFDE68A),
    ),
    EducationPhaseMeta(
      categoryIndex: 3,
      shortLabel: 'Trim 2',
      pillLabel: 'Trimester 2',
      title: 'Ibu Hamil Trimester 2',
      subtitle: 'Cegah Anemia (TTD), Kalsium Tulang & Kalori +300',
      ageTag: 'Minggu 13–27',
      icon: Icons.favorite_rounded,
      assetPath: 'assets/images/education/phase_trim2.jpg',
      accent: Color(0xFF0369A1),
      badgeBg: Color(0xFFE0F2FE),
      gradientStart: Color(0xFFE5F4FD),
      gradientEnd: Color(0xFFF5FAFF),
      borderColor: Color(0xFFBAE6FD),
    ),
    EducationPhaseMeta(
      categoryIndex: 4,
      shortLabel: 'Trim 3',
      pillLabel: 'Trimester 3',
      title: 'Ibu Hamil Trimester 3',
      subtitle: 'Pematangan Otak (DHA), Protein +30g & Persiapan ASI',
      ageTag: 'Minggu 28–40',
      icon: Icons.psychology_rounded,
      assetPath: 'assets/images/education/phase_trim3.jpg',
      accent: SG.primary,
      badgeBg: SG.pale,
      gradientStart: Color(0xFFFCE8EE),
      gradientEnd: Color(0xFFFFF6F8),
      borderColor: Color(0xFFF4C6D4),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadArticles();
    _loadBookmarks();
  }

  @override
  void didUpdateWidget(covariant EducationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _loadArticles();
      _loadBookmarks();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadArticles() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final articles = await widget.informationService.fetchArticles();
      if (!mounted) return;
      setState(() {
        _articles = articles;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      _loadingBookmarks = true;
      _bookmarkError = null;
    });
    try {
      final articles = await widget.bookmarkService.list();
      if (!mounted) return;
      setState(() {
        _savedArticles
          ..clear()
          ..addAll(articles);
        _bookmarkedIds
          ..clear()
          ..addAll(articles.map((article) => article.id));
        _loadingBookmarks = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Gagal membaca artikel edukasi tersimpan: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _bookmarkError =
            'Artikel tersimpan belum dapat dibaca. Silakan coba lagi.';
        _loadingBookmarks = false;
      });
    }
  }

  Future<void> _refreshEducation() async {
    await Future.wait([_loadArticles(), _loadBookmarks()]);
  }

  /// Menentukan container untuk sebuah artikel berdasarkan kategori & judul.
  /// 1 = Balita, 2 = Trimester 1, 3 = Trimester 2, 4 = Trimester 3.
  /// Mengembalikan null bila artikel bukan untuk balita / ibu hamil
  /// trimester 1–3, sehingga tidak ditampilkan di halaman edukasi ini.
  int? _resolvePhaseIndex(Informasi article) {
    final combined = '${article.kategori} ${article.judul}'.toLowerCase();

    if (RegExp(r'trimester[\s_-]*(3|iii)\b|trim[\s_-]*3\b')
        .hasMatch(combined)) {
      return 4;
    }
    if (RegExp(r'trimester[\s_-]*(2|ii)\b|trim[\s_-]*2\b').hasMatch(combined)) {
      return 3;
    }
    if (RegExp(r'trimester[\s_-]*(1|i)\b|trim[\s_-]*1\b').hasMatch(combined) ||
        combined.contains('awal kehamilan')) {
      return 2;
    }
    if (RegExp(r'balita|bayi|anak|mpasi|stunting|tumbuh kembang|\basi\b')
        .hasMatch(combined)) {
      return 1;
    }
    return null;
  }

  /// Jumlah artikel database yang termasuk 4 kategori edukasi.

  /// Artikel nyata dari database untuk satu fase.

  EducationPhaseMeta _metaFor(int phaseIndex) => _phaseMetas.firstWhere(
    (m) => m.categoryIndex == phaseIndex,
    orElse: () => _phaseMetas.first,
  );

  void _selectStoryPhase(int phaseIdx) {
    setState(() {
      _selectedPhaseGuide = phaseIdx - 1;
      _selectedCategory = _selectedCategory == phaseIdx ? 0 : phaseIdx;
    });
  }

  void _selectCategory(int index) {
    setState(() {
      _selectedCategory = index;
      if (index >= 1 && index <= 4) {
        _selectedPhaseGuide = index - 1;
      }
    });
  }

  Future<void> _toggleBookmark(Informasi article) async {
    if (!_bookmarkingIds.add(article.id)) return;
    setState(() {});
    try {
      if (_bookmarkedIds.contains(article.id)) {
        await widget.bookmarkService.remove(article.id);
      } else {
        await widget.bookmarkService.save(article);
      }
      await _loadBookmarks();
    } catch (error, stackTrace) {
      debugPrint('Gagal memperbarui artikel edukasi tersimpan: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Perubahan simpanan belum berhasil. Silakan coba lagi.',
            ),
          ),
        );
      }
    } finally {
      _bookmarkingIds.remove(article.id);
      if (mounted) setState(() {});
    }
  }

  void _openArticle(Informasi article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InformasiDetailScreen(
          article: article,
          informationService: widget.informationService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final source = _selectedCategory == 5
        ? _savedArticles
        : _articles.where(
            (a) => _selectedCategory == 0
                ? _resolvePhaseIndex(a) != null
                : _resolvePhaseIndex(a) == _selectedCategory,
          );
    final visibleArticles = source.toList();

    return ColoredBox(
      color: const Color(0xFFFFF7F4),
      child: RefreshIndicator(
        color: SG.primary,
        onRefresh: _refreshEducation,
        child: ListView(
          key: const PageStorageKey('education-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 120 + bottomInset),
          children: [
            EducationHeader(
              phases: _phaseMetas,
              selectedPhaseGuide: _selectedPhaseGuide,
              isSavedSelected: _selectedCategory == 5,
              savedCount: _bookmarkedIds.length,
              isLoading: _loading,
              onSelectPhase: _selectStoryPhase,
              onRefresh: _loadArticles,
              onToggleSaved: () =>
                  _selectCategory(_selectedCategory == 5 ? 0 : 5),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      const Text(
                        'Kategori Edukasi',
                        style: TextStyle(
                          color: Color(0xFF222629),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _educationFilter('Semua', 0),
                            for (final meta in _phaseMetas)
                              _educationFilter(
                                meta.pillLabel,
                                meta.categoryIndex,
                              ),
                            _educationFilter('Tersimpan', 5),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Text(
                            _selectedCategory == 5
                                ? 'Artikel Tersimpan'
                                : _selectedCategory == 0
                                ? 'Artikel Edukasi'
                                : _metaFor(_selectedCategory).title,
                            style: const TextStyle(
                              color: Color(0xFF222629),
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5,
                            ),
                          ),
                          Text(
                            _loading
                                ? 'Memuat artikel...'
                                : '${visibleArticles.length} artikel',
                            style: const TextStyle(
                              color: Color(0xFF725C62),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if ((_loading && _selectedCategory != 5) ||
                          (_loadingBookmarks && _selectedCategory == 5))
                        const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFC8103D),
                            ),
                          ),
                        )
                      else if (_selectedCategory == 5 && _bookmarkError != null)
                        _buildBookmarkErrorBanner()
                      else if (_selectedCategory != 5 && _error != null)
                        _buildErrorBanner()
                      else if (visibleArticles.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Belum ada artikel yang sesuai. Coba kategori atau kata kunci lainnya.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF725C62),
                              fontSize: 13,
                            ),
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 600 ? 3 : 2;
                            final ratio = constraints.maxWidth < 360
                                ? .69
                                : .72;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: visibleArticles.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: ratio,
                                  ),
                              itemBuilder: (context, index) {
                                final article = visibleArticles[index];
                                final phase = _resolvePhaseIndex(article) ?? 1;
                                return _buildEducationArticleCard(
                                  article,
                                  _metaFor(phase),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _educationFilter(String label, int index) {
    final selected = _selectedCategory == index;
    final color = index >= 1 && index <= 4
        ? _metaFor(index).accent
        : const Color(0xFFC8103D);
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: Material(
        color: selected ? color : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? color : const Color(0xFFEDE8EC)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => _selectCategory(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF222629),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEducationArticleCard(
    Informasi article,
    EducationPhaseMeta meta,
  ) {
    final bookmarked = _bookmarkedIds.contains(article.id);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openArticle(article),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ArticleCoverImage(
                    thumbnailUrl: article.thumbnailUrl,
                    meta: meta,
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: meta.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        meta.shortLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: bookmarked
                            ? 'Hapus simpanan'
                            : 'Simpan artikel',
                        onPressed: () => _toggleBookmark(article),
                        icon: Icon(
                          bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: const Color(0xFFC8103D),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.kategori,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: meta.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        article.judul,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF222629),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 14,
                          color: Color(0xFFC8103D),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            article.createdAt != null
                                ? _formatArticleDate(article.createdAt!)
                                : 'Baca selengkapnya',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF725C62),
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Color(0xFFC8103D),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // RINGKASAN KEBUTUHAN HARIAN
  // ---------------------------------------------------------------------------
  // ---------------------------------------------------------------------------
  // CONTAINER ARTIKEL
  // ---------------------------------------------------------------------------
  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: SG.pale,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF4C6D4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: SG.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Artikel terbaru belum bisa dimuat. ${_error ?? ''}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: SG.ink, fontSize: 11, height: 1.35),
            ),
          ),
          TextButton(onPressed: _loadArticles, child: const Text('Coba lagi')),
        ],
      ),
    );
  }

  Widget _buildBookmarkErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: SG.pale,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF4C6D4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bookmarks_outlined, color: SG.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _bookmarkError!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: SG.ink, fontSize: 11, height: 1.35),
            ),
          ),
          TextButton(onPressed: _loadBookmarks, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

/// Menampilkan foto asli artikel dari database (`thumbnailUrl`),
/// dan otomatis jatuh ke ilustrasi fase bawaan jika kosong atau gagal dimuat.
class _ArticleCoverImage extends StatelessWidget {
  const _ArticleCoverImage({required this.thumbnailUrl, required this.meta});

  final String? thumbnailUrl;
  final EducationPhaseMeta meta;

  @override
  Widget build(BuildContext context) {
    final hasNetworkImage =
        thumbnailUrl != null && thumbnailUrl!.trim().isNotEmpty;

    if (!hasNetworkImage) return _buildFallbackAsset();

    return Image.network(
      thumbnailUrl!,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => _buildFallbackAsset(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _buildFallbackAsset(),
    );
  }

  Widget _buildFallbackAsset() {
    return Image.asset(
      meta.assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(
        color: meta.badgeBg,
        child: Center(child: Icon(meta.icon, color: meta.accent, size: 34)),
      ),
    );
  }
}

String _formatArticleDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
