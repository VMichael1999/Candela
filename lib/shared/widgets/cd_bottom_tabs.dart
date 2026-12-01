import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../icons/cd_icon.dart';

class _TabItemData {
  const _TabItemData(this.id, this.route, this.icon, this.label);
  final String id;
  final String route;
  final String icon;
  final String label;
}

const List<_TabItemData> _kTabs = [
  _TabItemData('home', '/home', 'i-home', 'Inicio'),
  _TabItemData('orders', '/orders', 'i-ticket', 'Mis pedidos'),
  _TabItemData('favs', '/favs', 'i-heart', 'Favoritos'),
  _TabItemData('cupones', '/cupones', 'i-book', 'Cupones'),
  _TabItemData('profile', '/profile', 'i-user', 'Perfil'),
];

/// Barra inferior flotante tipo cápsula con el indicador `.tb-ember` animado (`.tabs`).
class CdBottomTabs extends StatelessWidget {
  const CdBottomTabs({
    super.key,
    required this.currentTabId,
  });

  final String currentTabId;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final activeIndex = _kTabs.indexWhere((t) => t.id == currentTabId);

    return Center(
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: cd.dark,
          borderRadius: BorderRadius.circular(31),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 34,
              offset: const Offset(0, 18),
              spreadRadius: -16,
            ),
          ],
        ),
        child: SizedBox(
          width: 5 * 52 + 4 * 4, // 5 botones de 52px + 4 gaps de 4px = 276px
          height: 62,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (activeIndex >= 0)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 340),
                  curve: const Cubic(0.3, 1.3, 0.5, 1.0),
                  left: activeIndex * 56.0 + 3.0,
                  top: 8,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: cd.acc,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _kTabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    _TabButton(
                      item: _kTabs[i],
                      selected: i == activeIndex,
                      onTap: () {
                        if (i != activeIndex) {
                          context.go(_kTabs[i].route);
                        }
                      },
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _TabItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 46,
          child: Center(
            child: CdIcon(
              item.icon,
              size: 21,
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
