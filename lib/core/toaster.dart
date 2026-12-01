import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ToastState extends Equatable {
  const ToastState({
    this.message = '',
    this.visible = false,
  });

  final String message;
  final bool visible;

  ToastState copyWith({
    String? message,
    bool? visible,
  }) {
    return ToastState(
      message: message ?? this.message,
      visible: visible ?? this.visible,
    );
  }

  @override
  List<Object?> get props => [message, visible];
}

/// Cubit global para mostrar avisos flotantes (`.toast` del prototipo).
class ToastCubit extends Cubit<ToastState> {
  ToastCubit() : super(const ToastState());

  Timer? _timer;

  void show(String message) {
    _timer?.cancel();
    emit(ToastState(message: message, visible: true));
    _timer = Timer(const Duration(milliseconds: 2300), () {
      if (!isClosed) {
        emit(state.copyWith(visible: false));
      }
    });
  }

  void hide() {
    _timer?.cancel();
    emit(state.copyWith(visible: false));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
