import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import 'cd_button.dart';

/// Barra de navegación superior de pantallas internas (`.nav`).
class CdNavBar extends StatelessWidget {
  const CdNavBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
      child: Row(
        children: [
          CdRoundButton(
            icon: 'i-back',
            semanticLabel: 'Volver',
            onTap: onBack ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: cd.style(17, FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          trailing ?? const SizedBox(width: 42, height: 42),
        ],
      ),
    );
  }
}
