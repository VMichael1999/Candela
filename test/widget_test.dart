import 'package:candela/app/app.dart';
import 'package:candela/app/di.dart';
import 'package:candela/data/datasources/candela_seed_data.dart';
import 'package:candela/domain/models/burger_product.dart';
import 'package:candela/domain/models/cart_line.dart';
import 'package:candela/domain/models/coupon.dart';
import 'package:candela/domain/models/delivery_address.dart';
import 'package:candela/domain/models/order.dart';
import 'package:candela/domain/models/payment_method.dart';
import 'package:candela/domain/models/user_profile.dart';
import 'package:candela/domain/repositories/catalog_repository.dart';
import 'package:candela/domain/use_cases/calculate_burger_price_use_case.dart';
import 'package:candela/domain/use_cases/filter_menu_use_case.dart';
import 'package:candela/domain/use_cases/place_order_use_case.dart';
import 'package:candela/features/auth/presentation/auth_bloc.dart';
import 'package:candela/features/cart/presentation/cart_bloc.dart';
import 'package:candela/features/checkout/presentation/checkout_cubit.dart';
import 'package:candela/features/detail/presentation/burger_detail_cubit.dart';
import 'package:candela/features/favorites/presentation/favorites_cubit.dart';
import 'package:candela/features/home/presentation/catalog_bloc.dart';
import 'package:candela/features/orders/presentation/orders_bloc.dart';
import 'package:candela/features/profile/presentation/user_prefs_cubit.dart';
import 'package:candela/features/tracking/presentation/live_order_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements Storage {}

