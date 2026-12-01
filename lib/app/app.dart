import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import '../core/toaster.dart';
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
import '../shared/widgets/cd_live_order_bar.dart';
import '../shared/widgets/cd_toast_host.dart';
import '../shared/widgets/fly_to_cart_overlay.dart';
import 'di.dart';
import 'router.dart';
import 'theme.dart';

class CandelaApp extends StatefulWidget {
  const CandelaApp({
    super.key,
    this.initialRoute = '/splash',
    this.splashAutoNavigate = true,
  });

  final String initialRoute;
  final bool splashAutoNavigate;

  @override
  State<CandelaApp> createState() => _CandelaAppState();
}

class _CandelaAppState extends State<CandelaApp> {
  late final GoRouter _router;
  String _currentPath = '/splash';

  @override
  void initState() {
    super.initState();
    _currentPath = widget.initialRoute;
    _router = buildCandelaRouter(
      initialLocation: widget.initialRoute,
      splashAutoNavigate: widget.splashAutoNavigate,
    );
    _router.routerDelegate.addListener(_onRouteChanged);
  }

  void _onRouteChanged() {
    final uri = _router.routeInformationProvider.value.uri.path;
    if (uri != _currentPath && mounted) {
      setState(() => _currentPath = uri);
    }
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_onRouteChanged);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ToastCubit>.value(value: getIt<ToastCubit>()),
        BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
        BlocProvider<UserPrefsCubit>.value(value: getIt<UserPrefsCubit>()),
        BlocProvider<FavoritesCubit>.value(value: getIt<FavoritesCubit>()),
        BlocProvider<CouponsCubit>.value(value: getIt<CouponsCubit>()),
        BlocProvider<CatalogBloc>.value(value: getIt<CatalogBloc>()),
        BlocProvider<BurgerDetailCubit>.value(
          value: getIt<BurgerDetailCubit>(),
        ),
        BlocProvider<CartBloc>.value(value: getIt<CartBloc>()),
        BlocProvider<CheckoutCubit>.value(value: getIt<CheckoutCubit>()),
        BlocProvider<OrdersBloc>.value(value: getIt<OrdersBloc>()),
        BlocProvider<LiveOrderBloc>.value(value: getIt<LiveOrderBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Candela',
        debugShowCheckedModeBanner: false,
        theme: buildCandelaTheme(),
        routerConfig: _router,
        locale: const Locale('es', 'PE'),
        supportedLocales: const [
          Locale('es', 'PE'),
          Locale('es'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: child ?? const SizedBox.shrink()),
              CdLiveOrderBar(
                currentPath: _currentPath,
                onTap: () => _router.push('/track'),
              ),
              FlyToCartOverlay(controller: getIt<FlyToCartController>()),
              const CdToastHost(),
            ],
          );
        },
      ),
    );
  }
}
