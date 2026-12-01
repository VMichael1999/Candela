import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme.dart';
import '../../core/toaster.dart';

/// Host del aviso flotante inferior (`.toast`).
class CdToastHost extends StatelessWidget {
  const CdToastHost({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return BlocBuilder<ToastCubit, ToastState>(
      builder: (context, state) {
        return Positioned(
          left: 22,
          right: 22,
          bottom: 104,
          child: IgnorePointer(
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              offset: state.visible ? Offset.zero : const Offset(0, 0.35),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 240),
                opacity: state.visible ? 1.0 : 0.0,
                child: Material(
                  type: MaterialType.transparency,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF242021),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Text(
                      state.message,
                      style: cd.style(13.5, FontWeight.w400, Colors.white),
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
