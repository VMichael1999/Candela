import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme.dart';
import '../../features/tracking/presentation/live_order_bloc.dart';
import 'cd_pressable.dart';

/// Barra flotante del pedido en curso (`.live` en candela-prototipo.html).
class CdLiveOrderBar extends StatelessWidget {
  const CdLiveOrderBar({
    super.key,
    required this.currentPath,
    this.onTap,
  });

  final String currentPath;
  final VoidCallback? onTap;

  static const Set<String> _hiddenPaths = {
    '/splash',
    '/onboarding',
    '/login',
    '/track',
    '/paying',
    '/done',
  };

  static bool shouldHide(String path) {
    if (_hiddenPaths.contains(path)) return true;
    // Ocultar también en la pantalla de detalle del pedido porque
    // tiene su propio dock inferior fijo con botones de acción ("Ayuda" / "Seguir en vivo").
    if (path.startsWith('/order/')) return true;
    return false;
  }

  static const Set<String> _tabPaths = {
    '/home',
    '/orders',
    '/favs',
    '/cupones',
    '/profile',
  };

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return BlocBuilder<LiveOrderBloc, LiveOrderState>(
      builder: (context, state) {
        final isHiddenRoute = shouldHide(currentPath);
        final isTabRoute = _tabPaths.contains(currentPath);
        final visible = state.hasLiveOrder && !isHiddenRoute;
        final order = state.activeOrder;
        final stage = state.currentStage;
        final bottomOffset = isTabRoute ? 100.0 : 26.0;

        return AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          left: 18,
          right: 18,
          bottom: bottomOffset,
          child: IgnorePointer(
            ignoring: !visible,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              curve: const Cubic(0.3, 1.2, 0.4, 1.0),
              offset: visible ? Offset.zero : const Offset(0, 0.35),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: visible ? 1.0 : 0.0,
                child: Material(
                  type: MaterialType.transparency,
                  child: CdPressable(
                    onTap: onTap,
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.only(left: 15, right: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B1718),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.09),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.75),
                            blurRadius: 34,
                            offset: const Offset(0, 18),
                            spreadRadius: -14,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          if (visible)
                            _PulsingLiveDot(color: cd.acc)
                          else
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: cd.acc,
                                shape: BoxShape.circle,
                              ),
                            ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stage.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: cd.style(13.5, FontWeight.w600),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  order != null
                                      ? 'Pedido ${order.code} · ${order.lines.length} ítem'
                                      : 'Pedido CD-1042 · 1 ítem',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: cd.style(11, FontWeight.w400, cd.ink2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            state.dialText,
                            style: cd.style(14, FontWeight.w700, cd.acc).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 11),
                          Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: cd.acc,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Seguir',
                              style: cd.style(
                                12.5,
                                FontWeight.w600,
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PulsingLiveDot extends StatefulWidget {
  const _PulsingLiveDot({required this.color});
  final Color color;

  @override
  State<_PulsingLiveDot> createState() => _PulsingLiveDotState();
}

class _PulsingLiveDotState extends State<_PulsingLiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final t = _pulse.value;
        return SizedBox(
          width: 22,
          height: 22,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 0.8 + 0.45 * t,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.75 - 0.5 * t),
                  ),
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