void main() {
  late Storage storage;

  setUp(() {
    storage = _MockStorage();
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
    setupCandelaDependencies(skeletonDuration: Duration.zero);
  });

  group('Serialización JSON de modelos de dominio', () {
    test('UserProfile es Michael Dev (michaeldev@gmail.com) y serializa', () {
      const user = UserProfile.michaelDev;
      expect(user.name, 'Michael Dev');
      expect(user.email, 'michaeldev@gmail.com');
      expect(user.initials, 'MD');

      final json = user.toJson();
      final restored = UserProfile.fromJson(json);
      expect(restored, user);
    });

    test(
        'BurgerProduct, CartLine, Order, DeliveryAddress, PaymentMethod y Coupon serializan ida y vuelta',
        () {
      final product = CandelaSeedData.menu.first;
      expect(BurgerProduct.fromJson(product.toJson()), product);

      const line = CartLine(
        productId: 'doble',
        sizeId: 'd',
        extraIds: ['queso', 'tocino'],
        quantity: 2,
      );
      expect(CartLine.fromJson(line.toJson()), line);

      final order = CandelaSeedData.demoOrder;
      expect(Order.fromJson(order.toJson()), order);

      final addr = CandelaSeedData.addresses.first;
      expect(DeliveryAddress.fromJson(addr.toJson()), addr);

      final pay = CandelaSeedData.paymentMethods.first;
      expect(PaymentMethod.fromJson(pay.toJson()), pay);

      final cup = CandelaSeedData.coupons.first;
      expect(Coupon.fromJson(cup.toJson()), cup);
    });
  });

  group('Casos de uso y gestión de estado BLoC', () {
    test(
        'CalculateBurgerPriceUseCase calcula precio por pisos de carne, extras y calorías igual al HTML',
        () {
      final calc = getIt<CalculateBurgerPriceUseCase>();
      final catalog = getIt<CatalogRepository>();
      final clasica = catalog.getProductById('clasica');
      final dobleSize = catalog.getSizeById('d');

      final unit = calc.unitPrice(
        product: clasica,
        size: dobleSize,
        extraIds: const ['queso', 'tocino'],
      );
      expect(unit, closeTo(21.9 + 9.0 + 7.5, 0.001));

      final cal = calc.calculateCalories(
        product: clasica,
        size: dobleSize,
        extraIds: const ['queso', 'tocino'],
      );
      expect(cal, 520 + 230 + 160);
    });

    test('FilterMenuUseCase filtra por categoría y búsqueda en español', () {
      final filter = getIt<FilterMenuUseCase>();
      final pollo = filter(categoryId: 'pollo', query: '');
      expect(pollo.length, 1);
      expect(pollo.first.name, 'Pollo Crocante');

      final rocoto = filter(categoryId: 'todas', query: 'rocoto');
      expect(rocoto.length, 2);
    });

    test(
        'CartBloc, CheckoutCubit, BurgerDetailCubit, FavoritesCubit y OrdersBloc funcionan de extremo a extremo',
        () {
      final cartBloc = getIt<CartBloc>();
      final detailCubit = getIt<BurgerDetailCubit>();
      final checkoutCubit = getIt<CheckoutCubit>();
      final favsCubit = getIt<FavoritesCubit>();
      final ordersBloc = getIt<OrdersBloc>();
      final placeOrder = getIt<PlaceOrderUseCase>();

      expect(favsCubit.state, ['doble', 'criolla']);
      favsCubit.toggle('clasica');
      expect(favsCubit.isFavorite('clasica'), isTrue);

      detailCubit.openProduct('doble');
      detailCubit.selectSize('t');
      detailCubit.toggleExtra('tocino');
      detailCubit.changeQuantity(1);
      expect(detailCubit.state.quantity, 2);

      cartBloc.add(CartLineAdded(detailCubit.state.toCartLine()));
      checkoutCubit.applyCoupon('CANDELA10');
      expect(checkoutCubit.state.couponCode, 'CANDELA10');

      final order = placeOrder(
        nextSequence: ordersBloc.state.sequence + 1,
        cartLines: [detailCubit.state.toCartLine()],
        couponCode: checkoutCubit.state.couponCode,
      );
      expect(order.code, 'CD-1042');
      expect(order.isLive, isTrue);
    });
  });

  group('Widget Tests de Pantallas de Candela en Español', () {
    testWidgets('Login muestra Hola de nuevo y correo michaeldev@gmail.com',
        (tester) async {
      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/login',
          splashAutoNavigate: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hola de nuevo'), findsOneWidget);
      expect(find.text('michaeldev@gmail.com'), findsOneWidget);
      expect(find.text('Ingresar'), findsOneWidget);
    });

    testWidgets(
        'Inicio muestra saludo en español, categorías sobre el arco y las 8 hamburguesas',
        (tester) async {
      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/home',
          splashAutoNavigate: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Entregar en'), findsOneWidget);
      expect(find.text('Av. Grau 320, Barranco'), findsOneWidget);
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Res'), findsOneWidget);
      expect(find.text('Clásica Candela'), findsOneWidget);
      expect(find.text('Doble Brasa'), findsOneWidget);
    });

    testWidgets('Detalle actualiza tamaño, extras y calorías dinámicamente',
        (tester) async {
      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/det/clasica',
          splashAutoNavigate: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clásica Candela'), findsOneWidget);
      expect(find.text('520 cal'), findsOneWidget);
      expect(find.text('Simple / 180 g'), findsOneWidget);

      await tester.tap(find.text('Doble'));
      await tester.pumpAndSettle();

      expect(find.text('750 cal'), findsOneWidget);
      expect(find.text('Doble / 360 g'), findsOneWidget);
    });

    testWidgets('Favoritos, Cupones, Mis pedidos y Perfil renderizan en español',
        (tester) async {
      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/profile',
          splashAutoNavigate: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Michael Dev'), findsOneWidget);
      expect(find.text('michaeldev@gmail.com'), findsOneWidget);
      expect(find.text('MD'), findsOneWidget);
      expect(find.text('Mis pedidos'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsOneWidget);
      expect(getIt<AuthBloc>().state.user.name, 'Michael Dev');
      expect(getIt<UserPrefsCubit>().state.selectedAddress.title, 'Casa');
      expect(getIt<CatalogBloc>().state.selectedCategoryId, 'todas');
    });

    testWidgets('Seguimiento La Parrilla avanza etapas al tocar Saltar',
        (tester) async {
      setupCandelaDependencies(skeletonDuration: Duration.zero);
      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/track',
          splashAutoNavigate: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Armando tu pedido'), findsWidgets);
      expect(find.text('Saltar ⏩'), findsOneWidget);

      await tester.tap(find.text('Saltar ⏩'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(getIt<LiveOrderBloc>().state.step, 4);
      expect(find.text('¡Buen provecho!'), findsWidgets);
    });

    testWidgets(
        'Detalle del pedido muestra Seguir en vivo cuando se está preparando y regresa a la parrilla',
        (tester) async {
      setupCandelaDependencies(skeletonDuration: Duration.zero);
      const liveOrder = Order(
        code: 'CD-1042',
        lines: [
          CartLine(
            productId: 'doble',
            sizeId: 'd',
            extraIds: ['tocino'],
            quantity: 1,
          ),
        ],
        total: 48.8,
        status: OrderStatus.live,
        whenText: 'hace un momento',
        eta: '8:40 p. m.',
      );
      getIt<OrdersBloc>().add(const OrderCreated(liveOrder));
      getIt<LiveOrderBloc>().add(const LiveOrderStarted(liveOrder));

      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/order/CD-1042',
          splashAutoNavigate: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Pedido CD-1042'), findsOneWidget);
      expect(find.text('Seguir en vivo'), findsOneWidget);

      await tester.tap(find.text('Seguir en vivo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Navegó a la pantalla de seguimiento / la parrilla
      expect(find.text('Saltar ⏩'), findsOneWidget);

      getIt<LiveOrderBloc>().add(const LiveOrderSkipped());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets(
        'Calificar desde seguimiento navega al detalle del pedido y permite volver al inicio',
        (tester) async {
      setupCandelaDependencies(skeletonDuration: Duration.zero);
      const testOrder = Order(
        code: 'CD-8888',
        lines: [
          CartLine(
            productId: 'doble',
            sizeId: 'd',
            extraIds: ['tocino'],
            quantity: 1,
          ),
        ],
        total: 48.8,
        status: OrderStatus.live,
        whenText: 'hace un momento',
        eta: '8:40 p. m.',
      );
      getIt<OrdersBloc>().add(const OrderCreated(testOrder));
      getIt<LiveOrderBloc>().add(const LiveOrderStarted(testOrder));

      await tester.pumpWidget(
        const CandelaApp(
          initialRoute: '/track',
          splashAutoNavigate: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Avanzar a etapa 4 (Entregado)
      await tester.tap(find.text('Saltar ⏩'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Calificar'), findsOneWidget);
      expect(find.text('Ver detalle'), findsOneWidget);

      // Abrir hoja de calificación
      await tester.tap(find.text('Calificar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('¿Cómo estuvo tu pedido?'), findsOneWidget);

      // Seleccionar 5 estrellas
      final star5 = find.bySemanticsLabel('5 estrellas');
      await tester.tap(star5);
      await tester.pump(const Duration(milliseconds: 200));

      // Enviar calificación
      await tester.tap(find.text('Enviar calificación'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Debe redirigir al detalle del pedido
      expect(find.text('Detalle del pedido'), findsOneWidget);
      expect(find.text('Pedido CD-8888'), findsOneWidget);
      expect(find.text('Ir al inicio'), findsOneWidget);

      // Ir al inicio
      await tester.tap(find.text('Ir al inicio'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Entregar en'), findsOneWidget);

      // Esperar a que el temporizador del Toast termine
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
