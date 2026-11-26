import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tactile arcade button with a solid bottom lip that compresses on press.
class TactileArcadeButton extends StatefulWidget {
  const TactileArcadeButton({
    super.key,
    required this.onTap,
    required this.child,
    this.backgroundColor = AppColors.primary,
    this.lipColor = AppColors.onPrimaryFixed,
    this.borderColor,
    this.borderRadius = 16,
    this.lipHeight = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.gradient,
    this.enabled = true,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color backgroundColor;
  final Color lipColor;
  final Color? borderColor;
  final double borderRadius;
  final double lipHeight;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final bool enabled;

  @override
  State<TactileArcadeButton> createState() => _TactileArcadeButtonState();
}

class _TactileArcadeButtonState extends State<TactileArcadeButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    final offset = _pressed ? widget.lipHeight * 0.75 : 0.0;
    final shadowSpread = _pressed ? 1.0 : widget.lipHeight;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: active ? widget.onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: active ? 1.0 : 0.5,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          transform: Matrix4.translationValues(0, offset, 0),
          decoration: BoxDecoration(
            color: widget.gradient == null ? widget.backgroundColor : null,
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: widget.borderColor != null
                ? Border.all(color: widget.borderColor!, width: 1.2)
                : null,
            boxShadow: [
              BoxShadow(
                color: widget.lipColor,
                offset: Offset(0, shadowSpread),
                blurRadius: 0,
              ),
            ],
          ),
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Square tactile icon button used in top app bars and utility toolbars.
class TactileIconButton extends StatelessWidget {
  const TactileIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor = AppColors.onSurface,
    this.backgroundColor = AppColors.surfaceContainerLowest,
    this.size = 40,
    this.iconSize = 20,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color iconColor;
  final Color backgroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final btn = TactileArcadeButton(
      onTap: onTap,
      backgroundColor: backgroundColor,
      lipColor: AppColors.outlineVariant,
      borderRadius: 12,
      lipHeight: 2.5,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}
