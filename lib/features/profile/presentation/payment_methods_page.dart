import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../auth/presentation/auth_bloc.dart';
import 'user_prefs_cubit.dart';

/// Pantalla `#s-pays`: tarjeta visual de Michael Dev y medios de pago guardados.
class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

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
                const CdNavBar(title: 'Medios de pago'),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 130),
                    child: BlocBuilder<UserPrefsCubit, UserPrefsState>(
                      builder: (context, prefs) {
                        final selected = prefs.selectedPayment;
                        final userName =
                            context.watch<AuthBloc>().state.user.name;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // .ccard
                            Container(
                              margin: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: AspectRatio(
                                aspectRatio: 320 / 196,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const CdIcon(
                                      'a-card',
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      left: 24,
                                      bottom: 56,
                                      child: Text(
                                        selected.id == 'visa'
                                            ? '••••  ••••  ••••  4821'
                                            : selected.maskedNumber,
                                        style: cd.style(
                                          17,
                                          FontWeight.w600,
                                          Colors.white,
                                          2.72,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 24,
                                      bottom: 24,
                                      child: Text(
                                        userName.toUpperCase(),
                                        style: cd.style(
                                          12,
                                          FontWeight.w500,
                                          Colors.white.withValues(alpha: 0.6),
                                          0.72,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 24,
                                      bottom: 24,
                                      child: Text(
                                        selected.id == 'visa'
                                            ? '09 / 29'
                                            : 'Activo',
                                        style: cd.style(
                                          12,
                                          FontWeight.w500,
                                          Colors.white.withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // .grp TUS MEDIOS
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 4,
                                      bottom: 10,
                                    ),
                                    child: Text(
                                      'TUS MEDIOS',
                                      style: cd.style(
                                        11.5,
                                        FontWeight.w600,
                                        cd.ink3,
                                        1.15,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: cd.card,
                                      borderRadius: BorderRadius.circular(20),
                                      border: cd.cardRing,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Column(
                                      children: [
                                        for (var i = 0;
                                            i < prefs.paymentMethods.length;
                                            i++)
                                          _PaymentMethodRow(
                                            method: prefs.paymentMethods[i],
                                            selected: prefs.selectedPaymentId ==
                                                prefs.paymentMethods[i].id,
                                            isLast: i ==
                                                prefs.paymentMethods.length - 1,
                                            onTap: () {
                                              context
                                                  .read<UserPrefsCubit>()
                                                  .selectPayment(
                                                    prefs.paymentMethods[i].id,
                                                  );
                                              context.read<ToastCubit>().show(
                                                    'Medio de pago actualizado.',
                                                  );
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CdIcon('i-check', size: 15, color: cd.ink2),
                                  const SizedBox(width: 7),
                                  Text(
                                    'No guardamos el número completo de tu tarjeta.',
                                    style: cd.style(
                                      11.5,
                                      FontWeight.w400,
                                      cd.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 26,
            child: CdButton(
              label: 'Agregar tarjeta',
              onTap: () => context
                  .read<ToastCubit>()
                  .show('Agregar tarjeta queda fuera del prototipo.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.method,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });

  final dynamic method;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final hasArt = method.artSymbol != null;

    return CdPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: isLast
            ? null
            : BoxDecoration(
                border: Border(bottom: BorderSide(color: cd.line)),
              ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: hasArt ? Colors.transparent : cd.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: hasArt
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CdIcon(
                        method.artSymbol!,
                        width: 38,
                        height: 26,
                        fit: BoxFit.cover,
                      ),
                    )
                  : CdIcon(
                      method.iconName ?? 'i-card',
                      size: 20,
                      color: cd.ink,
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          method.name,
                          style: cd.style(14.5, FontWeight.w600),
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 7),
                        Container(
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: cd.accSoft,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'En uso',
                            style: cd.style(10, FontWeight.w600, cd.acc),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    method.maskedNumber,
                    style: cd.style(12, FontWeight.w400, cd.ink2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? cd.acc : cd.line,
                  width: 1.8,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: cd.acc,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
