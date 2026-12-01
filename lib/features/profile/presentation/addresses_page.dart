import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_pressable.dart';
import 'user_prefs_cubit.dart';

/// Pantalla `#s-addrs`: mapa de reparto con pin pulsante y direcciones guardadas.
class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pinPulse;

  @override
  void initState() {
    super.initState();
    _pinPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pinPulse.dispose();
    super.dispose();
  }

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
                const CdNavBar(title: 'Direcciones'),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 130),
                    child: BlocBuilder<UserPrefsCubit, UserPrefsState>(
                      builder: (context, prefs) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // .map
                            Container(
                              height: 168,
                              margin: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: cd.softRing,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                alignment: Alignment.center,
                                children: [
                                  const CdIcon(
                                    'a-map',
                                    fit: BoxFit.cover,
                                  ),
                                  // .pin con halo pulsante
                                  Center(
                                    child: Transform.translate(
                                      offset: const Offset(0, -20),
                                      child: SizedBox(
                                        width: 58,
                                        height: 58,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            AnimatedBuilder(
                                              animation: _pinPulse,
                                              builder: (context, _) {
                                                final t = _pinPulse.value;
                                                return Transform.scale(
                                                  scale: 0.8 + 0.45 * t,
                                                  child: Container(
                                                    width: 58,
                                                    height: 58,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: cd.acc.withValues(
                                                        alpha: 0.75 - 0.5 * t,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                            Transform.rotate(
                                              angle: -math.pi / 4,
                                              child: Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: cd.acc,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(20),
                                                    topRight:
                                                        Radius.circular(20),
                                                    bottomRight:
                                                        Radius.circular(20),
                                                    bottomLeft:
                                                        Radius.circular(4),
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: cd.acc.withValues(
                                                        alpha: 0.9,
                                                      ),
                                                      blurRadius: 22,
                                                      offset:
                                                          const Offset(0, 10),
                                                      spreadRadius: -8,
                                                    ),
                                                  ],
                                                ),
                                                alignment: Alignment.center,
                                                child: Transform.rotate(
                                                  angle: math.pi / 4,
                                                  child: const CdIcon(
                                                    'i-pin',
                                                    size: 19,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                              child: Text(
                                'Repartimos en Barranco, Miraflores y Chorrillos. Fuera de esa zona el pedido se recoge en el local.',
                                style: cd.style(12.5, FontWeight.w400, cd.ink2),
                              ),
                            ),
                            // .grp GUARDADAS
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
                                      'GUARDADAS',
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
                                            i < prefs.addresses.length;
                                            i++)
                                          _AddressItem(
                                            address: prefs.addresses[i],
                                            selected: prefs
                                                    .selectedAddress.title ==
                                                prefs.addresses[i].title,
                                            isLast: i ==
                                                prefs.addresses.length - 1,
                                            onTap: () {
                                              context
                                                  .read<UserPrefsCubit>()
                                                  .selectAddress(
                                                    prefs.addresses[i].title,
                                                  );
                                              context.read<ToastCubit>().show(
                                                    'Dirección predeterminada actualizada.',
                                                  );
                                            },
                                          ),
                                      ],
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
              label: 'Agregar dirección',
              onTap: () => context
                  .read<ToastCubit>()
                  .show('Agregar dirección queda fuera del prototipo.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressItem extends StatelessWidget {
  const _AddressItem({
    required this.address,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });

  final dynamic address;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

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
                color: cd.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: CdIcon(address.icon, size: 20, color: cd.ink),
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
                          address.title,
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
                            'Predeterminada',
                            style: cd.style(10, FontWeight.w600, cd.acc),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address.line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: cd.style(12, FontWeight.w400, cd.ink2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // .radio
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
