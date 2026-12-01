import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_sparks_halo.dart';

/// Pantalla `#s-splash`: logo de Candela, halo de brasa y torre de hamburguesa.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.autoNavigate = true,
  });

  final bool autoNavigate;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    if (widget.autoNavigate) {
      _timer = Timer(const Duration(milliseconds: 2100), () {
        if (mounted) {
          context.go('/onboarding');
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.splashBg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _timer?.cancel();
          context.go('/onboarding');
        },
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            const CdSparksHalo(sparkCount: 20),
            // .sp-head
            Positioned(
              top: 124,
              left: 24,
              right: 24,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) {
                  final t1 = CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.08, 0.72, curve: Cubic(0.22, 1, 0.3, 1)),
                  ).value;
                  final t2 = CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.18, 0.82, curve: Cubic(0.22, 1, 0.3, 1)),
                  ).value;
                  final t3 = CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.28, 0.92, curve: Cubic(0.22, 1, 0.3, 1)),
                  ).value;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: t1,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - t1)),
                          child: CdIcon(
                            'a-mark',
                            width: 92,
                            height: 74,
                            color: cd.acc,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: t2,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - t2)),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 5.6),
                            child: Text(
                              'CANDELA',
                              textAlign: TextAlign.center,
                              style: cd.style(
                                40,
                                FontWeight.w700,
                                Colors.white,
                                5.6,
                                1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Opacity(
                        opacity: t3,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - t3)),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: cd.style(
                                16.5,
                                FontWeight.w500,
                                Colors.white.withValues(alpha: 0.62),
                                0,
                                1.5,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Hamburguesas a la parrilla,\n',
                                ),
                                TextSpan(
                                  text: 'al toque.',
                                  style: cd.style(
                                    16.5,
                                    FontWeight.w700,
                                    cd.acc,
                                    0,
                                    1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // .sp-burger
            Positioned(
              left: 0,
              right: 0,
              bottom: -34,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, child) {
                  final t = CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.25, 1.0, curve: Cubic(0.22, 1, 0.3, 1)),
                  ).value;
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 60 * (1 - t)),
                      child: Transform.scale(
                        scale: 0.94 + 0.06 * t,
                        child: child,
                      ),
                    ),
                  );
                },
                child: Center(
                  child: SizedBox(
                    width: 430,
                    child: Image.asset(
                      'assets/images/s-torre.webp',
                      fit: BoxFit.contain,
                    ),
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
