import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/coupon.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_bottom_tabs.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../coupons/presentation/coupons_cubit.dart';
import '../../favorites/presentation/favorites_cubit.dart';
import '../../orders/presentation/orders_bloc.dart';
import 'user_prefs_cubit.dart';

/// Pantalla `#s-profile`: perfil de Michael Dev (`michaeldev@gmail.com`), estadísticas, cuenta y preferencias.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const CdNavBar(title: 'Perfil'),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // .pf-card
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, auth) {
                            return Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: cd.card,
                                borderRadius: BorderRadius.circular(24),
                                border: cd.cardRing,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 62,
                                    height: 62,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(21),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF3A2420),
                                          Color(0xFF231F20),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: cd.acc.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      auth.user.initials,
                                      style: cd.style(
                                        21,
                                        FontWeight.w700,
                                        cd.acc,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          auth.user.name,
                                          style: cd.style(
                                            17,
                                            FontWeight.w700,
                                            cd.ink,
                                            -0.34,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          auth.user.email,
                                          style: cd.style(
                                            12.5,
                                            FontWeight.w400,
                                            cd.ink2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CdRoundButton(
                                    icon: 'i-edit',
                                    semanticLabel: 'Editar perfil',
                                    onTap: () => context.read<ToastCubit>().show(
                                          'Editar el perfil queda fuera del prototipo.',
                                        ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // .pf-stats
                        _buildStatsCard(context),
                        const SizedBox(height: 24),
                        // Grupo TU CUENTA
                        _buildGroupTitle(context, 'TU CUENTA'),
                        BlocBuilder<UserPrefsCubit, UserPrefsState>(
                          builder: (context, prefs) {
                            return Container(
                              decoration: BoxDecoration(
                                color: cd.card,
                                borderRadius: BorderRadius.circular(20),
                                border: cd.cardRing,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _ProfileRow(
                                    icon: 'i-ticket',
                                    label: 'Mis pedidos',
                                    onTap: () => context.go('/orders'),
                                  ),
                                  _ProfileRow(
                                    icon: 'i-pin',
                                    label: 'Direcciones',
                                    tag: prefs.selectedAddress.title,
                                    onTap: () => context.push('/addrs'),
                                  ),
                                  _ProfileRow(
                                    icon: 'i-card',
                                    label: 'Medios de pago',
                                    tag: prefs.selectedPayment.name,
                                    onTap: () => context.push('/pays'),
                                  ),
                                  _ProfileRow(
                                    icon: 'i-heart',
                                    label: 'Favoritos',
                                    isLast: true,
                                    onTap: () => context.go('/favs'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        // Grupo PREFERENCIAS
                        _buildGroupTitle(context, 'PREFERENCIAS'),
                        Container(
                          decoration: BoxDecoration(
                            color: cd.card,
                            borderRadius: BorderRadius.circular(20),
                            border: cd.cardRing,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              _ProfileRow(
                                icon: 'i-book',
                                label: 'Cupones',
                                onTap: () => context.go('/cupones'),
                              ),
                              _ProfileRow(
                                icon: 'i-bell',
                                label: 'Notificaciones',
                                onTap: () => context.read<ToastCubit>().show(
                                      'Esta sección está fuera del prototipo.',
                                    ),
                              ),
                              _ProfileRow(
                                icon: 'i-logout',
                                label: 'Cerrar sesión',
                                labelColor: cd.acc,
                                showChevron: false,
                                isLast: true,
                                onTap: () {
                                  context
                                      .read<AuthBloc>()
                                      .add(const AuthLoggedOut());
                                  context.go('/login');
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: CdBottomTabs(currentTabId: 'profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    final cd = context.cd;
    return Container(
      decoration: BoxDecoration(
        color: cd.card,
        borderRadius: BorderRadius.circular(20),
        border: cd.cardRing,
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: BlocBuilder<OrdersBloc, OrdersState>(
                builder: (context, ordersState) {
                  return _StatCell(
                    value: '${ordersState.profileOrderStatsCount}',
                    label: 'Pedidos',
                    onTap: () => context.go('/orders'),
                  );
                },
              ),
            ),
            Container(width: 1, color: cd.line),
            Expanded(
              child: BlocBuilder<FavoritesCubit, List<String>>(
                builder: (context, favs) {
                  return _StatCell(
                    value: '${favs.length}',
                    label: 'Favoritos',
                    onTap: () => context.go('/favs'),
                  );
                },
              ),
            ),
            Container(width: 1, color: cd.line),
            Expanded(
              child: BlocBuilder<CouponsCubit, List<Coupon>>(
                builder: (context, coupons) {
                  final applicable =
                      coupons.where((c) => c.applicable).length;
                  return _StatCell(
                    value: '$applicable',
                    label: 'Cupones',
                    onTap: () => context.go('/cupones'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupTitle(BuildContext context, String title) {
    final cd = context.cd;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: cd.style(11.5, FontWeight.w600, cd.ink3, 1.15),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return CdPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: cd.style(19, FontWeight.w700, cd.ink, -0.38),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: cd.style(10.5, FontWeight.w400, cd.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tag,
    this.labelColor,
    this.showChevron = true,
    this.isLast = false,
  });

  final String icon;
  final String label;
  final String? tag;
  final Color? labelColor;
  final bool showChevron;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return CdPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: isLast
            ? null
            : BoxDecoration(
                border: Border(bottom: BorderSide(color: cd.line)),
              ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cd.soft,
                borderRadius: BorderRadius.circular(13),
              ),
              alignment: Alignment.center,
              child: CdIcon(icon, size: 19, color: cd.ink),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: cd.style(14, FontWeight.w500, labelColor ?? cd.ink),
              ),
            ),
            if (tag != null && tag!.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  tag!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: cd.style(12.5, FontWeight.w400, cd.ink2),
                ),
              ),
            if (showChevron) ...[
              const SizedBox(width: 8),
              CdIcon('i-chev', size: 19, color: cd.ink3),
            ],
          ],
        ),
      ),
    );
  }
}
