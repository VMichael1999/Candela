import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/coupon.dart';
import '../../../shared/widgets/cd_bottom_tabs.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_sheet.dart';
import 'coupons_cubit.dart';

/// Pantalla `#s-cupones`: tarjetas de cupones con resplandor radial naranja.
class CouponsPage extends StatelessWidget {
  const CouponsPage({super.key});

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
                const CdNavBar(title: 'Cupones'),
                Expanded(
                  child: BlocBuilder<CouponsCubit, List<Coupon>>(
                    builder: (context, coupons) {
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 8, 22, 130),
                        itemCount: coupons.length,
                        itemBuilder: (context, index) {
                          final c = coupons[index];
                          return _CouponCard(coupon: c);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: CdBottomTabs(currentTabId: 'cupones'),
          ),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon});

  final Coupon coupon;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cd.card,
        borderRadius: BorderRadius.circular(20),
        border: cd.softRing,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // .cup::after radial glow
          Positioned(
            right: -30,
            top: -30,
            width: 110,
            height: 110,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      cd.ember.withValues(alpha: 0.30),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  coupon.badge,
                  style: cd.style(26, FontWeight.w700, cd.acc, -0.78),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.code,
                        style: cd.style(14, FontWeight.w600, Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        coupon.description,
                        style: cd.style(
                          11.5,
                          FontWeight.w400,
                          Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CdButton(
                  label: coupon.applicable ? 'Usar' : 'Ver',
                  soft: true,
                  expand: false,
                  height: 36,
                  borderRadius: 12,
                  fontSize: 12.5,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onTap: () {
                    if (!coupon.applicable) {
                      context
                          .read<ToastCubit>()
                          .show('Ese cupón no aplica hoy.');
                    } else {
                      showCouponSheet(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
