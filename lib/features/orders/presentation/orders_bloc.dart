import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../domain/models/order.dart';
import '../../../domain/repositories/order_repository.dart';

class OrdersState extends Equatable {
  const OrdersState({
    required this.orders,
    this.sequence = 1041,
    this.selectedOrderCode,
  });

  final List<Order> orders;
  final int sequence;
  final String? selectedOrderCode;

  Order? get liveOrder {
    for (final o in orders) {
      if (o.isLive) return o;
    }
    return null;
  }

  Order? findByCode(String? code) {
    if (code == null) return orders.isNotEmpty ? orders.first : null;
    for (final o in orders) {
      if (o.code == code) return o;
    }
    return orders.isNotEmpty ? orders.first : null;
  }

  Order? get selectedOrder => findByCode(selectedOrderCode);

  /// Cantidad de pedidos mostrada en perfil: `Math.max(S.orders.length, 1) + 11`
  int get profileOrderStatsCount =>
      (orders.isEmpty ? 1 : orders.length) + 11;

  OrdersState copyWith({
    List<Order>? orders,
    int? sequence,
    String? selectedOrderCode,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      sequence: sequence ?? this.sequence,
      selectedOrderCode: selectedOrderCode ?? this.selectedOrderCode,
    );
  }

  @override
  List<Object?> get props => [orders, sequence, selectedOrderCode];
}

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();
  @override
  List<Object?> get props => [];
}

class OrderCreated extends OrdersEvent {
  const OrderCreated(this.order);
  final Order order;

  @override
  List<Object?> get props => [order];
}

class OrderMarkedDone extends OrdersEvent {
  const OrderMarkedDone(this.code);
  final String code;

  @override
  List<Object?> get props => [code];
}

class OrderRated extends OrdersEvent {
  const OrderRated({
    required this.code,
    required this.stars,
    this.tags = const [],
  });

  final String code;
  final int stars;
  final List<String> tags;

  @override
  List<Object?> get props => [code, stars, tags];
}

class OrderSelectedForDetail extends OrdersEvent {
  const OrderSelectedForDetail(this.code);
  final String code;

  @override
  List<Object?> get props => [code];
}

class OrdersBloc extends HydratedBloc<OrdersEvent, OrdersState> {
  OrdersBloc(OrderRepository orderRepository)
      : super(
          OrdersState(
            orders: [orderRepository.getDemoOrder()],
            sequence: 1041,
            selectedOrderCode: orderRepository.getDemoOrder().code,
          ),
        ) {
    on<OrderCreated>((event, emit) {
      final updated = [
        event.order,
        ...state.orders.where((o) => o.code != event.order.code),
      ];
      emit(
        state.copyWith(
          orders: updated,
          sequence: state.sequence + 1,
          selectedOrderCode: event.order.code,
        ),
      );
    });

    on<OrderMarkedDone>((event, emit) {
      final updated = state.orders.map((o) {
        if (o.code == event.code) {
          return o.copyWith(status: OrderStatus.done);
        }
        return o;
      }).toList();
      emit(state.copyWith(orders: updated));
    });

    on<OrderRated>((event, emit) {
      final updated = state.orders.map((o) {
        if (o.code == event.code) {
          return o.copyWith(
            rating: event.stars,
            ratingTags: event.tags,
          );
        }
        return o;
      }).toList();
      emit(state.copyWith(orders: updated));
    });

    on<OrderSelectedForDetail>((event, emit) {
      emit(state.copyWith(selectedOrderCode: event.code));
    });
  }

  @override
  OrdersState? fromJson(Map<String, dynamic> json) {
    final rawOrders = json['orders'] as List?;
    if (rawOrders == null || rawOrders.isEmpty) return null;
    final list = rawOrders
        .map((e) => Order.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return OrdersState(
      orders: list,
      sequence: (json['sequence'] as num?)?.toInt() ?? 1041,
      selectedOrderCode:
          json['selectedOrderCode'] as String? ?? list.first.code,
    );
  }

  @override
  Map<String, dynamic>? toJson(OrdersState state) => {
        'orders': state.orders.map((o) => o.toJson()).toList(),
        'sequence': state.sequence,
        'selectedOrderCode': state.selectedOrderCode,
      };
}
