import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// 3D flipping memory tile matching the Vibrant Match Duo aesthetic.
class MemoryCardWidget extends StatefulWidget {
  const MemoryCardWidget({
    super.key,
    required this.card,
    required this.isSelected,
    required this.isHintRevealed,
    required this.onTap,
    this.compact = false,
  });

  final MemoryCardItem card;
  final bool isSelected;
  final bool isHintRevealed;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<MemoryCardWidget> createState() => _MemoryCardWidgetState();
}

class _MemoryCardWidgetState extends State<MemoryCardWidget>
    with SingleTickerProviderStateMixin {
  static const List<IconData> _backIcons = [
    Icons.token_rounded,
    Icons.interests_rounded,
    Icons.casino_rounded,
    Icons.star_rounded,
    Icons.videogame_asset_rounded,
    Icons.lock_rounded,
    Icons.diamond_rounded,
    Icons.sports_esports_rounded,
  ];

  bool _isPressed = false;

  bool get _shouldShowFace =>
      widget.card.isFlipped ||
      widget.card.isMatched ||
      widget.isSelected ||
      widget.isHintRevealed;

  @override
  Widget build(BuildContext context) {
    final isMatched = widget.card.isMatched;
    final scale = (widget.isSelected && !isMatched)
        ? 1.03
        : (_isPressed && !_shouldShowFace ? 0.96 : 1.0);

    return GestureDetector(
      onTapDown: (_) {
        if (!_shouldShowFace) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        if (_isPressed) setState(() => _isPressed = false);
      },
      onTapCancel: () {
        if (_isPressed) setState(() => _isPressed = false);
      },
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: _shouldShowFace ? math.pi : 0.0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          builder: (context, angle, child) {
            final isFrontFace = angle >= math.pi / 2;
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateY(angle);

            return Transform(
              transform: transform,
              alignment: Alignment.center,
              child: isFrontFace
                  ? Transform(
                      transform: Matrix4.rotationY(math.pi),
                      alignment: Alignment.center,
                      child: _buildRevealedFace(),
                    )
                  : _buildConcealedBack(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildConcealedBack() {
    final backIcon = _backIcons[widget.card.index % _backIcons.length];
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color(0xFF4B2FE0),
            AppColors.cardBackDark,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF818CF8).withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardLipPrimary,
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -12,
              right: -12,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Container(
              width: widget.compact ? 26 : 30,
              height: widget.compact ? 26 : 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
              child: Icon(
                backIcon,
                color: Colors.white.withValues(alpha: 0.85),
                size: widget.compact ? 16 : 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevealedFace() {
    final isMatched = widget.card.isMatched;
    final matchedByP1 = widget.card.matchedByPlayerId == 1;
    final isSelected = widget.isSelected && !isMatched;
    final isHintOnly = widget.isHintRevealed && !widget.card.isFlipped && !isMatched;

    Color bgTint = AppColors.surfaceContainerLowest;
    Color borderColor = AppColors.outlineVariant.withValues(alpha: 0.45);
    double borderWidth = 1.2;
    List<BoxShadow> shadows = [
      BoxShadow(
        color: AppColors.onSurface.withValues(alpha: 0.08),
        offset: const Offset(0, 3),
        blurRadius: 6,
      ),
    ];

    if (isMatched) {
      final playerColor = matchedByP1 ? AppColors.primary : AppColors.secondary;
      bgTint = Color.alphaBlend(
        playerColor.withValues(alpha: 0.08),
        AppColors.surfaceContainerLowest,
      );
      borderColor = playerColor.withValues(alpha: 0.45);
      borderWidth = 1.8;
    } else if (isSelected) {
      bgTint = Color.alphaBlend(
        AppColors.tertiaryFixed.withValues(alpha: 0.25),
        AppColors.surfaceContainerLowest,
      );
      borderColor = AppColors.tertiaryFixedDim;
      borderWidth = 2.2;
      shadows = [
        BoxShadow(
          color: AppColors.tertiaryFixedDim.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 1,
        ),
      ];
    } else if (isHintOnly) {
      bgTint = Color.alphaBlend(
        AppColors.primaryFixed.withValues(alpha: 0.35),
        AppColors.surfaceContainerLowest,
      );
      borderColor = AppColors.primaryContainer;
      borderWidth = 1.8;
    }

    return Opacity(
      opacity: isMatched ? 0.88 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: bgTint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: shadows,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.card.template.symbol,
                  style: TextStyle(fontSize: widget.compact ? 24 : 28),
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    widget.card.template.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: widget.compact ? 9 : 10,
                      letterSpacing: 0.1,
                      fontWeight: FontWeight.w800,
                      color: isMatched
                          ? (matchedByP1
                              ? AppColors.primary
                              : AppColors.secondary)
                          : (isSelected
                              ? AppColors.tertiary
                              : AppColors.onSurface),
                    ),
                  ),
                ),
              ],
            ),
            if (isMatched)
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: matchedByP1 ? AppColors.primary : AppColors.secondary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 9, color: Colors.white),
                      const SizedBox(width: 2),
                      Text(
                        matchedByP1 ? 'P1' : 'P2',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (isSelected)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixedDim,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'SEÇİLDİ',
                    style: TextStyle(
                      color: AppColors.onTertiaryFixed,
                      fontSize: 7.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
