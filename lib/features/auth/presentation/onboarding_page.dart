import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_sparks_halo.dart';

class _OnbSlide {
  const _OnbSlide({
    required this.line1,
    required this.accentLine,
    required this.subtitle,
    required this.asset,
  });

  final String line1;
  final String accentLine;
  final String subtitle;
  final String asset;
}

const List<_OnbSlide> _kSlides = [
  _OnbSlide(
    line1: 'Arma tu sabor,\n',
    accentLine: 'capa por capa',
    subtitle:
        'Elige la carne, súmale pisos y arma la hamburguesa que se te antoje.',
    asset: 'assets/images/s-torre.webp',
  ),
  _OnbSlide(
    line1: 'Carbón de verdad,\n',
    accentLine: 'a 230 °C',
    subtitle:
        'Cada pedido se sella sobre brasa al momento. Nada de plancha ni microondas.',
    asset: 'assets/images/s-parrilla-carne.webp',
  ),
  _OnbSlide(
    line1: 'Mírala salir\n',
    accentLine: 'de la parrilla',
    subtitle:
        'Sigue tu pedido paso a paso y te avisamos apenas esté lista.',
    asset: 'assets/images/s-carne-queso.webp',
  ),
];

/// Pantalla `#s-onb`: bienvenida en 3 láminas con brasas y transición suave.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _index = 0;

  void _next() {
    if (_index < _kSlides.length - 1) {
      setState(() => _index++);
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final slide = _kSlides[_index];

    return Scaffold(
      backgroundColor: cd.splashBg,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v < -180 && _index < _kSlides.length - 1) {
            setState(() => _index++);
          } else if (v > 180 && _index > 0) {
            setState(() => _index--);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CdSparksHalo(sparkCount: 14),
            // .onb-skip
            Positioned(
              top: 56,
              right: 22,
              child: SafeArea(
                bottom: false,
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.5),
                    padding: const EdgeInsets.all(8),
                  ),
                  child: Text(
                    'Saltar',
                    style: cd.style(
                      13.5,
                      FontWeight.w500,
                      Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
            // .onb-copy
            Positioned(
              top: 116,
              left: 30,
              right: 30,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: const Cubic(0.22, 1, 0.3, 1),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey<int>(_index),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: cd.style(
                          30,
                          FontWeight.w700,
                          Colors.white,
                          -0.9,
                          1.18,
                        ),
                        children: [
                          TextSpan(text: slide.line1),
                          TextSpan(
                            text: slide.accentLine,
                            style: cd.style(
                              30,
                              FontWeight.w700,
                              cd.acc,
                              -0.9,
                              1.18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      slide.subtitle,
                      textAlign: TextAlign.center,
                      style: cd.style(
                        14.5,
                        FontWeight.w400,
                        Colors.white.withValues(alpha: 0.55),
                        0,
                        1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // .sp-burger.onb-ph
            Positioned(
              left: 0,
              right: 0,
              bottom: 120,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 520),
                switchInCurve: const Cubic(0.22, 1, 0.3, 1),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.1),
                      end: Offset.zero,
                    ).animate(anim),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.95, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                ),
                child: Center(
                  key: ValueKey<String>(slide.asset),
                  child: SizedBox(
                    width: 380,
                    height: 360,
                    child: Image.asset(
                      slide.asset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            // .onb-foot
            Positioned(
              left: 22,
              right: 22,
              bottom: 30,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _kSlides.length; i++) ...[
                        if (i > 0) const SizedBox(width: 7),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? cd.acc
                                : Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  CdButton(
                    label: _index == _kSlides.length - 1
                        ? 'Comenzar'
                        : 'Siguiente',
                    onTap: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
