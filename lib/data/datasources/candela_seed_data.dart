import '../../domain/models/burger_product.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/coupon.dart';
import '../../domain/models/delivery_address.dart';
import '../../domain/models/order.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/models/user_profile.dart';

class CandelaSeedData {
  const CandelaSeedData._();

  static const double extraPattyPrice = 9.0;
  static const double deliveryFee = 6.9;

  static const UserProfile defaultUser = UserProfile.michaelDev;

  static const List<String> defaultFavorites = ['doble', 'criolla'];

  static const List<BurgerCategory> categories = [
    BurgerCategory(id: 'res', name: 'Res', icon: 'i-cow', arcOffset: 47),
    BurgerCategory(id: 'pollo', name: 'Pollo', icon: 'i-chick', arcOffset: 13),
    BurgerCategory(id: 'todas', name: 'Todas', icon: 'i-grid', arcOffset: 0),
    BurgerCategory(id: 'queso', name: 'Queso', icon: 'i-cheese', arcOffset: 13),
    BurgerCategory(id: 'veggie', name: 'Veggie', icon: 'i-leaf', arcOffset: 47),
  ];

  static const List<BurgerProduct> menu = [
    BurgerProduct(
      id: 'clasica',
      name: 'Clásica Candela',
      subtitle: 'Con cheddar derretido',
      categoryId: 'res',
      price: 21.9,
      calories: 520,
      basePatties: 1,
      gramsPerPatty: 180,
      rating: 4.8,
      reviews: 312,
      discountPercent: 25,
      anatomy: BurgerAnatomy(
        patties: 1,
        cheese: 1,
        lettuce: true,
        tomato: true,
        seeds: true,
      ),
      description:
          'Carne de res molida al momento, sellada en parrilla de carbón y terminada con cheddar derretido, lechuga, tomate y nuestra salsa Candela.',
    ),
    BurgerProduct(
      id: 'doble',
      name: 'Doble Brasa',
      subtitle: 'Doble carne y tocino',
      categoryId: 'res',
      price: 32.9,
      calories: 890,
      basePatties: 2,
      gramsPerPatty: 180,
      rating: 4.9,
      reviews: 428,
      discountPercent: 15,
      anatomy: BurgerAnatomy(
        patties: 2,
        cheese: 1,
        bacon: true,
        seeds: true,
      ),
      description:
          'Dos carnes de 180 g con doble cheddar y tocino crocante. La que pide todo el que viene por primera vez y vuelve.',
    ),
    BurgerProduct(
      id: 'criolla',
      name: 'Criolla',
      subtitle: 'Huevo frito y cebolla',
      categoryId: 'res',
      price: 26.9,
      calories: 640,
      basePatties: 1,
      gramsPerPatty: 180,
      rating: 4.7,
      reviews: 198,
      discountPercent: 0,
      anatomy: BurgerAnatomy(
        patties: 1,
        egg: true,
        onion: true,
        lettuce: true,
        seeds: true,
      ),
      description:
          'Carne a la parrilla con huevo frito de yema líquida, cebolla al jugo y lechuga fresca. Sabor de esquina limeña.',
    ),
    BurgerProduct(
      id: 'pollo',
      name: 'Pollo Crocante',
      subtitle: 'Apanado con rocoto',
      categoryId: 'pollo',
      price: 23.5,
      calories: 580,
      basePatties: 1,
      gramsPerPatty: 170,
      rating: 4.6,
      reviews: 241,
      discountPercent: 20,
      anatomy: BurgerAnatomy(
        patties: 1,
        chicken: true,
        lettuce: true,
        tomato: true,
        seeds: true,
      ),
      description:
          'Pechuga marinada en suero, apanada y frita hasta quedar crocante, con mayonesa de rocoto y lechuga.',
    ),
    BurgerProduct(
      id: 'bbq',
      name: 'Ahumada BBQ',
      subtitle: 'Con aros de cebolla',
      categoryId: 'res',
      price: 28.5,
      calories: 710,
      basePatties: 1,
      gramsPerPatty: 180,
      rating: 4.8,
      reviews: 176,
      discountPercent: 0,
      anatomy: BurgerAnatomy(
        patties: 1,
        cheese: 1,
        onion: true,
        bacon: true,
        seeds: true,
      ),
      description:
          'Carne ahumada sobre leña de algarrobo, salsa BBQ casera, aros de cebolla y tocino.',
    ),
    BurgerProduct(
      id: 'cheddar',
      name: 'Triple Cheddar',
      subtitle: 'Tres quesos fundidos',
      categoryId: 'queso',
      price: 29.9,
      calories: 760,
      basePatties: 1,
      gramsPerPatty: 180,
      rating: 4.7,
      reviews: 203,
      discountPercent: 30,
      anatomy: BurgerAnatomy(
        patties: 1,
        cheese: 2,
        seeds: true,
      ),
      description:
          'Cheddar, suizo y queso andino fundidos sobre la carne, sin nada que distraiga. Para los que vienen por el queso.',
    ),
    BurgerProduct(
      id: 'veggie',
      name: 'Veggie Quinua',
      subtitle: 'Quinua y palta',
      categoryId: 'veggie',
      price: 22.9,
      calories: 430,
      basePatties: 1,
      gramsPerPatty: 160,
      rating: 4.5,
      reviews: 134,
      discountPercent: 0,
      anatomy: BurgerAnatomy(
        patties: 1,
        veggie: true,
        lettuce: true,
        tomato: true,
      ),
      description:
          'Medallón de quinua y frijol negro, palta fresca, brotes y alioli de hierbas. Vegetariana de verdad, no de consuelo.',
    ),
    BurgerProduct(
      id: 'rocoto',
      name: 'Picante Rocoto',
      subtitle: 'Rocoto y queso fresco',
      categoryId: 'res',
      price: 25.9,
      calories: 600,
      basePatties: 1,
      gramsPerPatty: 180,
      rating: 4.6,
      reviews: 157,
      discountPercent: 0,
      anatomy: BurgerAnatomy(
        patties: 1,
        cheese: 1,
        onion: true,
        tomato: true,
        seeds: true,
      ),
      description:
          'Carne con pasta de rocoto, queso fresco y cebolla morada encurtida. Pica lo justo para que no sueltes la hamburguesa.',
    ),
  ];

