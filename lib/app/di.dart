import 'package:get_it/get_it.dart';
import '../core/toaster.dart';
import '../data/repositories/in_memory_catalog_repository.dart';
import '../data/repositories/in_memory_order_repository.dart';
import '../data/repositories/in_memory_user_repository.dart';
import '../domain/repositories/catalog_repository.dart';
import '../domain/repositories/order_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../domain/use_cases/calculate_burger_price_use_case.dart';
import '../domain/use_cases/filter_menu_use_case.dart';
import '../domain/use_cases/place_order_use_case.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/cart/presentation/cart_bloc.dart';
import '../features/checkout/presentation/checkout_cubit.dart';
import '../features/coupons/presentation/coupons_cubit.dart';
import '../features/detail/presentation/burger_detail_cubit.dart';
import '../features/favorites/presentation/favorites_cubit.dart';
import '../features/home/presentation/catalog_bloc.dart';
import '../features/orders/presentation/orders_bloc.dart';
import '../features/profile/presentation/user_prefs_cubit.dart';
import '../features/tracking/presentation/live_order_bloc.dart';
import '../shared/widgets/fly_to_cart_overlay.dart';

final GetIt getIt = GetIt.instance;

void setupCandelaDependencies({
  Duration skeletonDuration = const Duration(milliseconds: 900),
}) {
  getIt.allowReassignment = true;

  // Repositorios
  const catalogRepo = InMemoryCatalogRepository();
  const userRepo = InMemoryUserRepository();
  const orderRepo = InMemoryOrderRepository();

  getIt.registerSingleton<CatalogRepository>(catalogRepo);
  getIt.registerSingleton<UserRepository>(userRepo);
  getIt.registerSingleton<OrderRepository>(orderRepo);

  // Casos de uso
  const priceCalc = CalculateBurgerPriceUseCase(catalogRepo);
  const filterMenu = FilterMenuUseCase(catalogRepo);
  const placeOrder = PlaceOrderUseCase(priceCalc);

  getIt.registerSingleton<CalculateBurgerPriceUseCase>(priceCalc);
  getIt.registerSingleton<FilterMenuUseCase>(filterMenu);
  getIt.registerSingleton<PlaceOrderUseCase>(placeOrder);

  // Controladores globales de UI
  getIt.registerSingleton<FlyToCartController>(FlyToCartController());
  getIt.registerSingleton<ToastCubit>(ToastCubit());

  // BLoCs y Cubits
  getIt.registerSingleton<AuthBloc>(AuthBloc(userRepo));
  getIt.registerSingleton<UserPrefsCubit>(UserPrefsCubit(userRepo));
  getIt.registerSingleton<FavoritesCubit>(FavoritesCubit(userRepo));
  getIt.registerSingleton<CouponsCubit>(CouponsCubit(catalogRepo));
  getIt.registerSingleton<CatalogBloc>(
    CatalogBloc(
      catalogRepository: catalogRepo,
      filterMenuUseCase: filterMenu,
      skeletonDuration: skeletonDuration,
    ),
  );
  getIt.registerSingleton<BurgerDetailCubit>(
    BurgerDetailCubit(
      catalog: catalogRepo,
      priceCalculator: priceCalc,
    ),
  );
  getIt.registerSingleton<CartBloc>(
    CartBloc(
      catalog: catalogRepo,
      priceCalculator: priceCalc,
    ),
  );
  getIt.registerSingleton<CheckoutCubit>(CheckoutCubit(priceCalc));

  final ordersBloc = OrdersBloc(orderRepo);
  getIt.registerSingleton<OrdersBloc>(ordersBloc);

  getIt.registerSingleton<LiveOrderBloc>(
    LiveOrderBloc(
      orderRepository: orderRepo,
      ordersBloc: ordersBloc,
    ),
  );
}
