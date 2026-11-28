import 'package:flutter/material.dart';

class EducationHeader extends StatelessWidget {
  const EducationHeader({
    super.key,
    required this.phases,
    required this.selectedPhaseGuide,
    required this.isSavedSelected,
    required this.savedCount,
    required this.isLoading,
    required this.onSelectPhase,
    required this.onRefresh,
    required this.onToggleSaved,
  });

  final List<EducationPhaseMeta> phases;
  final int selectedPhaseGuide;
  final bool isSavedSelected;
  final int savedCount;
  final bool isLoading;
  final ValueChanged<int> onSelectPhase;
  final VoidCallback onRefresh;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9F1D47), Color(0xFFCB2458), Color(0xFFE84D78)],
      ),
    ),
    child: Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 64,
          child: CustomPaint(painter: _EducationHeaderWavePainter()),
        ),
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 70),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Image.asset(
                            'assets/images/logo-StuntGuard.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'StuntGuard',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Jember Bebas Stunting',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: isLoading ? null : onRefresh,
                          tooltip: 'Muat ulang artikel',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(42, 42),
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withValues(
                              alpha: .15,
                            ),
                            disabledForegroundColor: Colors.white60,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: .35),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                        const SizedBox(width: 6),
                        Material(
                          color: isSavedSelected
                              ? Colors.white
                              : Colors.white.withValues(alpha: .15),
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: .35),
                            ),
                          ),
                          child: InkWell(
                            onTap: onToggleSaved,
                            customBorder: const StadiumBorder(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.bookmarks_rounded,
                                    size: 17,
                                    color: isSavedSelected
                                        ? const Color(0xFF9F1D47)
                                        : const Color(0xFFFFD84D),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '$savedCount',
                                    style: TextStyle(
                                      color: isSavedSelected
                                          ? const Color(0xFF9F1D47)
                                          : Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Panduan Gizi Keluarga',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD66B),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Text(
                        'Pusat Edukasi 1.000 HPK',
                        style: TextStyle(
                          color: Color(0xFF851735),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pilih fase di bawah untuk menjelajahi kebutuhan & artikel terverifikasi.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (final phase in phases)
                          Expanded(
                            child: _EducationPhaseBubble(
                              phase: phase,
                              isActive:
                                  selectedPhaseGuide == phase.categoryIndex - 1,
                              onTap: () => onSelectPhase(phase.categoryIndex),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _EducationPhaseBubble extends StatelessWidget {
  const _EducationPhaseBubble({
    required this.phase,
    required this.isActive,
    required this.onTap,
  });

  final EducationPhaseMeta phase;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isActive
                ? const LinearGradient(
                    colors: [Color(0xFFFFD84D), Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isActive ? null : Colors.white.withValues(alpha: .35),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .22),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFC8103D), width: 2),
              color: Colors.white,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              phase.assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(phase.icon, color: phase.accent, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          phase.shortLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive
                ? const Color(0xFFFFD84D)
                : Colors.white.withValues(alpha: .92),
          ),
        ),
      ],
    ),
  );
}

class EducationPhaseMeta {
  const EducationPhaseMeta({
    required this.categoryIndex,
    required this.shortLabel,
    required this.pillLabel,
    required this.title,
    required this.subtitle,
    required this.ageTag,
    required this.icon,
    required this.assetPath,
    required this.accent,
    required this.badgeBg,
    required this.gradientStart,
    required this.gradientEnd,
    required this.borderColor,
  });

  final int categoryIndex;
  final String shortLabel;
  final String pillLabel;
  final String title;
  final String subtitle;
  final String ageTag;
  final IconData icon;
  final String assetPath;
  final Color accent;
  final Color badgeBg;
  final Color gradientStart;
  final Color gradientEnd;
  final Color borderColor;
}

class _EducationHeaderWavePainter extends CustomPainter {
  const _EducationHeaderWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final pink = Path()
      ..moveTo(0, height * .29)
      ..cubicTo(
        width * .20,
        height * .72,
        width * .37,
        height * .03,
        width * .58,
        height * .38,
      )
      ..cubicTo(
        width * .74,
        height * .72,
        width * .91,
        height * .31,
        width,
        height * .25,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(pink, Paint()..color = const Color(0xFFFFA8BF));

    final cream = Path()
      ..moveTo(0, height * .66)
      ..cubicTo(
        width * .22,
        height * .96,
        width * .37,
        height * .35,
        width * .58,
        height * .72,
      )
      ..cubicTo(
        width * .77,
        height * 1.03,
        width * .92,
        height * .57,
        width,
        height * .62,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(cream, Paint()..color = const Color(0xFFFFF7F4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
