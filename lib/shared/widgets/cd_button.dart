import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../icons/cd_icon.dart';
import 'cd_pressable.dart';

/// Botón principal o suave de Candela (`.btn`, `.btn.acc`, `.btn.soft`).
class CdButton extends StatelessWidget {
  const CdButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.leading,
    this.soft = false,
    this.height = 58,
    this.borderRadius = 18,
    this.fontSize = 15.5,
    this.expand = true,
    this.padding,
  });

  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final Widget? leading;
  final bool soft;
  final double height;
  final double borderRadius;
  final double fontSize;
  final bool expand;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final disabled = onTap == null;
    final bg = soft ? cd.soft : cd.acc;
    final fg = soft ? cd.ink : Colors.white;

    return Opacity(
      opacity: disabled ? 0.42 : 1.0,
      child: CdPressable(
        onTap: onTap,
        scale: 0.976,
        child: Container(
          width: expand ? double.infinity : null,
          height: height,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 10),
              ] else if (icon != null) ...[
                CdIcon(icon!, size: 19, stroke: 1.9, color: fg),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: cd.style(fontSize, FontWeight.w600, fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón circular de 42x42 (`.rnd`, `.rnd.on`, `.rnd.ring`, `.bdg`).
class CdRoundButton extends StatelessWidget {
  const CdRoundButton({
    super.key,
    required this.icon,
    this.onTap,
    this.active = false,
    this.ring = false,
    this.size = 42,
    this.iconSize = 22,
    this.badgeCount = 0,
    this.semanticLabel,
  });

  final String icon;
  final VoidCallback? onTap;
  final bool active;
  final bool ring;
  final double size;
  final double iconSize;
  final int badgeCount;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final bg = active ? cd.accSoft : cd.soft;
    final fg = active ? cd.acc : cd.ink;

    return CdPressable(
      onTap: onTap,
      scale: 0.92,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: ring ? cd.softRing : null,
              ),
              alignment: Alignment.center,
              child: CdIcon(
                icon,
                size: iconSize,
                color: fg,
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -2,
                right: -2,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Container(
                    key: ValueKey<int>(badgeCount),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: cd.acc,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: cd.style(10.5, FontWeight.w600, Colors.white, 0, 1.1),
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