  static const List<BurgerSize> sizes = [
    BurgerSize(id: 's', name: 'Simple', patties: 1, heroScale: 0.9),
    BurgerSize(id: 'd', name: 'Doble', patties: 2, heroScale: 1.0),
    BurgerSize(id: 't', name: 'Triple', patties: 3, heroScale: 1.1),
  ];

  static const List<BurgerExtra> extras = [
    BurgerExtra(
      id: 'queso',
      name: 'Queso',
      icon: 'i-cheese',
      price: 3.0,
      calories: 70,
    ),
    BurgerExtra(
      id: 'tocino',
      name: 'Tocino',
      icon: 'i-bacon',
      price: 4.5,
      calories: 90,
    ),
    BurgerExtra(
      id: 'huevo',
      name: 'Huevo',
      icon: 'i-egg',
      price: 3.0,
      calories: 70,
    ),
  ];

  static const List<PaymentMethod> paymentMethods = [
    PaymentMethod(
      id: 'visa',
      name: 'Visa',
      maskedNumber: '•••• •••• •••• 4821',
      artSymbol: 'a-visa',
    ),
    PaymentMethod(
      id: 'yape',
      name: 'Yape',
      maskedNumber: '+51 9•• ••• 214',
      artSymbol: 'a-yape',
    ),
    PaymentMethod(
      id: 'apple',
      name: 'Apple Pay',
      maskedNumber: 'iPhone de Michael',
      iconName: 'i-apple',
    ),
  ];

