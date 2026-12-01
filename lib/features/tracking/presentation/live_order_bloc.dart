import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/formatters.dart';
import '../../../domain/models/order.dart';
import '../../../domain/repositories/order_repository.dart';
import '../../orders/presentation/orders_bloc.dart';

class LiveOrderState extends Equatable {
  const LiveOrderState({
    required this.stages,
    required this.rider,
    this.activeOrder,
    this.secondsLeft = 30,
    this.step = 0,
  });

  final List<OrderStageInfo> stages;
  final RiderInfo rider;
  final Order? activeOrder;
  final int secondsLeft;
  final int step;

  bool get hasLiveOrder => activeOrder != null && activeOrder!.isLive;

  OrderStageInfo get currentStage =>
      stages[step.clamp(0, stages.length - 1)];

  String get dialText {
    if (step == 3) {
      final mins = (secondsLeft / 2).ceil();
      return '${mins < 1 ? 1 : mins} min';
    }
    return CdFormatters.mmSs(secondsLeft);
  }

  LiveOrderState copyWith({
    Order? Function()? activeOrder,
    int? secondsLeft,
    int? step,
  }) {
    return LiveOrderState(
      stages: stages,
      rider: rider,
      activeOrder: activeOrder != null ? activeOrder() : this.activeOrder,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      step: step ?? this.step,
    );
  }

  @override
  List<Object?> get props => [stages, rider, activeOrder, secondsLeft, step];
}

sealed class LiveOrderEvent extends Equatable {
  const LiveOrderEvent();
  @override
  List<Object?> get props => [];
}

class LiveOrderStarted extends LiveOrderEvent {
  const LiveOrderStarted(this.order);
  final Order order;

  @override
  List<Object?> get props => [order];
}

class LiveOrderTicked extends LiveOrderEvent {
  const LiveOrderTicked();
}

class LiveOrderSkipped extends LiveOrderEvent {
  const LiveOrderSkipped();
}

class LiveOrderUpdatedOrder extends LiveOrderEvent {
  const LiveOrderUpdatedOrder(this.order);
  final Order order;

  @override
  List<Object?> get props => [order];
}

class LiveOrderBloc extends Bloc<LiveOrderEvent, LiveOrderState> {
  LiveOrderBloc({
    required OrderRepository orderRepository,
    required OrdersBloc ordersBloc,
  })  : _ordersBloc = ordersBloc,
        super(
          LiveOrderState(
            stages: orderRepository.getOrderStages(),
            rider: orderRepository.getRiderInfo(),
          ),
        ) {
    on<LiveOrderStarted>(_onStarted);
    on<LiveOrderTicked>(_onTicked);
    on<LiveOrderSkipped>(_onSkipped);
    on<LiveOrderUpdatedOrder>((event, emit) {
      emit(state.copyWith(activeOrder: () => event.order));
    });
  }

  final OrdersBloc _ordersBloc;
  Timer? _timer;

  static int stepForSeconds(int left) {
    if (left > 24) return 0;
    if (left > 16) return 1;
    if (left > 10) return 2;
    if (left > 0) return 3;
    return 4;
  }

  void _onStarted(LiveOrderStarted event, Emitter<LiveOrderState> emit) {
    _timer?.cancel();
    emit(
      state.copyWith(
        activeOrder: () => event.order,
        secondsLeft: 30,
        step: 0,
      ),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) {
        add(const LiveOrderTicked());
      }
    });
  }

  void _onTicked(LiveOrderTicked event, Emitter<LiveOrderState> emit) {
    final nextLeft = state.secondsLeft - 1;
    final nextStep = stepForSeconds(nextLeft);

    if (nextLeft <= 0) {
      _timer?.cancel();
    }

    var currentOrder = state.activeOrder;
    if (nextStep == 4 && currentOrder != null && currentOrder.isLive) {
      currentOrder = currentOrder.copyWith(status: OrderStatus.done);
      _ordersBloc.add(OrderMarkedDone(currentOrder.code));
    }

    emit(
      state.copyWith(
        activeOrder: () => currentOrder,
        secondsLeft: nextLeft < 0 ? 0 : nextLeft,
        step: nextStep,
      ),
    );
  }

  void _onSkipped(LiveOrderSkipped event, Emitter<LiveOrderState> emit) {
    _timer?.cancel();
    var currentOrder = state.activeOrder;
    if (currentOrder != null && currentOrder.isLive) {
      currentOrder = currentOrder.copyWith(status: OrderStatus.done);
      _ordersBloc.add(OrderMarkedDone(currentOrder.code));
    }
    final nextState = state.copyWith(
      activeOrder: () => currentOrder,
      secondsLeft: 0,
      step: 4,
    );
    emit(nextState);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
