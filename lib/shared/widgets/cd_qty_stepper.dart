import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../icons/cd_icon.dart';
import 'cd_pressable.dart';

/// Control `+` en tarjeta de producto que se expande a contador `- q +` (`.add` / `.stp`).
class CdCardStepper extends StatelessWidget {
  const CdCardStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.productName = '',
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String productName;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: anim,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: quantity <= 0
          ? CdPressable(
              key: const ValueKey<String>('add-btn'),
              onTap: onIncrement,
              scale: 0.88,
              semanticLabel: 'Agregar $productName',
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: cd.soft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: CdIcon(
                  'i-plus',
                  size: 17,
                  stroke: 2.2,
                  color: cd.ink,
                ),
              ),
            )
          : Container(
              key: const ValueKey<String>('stp-pill'),
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: cd.soft,
                borderRadius: BorderRadius.circular(17),
                border: cd.softRing,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CdPressable(
                    onTap: onDecrement,
                    scale: 0.86,
                    semanticLabel: 'Quitar uno',
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: CdIcon(
                        'i-minus',
                        size: 15,
                        stroke: 2.6,
                        color: cd.ink,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 19),
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: cd.style(13.5, FontWeight.w600).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CdPressable(
                    onTap: onIncrement,
                    scale: 0.86,
                    semanticLabel: 'Agregar uno',
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: cd.acc,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const CdIcon(
                        'i-plus',
                        size: 15,
                        stroke: 2.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Selector de cantidad para el dock de detalle y las filas del carrito (`.qty` y `.ci .qty`).
class CdQtySelector extends StatelessWidget {
  const CdQtySelector({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.compact = false,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final height = compact ? 36.0 : 58.0;
    final btnSize = compact ? 26.0 : 34.0;
    final iconSize = compact ? 14.0 : 16.0;
    final radius = compact ? 13.0 : 18.0;
    final minWidth = compact ? 18.0 : 22.0;
    final fontSize = compact ? 13.5 : 15.0;

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 6),
      decoration: BoxDecoration(
        color: cd.soft,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: cd.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CdPressable(
            onTap: onDecrement,
            scale: 0.9,
            semanticLabel: 'Menos',
            child: SizedBox(
              width: btnSize,
              height: btnSize,
              child: Center(
                child: CdIcon(
                  'i-minus',
                  size: iconSize,
                  stroke: 2.4,
                  color: cd.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: cd.style(fontSize, FontWeight.w600),
            ),
          ),
          const SizedBox(width: 4),
          CdPressable(
            onTap: onIncrement,
            scale: 0.9,
            semanticLabel: 'Más',
            child: SizedBox(
              width: btnSize,
              height: btnSize,
              child: Center(
                child: CdIcon(
                  'i-plus',
                  size: iconSize,
                  stroke: 2.4,
                  color: cd.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