  static const List<DeliveryAddress> addresses = [
    DeliveryAddress(
      title: 'Casa',
      line: 'Av. Grau 320, Barranco',
      icon: 'i-home',
    ),
    DeliveryAddress(
      title: 'Oficina',
      line: 'Av. Larco 1301, Miraflores',
      icon: 'i-ticket',
    ),
    DeliveryAddress(
      title: 'Casa de mamá',
      line: 'Jr. Áncash 540, Barranco',
      icon: 'i-heart',
    ),
  ];

  static const List<Coupon> coupons = [
    Coupon(
      badge: '-10%',
      code: 'CANDELA10',
      description: 'En tu primer pedido de la semana',
      applicable: true,
    ),
    Coupon(
      badge: '2x1',
      code: 'MARTESBRASA',
      description: 'Todos los martes en Clásica Candela',
      applicable: false,
    ),
    Coupon(
      badge: 'S/ 0',
      code: 'DELIVERYCERO',
      description: 'Delivery gratis desde S/ 60',
      applicable: true,
    ),
  ];

  static const Order demoOrder = Order(
    code: 'CD-1038',
    lines: [
      CartLine(
        productId: 'pollo',
        sizeId: 's',
        extraIds: ['queso'],
        quantity: 1,
      ),
    ],
    total: 33.4,
    status: OrderStatus.done,
    whenText: 'ayer',
    eta: '7:52 p. m.',
  );

  static const List<OrderStageInfo> orderStages = [
    OrderStageInfo(
      index: 0,
      shortName: 'Armando',
      title: 'Armando tu pedido',
      subtitle: 'Picamos, pesamos y formamos la carne',
      detailSubtitle: 'Confirmamos tu pedido',
      detailTime: '8:12',
      dialY: 0.15,
      fireY: 0.62,
      smokeY: 0.46,
      sceneType: GrillSceneType.grillPhoto,
      imageAsset: 'assets/images/s-parrilla.webp',
    ),
    OrderStageInfo(
      index: 1,
      shortName: 'A la parrilla',
      title: 'A la parrilla',
      subtitle: 'Sellando la carne sobre carbón a 230 °C',
      detailSubtitle: 'Sellando la carne sobre carbón',
      detailTime: '8:19',
      dialY: 0.12,
      fireY: 0.64,
      smokeY: 0.52,
      sceneType: GrillSceneType.grillMeatPhoto,
      imageAsset: 'assets/images/s-parrilla-carne.webp',
    ),
    OrderStageInfo(
      index: 2,
      shortName: 'Lista',
      title: 'Tu hamburguesa está lista',
      subtitle: 'Recién salida de la parrilla, la estamos empacando',
      detailSubtitle: 'Empacada en su caja',
      detailTime: '8:27',
      dialY: 0.06,
      fireY: 0,
      smokeY: 0,
      sceneType: GrillSceneType.boxClosing,
    ),
    OrderStageInfo(
      index: 3,
      shortName: 'En camino',
      title: 'Mathías ya salió',
      subtitle: 'Va en moto por la Av. Grau · 1,2 km',
      detailSubtitle: 'En moto hacia tu dirección',
      detailTime: '8:31',
      dialY: 0.10,
      fireY: 0,
      smokeY: 0,
      sceneType: GrillSceneType.mapRoute,
    ),
    OrderStageInfo(
      index: 4,
      shortName: 'Entregado',
      title: '¡Buen provecho!',
      subtitle: 'Entregado en la puerta, que la disfrutes',
      detailSubtitle: 'Entregado en la puerta',
      detailTime: '8:40',
      dialY: 0.06,
      fireY: 0,
      smokeY: 0,
      sceneType: GrillSceneType.boxDelivered,
    ),
  ];

  static const RiderInfo rider = RiderInfo(
    name: 'Mathías Quispe',
    vehicle: 'Honda roja · Placa 4821-B',
    rating: 4.9,
  );

  static const List<String> ratingTags = [
    'Llegó caliente',
    'Bien armada',
    'Buen empaque',
    'Rápido',
    'Punto de cocción',
  ];

  static const List<String> ratingLabels = [
    'Toca una estrella',
    'Muy mala',
    'Mala',
    'Regular',
    'Buena',
    'Excelente',
  ];
}
