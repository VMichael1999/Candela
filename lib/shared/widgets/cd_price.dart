import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';

/// Precio con prefijo `S/` en color acento (`.price` y `.dt-price` en el prototipo).
class CdPrice extends StatelessWidget {
  const CdPrice({
    super.key,
    required this.amount,
    this.fontSize = 21,
    this.currencySize = 11.5,
    this.currencyOffset = 2,
    this.color,
  });

  final num amount;
  final double fontSize;
  final double currencySize;
  final double currencyOffset;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          offset: Offset(0, currencyOffset),
          child: Text(
            'S/',
            style: cd.style(
              currencySize,
              FontWeight.w700,
              cd.acc,
              0,
              1.0,
            ),
          ),
        ),
        const SizedBox(width: 1.5),
        Text(
          CdFormatters.sol(amount),
          style: cd.style(
            fontSize,
            FontWeight.w700,
            color ?? cd.ink,
            -fontSize * 0.03,
            1.0,
          ),
        ),
      ],
    );
  }
}

/// Animación vertical al cambiar texto o número (`function roll(el, html)` del prototipo).
class RollingText extends StatelessWidget {
  const RollingText({
    super.key,
    required this.valueKey,
    required this.child,
  });

  final String valueKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (widget, animation) {
        final isIncoming = widget.key == ValueKey<String>(valueKey);
        final offsetTween = Tween<Offset>(
          begin: isIncoming ? const Offset(0, 0.35) : const Offset(0, -0.35),
          end: Offset.zero,
        );
        return SlideTransition(
          position: offsetTween.animate(animation),
          child: FadeTransition(
            opacity: animation,
            child: widget,
          ),
        );
      },
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>(valueKey),
        child: child,
      ),
    );
  }
}
