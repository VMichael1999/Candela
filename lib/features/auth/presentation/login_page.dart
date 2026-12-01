import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/user_profile.dart';
import '../../../shared/widgets/cd_button.dart';
import 'auth_bloc.dart';

/// Pantalla `#s-login`: inicio de sesión con Michael Dev (`michaeldev@gmail.com`).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passCtrl;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: UserProfile.michaelDev.email);
    _passCtrl = TextEditingController(text: 'candela2026');
    _emailFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            email: _emailCtrl.text,
            password: _passCtrl.text,
          ),
        );
    context.read<ToastCubit>().show('Sesión iniciada.');
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 56, 28, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hola de nuevo', style: cd.h1),
              const SizedBox(height: 8),
              Text(
                'Ingresa para pedir y seguir tu parrilla.',
                style: cd.style(14, FontWeight.w400, cd.ink2),
              ),
              const SizedBox(height: 28),
              _buildField(
                label: 'Correo',
                controller: _emailCtrl,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _buildField(
                label: 'Contraseña',
                controller: _passCtrl,
                focusNode: _passFocus,
                obscureText: true,
              ),
              const SizedBox(height: 24),
              CdButton(
                label: 'Ingresar',
                onTap: _submit,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: Row(
                  children: [
                    Expanded(child: Container(height: 1, color: cd.line)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'o continúa con',
                        style: cd.style(12, FontWeight.w400, cd.ink2),
                      ),
                    ),
                    Expanded(child: Container(height: 1, color: cd.line)),
                  ],
                ),
              ),
              CdButton(
                label: 'Apple',
                soft: true,
                leading: Image.asset(
                  'assets/images/logo-apple.png',
                  width: 18,
                  height: 18,
                  fit: BoxFit.contain,
                  color: cd.ink,
                ),
                onTap: () =>
                    context.read<ToastCubit>().show('Entrarías con Apple.'),
              ),
              const SizedBox(height: 10),
              CdButton(
                label: 'Google',
                soft: true,
                leading: Image.asset(
                  'assets/images/logo-google.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
                onTap: () =>
                    context.read<ToastCubit>().show('Entrarías con Google.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    final cd = context.cd;
    final focused = focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: cd.style(12, FontWeight.w500, cd.ink2),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 56,
          decoration: BoxDecoration(
            color: focused ? cd.card : cd.soft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: focused ? cd.acc : cd.line,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: cd.style(15, FontWeight.w500, cd.ink),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
