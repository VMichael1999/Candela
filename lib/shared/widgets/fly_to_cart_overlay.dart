import 'dart:ui';
import 'package:flutter/material.dart';
import '../../domain/models/burger_product.dart';
import 'cd_burger_art.dart';

/// Controlador global para disparar el vuelo de la hamburguesa al carrito (`flyToCart`).
class FlyToCartController extends ChangeNotifier {
  final GlobalKey cartButtonKey = GlobalKey(debugLabel: 'hm-cart-btn');

  FlyRequest? _activeRequest;
  FlyRequest? get activeRequest => _activeRequest;

  int _cartBounceTick = 0;
  int get cartBounceTick => _cartBounceTick;

  void fly({
    required GlobalKey sourceKey,
    required BurgerProduct product,
    VoidCallback? onComplete,
  }) {
    final srcContext = sourceKey.currentContext;
    final dstContext = cartButtonKey.currentContext;
    if (srcContext == null) {
      onComplete?.call();
      return;
    }

    final srcBox = srcContext.findRenderObject() as RenderBox?;
    if (srcBox == null || !srcBox.hasSize) {
      onComplete?.call();
      return;
    }

    final srcPos = srcBox.localToGlobal(Offset.zero);
    final srcSize = srcBox.size;

    Offset dstCenter = const Offset(360, 86);
    if (dstContext != null) {
      final dstBox = dstContext.findRenderObject() as RenderBox?;
      if (dstBox != null && dstBox.hasSize) {
        final dstPos = dstBox.localToGlobal(Offset.zero);
        if (dstPos.dy > 20) {
          dstCenter = dstPos + Offset(dstBox.size.width / 2, dstBox.size.height / 2);
        }
      }
    }

    _activeRequest = FlyRequest(
      product: product,
      startRect: srcPos & srcSize,
      targetCenter: dstCenter,
      onComplete: () {
        _activeRequest = null;
        _cartBounceTick++;
        notifyListeners();
        onComplete?.call();
      },
    );
    notifyListeners();
  }
}

class FlyRequest {
  const FlyRequest({
    required this.product,
    required this.startRect,
    required this.targetCenter,
    required this.onComplete,
  });

  final BurgerProduct product;
  final Rect startRect;
  final Offset targetCenter;
  final VoidCallback onComplete;
}

class FlyToCartOverlay extends StatefulWidget {
  const FlyToCartOverlay({
    super.key,
    required this.controller,
  });

  final FlyToCartController controller;

  @override
  State<FlyToCartOverlay> createState() => _FlyToCartOverlayState();
}

class _FlyToCartOverlayState extends State<FlyToCartOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  FlyRequest? _current;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          final done = _current?.onComplete;
          setState(() => _current = null);
          done?.call();
        }
      });
    widget.controller.addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    final req = widget.controller.activeRequest;
    if (req != null && req != _current) {
      setState(() => _current = req);
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final req = _current;
    if (req == null) return const SizedBox.shrink();

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, child) {
          final t = const Cubic(0.45, 0.05, 0.3, 1.0).transform(_anim.value);
          final startCenter = req.startRect.center;
          final dx = req.targetCenter.dx - startCenter.dx;
          final dy = req.targetCenter.dy - startCenter.dy;

          double curDx;
          double curDy;
          double scale;
          double opacity;

          if (t < 0.45) {
            final u = t / 0.45;
            curDx = lerpDouble(0, dx * 0.45, u)!;
            curDy = lerpDouble(0, dy * 0.18 - 54, u)!;
            scale = lerpDouble(1.0, 0.68, u)!;
            opacity = lerpDouble(1.0, 0.96, u)!;
          } else {
            final u = (t - 0.45) / 0.55;
            curDx = lerpDouble(dx * 0.45, dx, u)!;
            curDy = lerpDouble(dy * 0.18 - 54, dy, u)!;
            scale = lerpDouble(0.68, 0.14, u)!;
            opacity = lerpDouble(0.96, 0.2, u)!;
          }

          return Stack(
            children: [
              Positioned(
                left: req.startRect.left + curDx,
                top: req.startRect.top + curDy,
                width: req.startRect.width,
                height: req.startRect.height,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              ),
            ],
          );
        },
        child: CdBurgerArt(
          product: req.product,
          patties: req.product.basePatties,
        ),
      ),
    );
  }
}
