<div align="center">

# Candela

**Hamburguesas a la parrilla en Barranco, Lima — arma tu pedido y síguelo en vivo.**

![Flutter](https://img.shields.io/badge/Flutter-3.29-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.7-0175C2?logo=dart&logoColor=white)
![state](https://img.shields.io/badge/state-BLoC-1F9E8B)
![persistencia](https://img.shields.io/badge/persistencia-hydrated__bloc-4B8BBE)
![routing](https://img.shields.io/badge/routing-go__router-F4735E)
![DI](https://img.shields.io/badge/DI-get__it-orange)
![arquitectura](https://img.shields.io/badge/arquitectura-limpia-6C63FF)
![idioma](https://img.shields.io/badge/idioma-es__PE-yellow)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-lightgrey?logo=apple&logoColor=white)
![Tests](https://img.shields.io/badge/tests-bloc__test%20%2B%20mocktail-success)
![Version](https://img.shields.io/badge/version-1.0.0-blue)

</div>

---

Aplicación en **Flutter + BLoC** con **Arquitectura Limpia** para una hamburguesería a la parrilla: carta con categorías, detalle con tamaño y extras, carrito con cupones, checkout, seguimiento del pedido y favoritos.

## Capturas

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-onboarding.png" width="200" /><br/><sub>Onboarding</sub></td>
    <td align="center"><img src="docs/screenshots/02-login.png" width="200" /><br/><sub>Inicio de sesión</sub></td>
    <td align="center"><img src="docs/screenshots/03-home.png" width="200" /><br/><sub>Carta</sub></td>
    <td align="center"><img src="docs/screenshots/04-detalle.png" width="200" /><br/><sub>Detalle</sub></td>
  </tr>
</table>

## Funcionalidades

- **Carta** por categoría (res, pollo, queso, veggie) con búsqueda y descuentos.
- **Detalle:** tamaño simple, doble o triple y extras (queso, tocino, huevo).
- **Carrito, cupones y checkout** con dirección de entrega.
- **Seguimiento** del pedido y historial de **órdenes**.
- **Favoritos**, notificaciones y perfil.
- Usuario de demostración.

## Stack

| Capa | Tecnología |
| --- | --- |
| Estado | `flutter_bloc`, `hydrated_bloc`, `equatable` |
| Navegación | `go_router` |
| Inyección | `get_it` |
| Persistencia | `shared_preferences`, `path_provider` |
| UI | `flutter_svg`, `cupertino_icons` |
| Internacionalización | `flutter_localizations`, `intl` |
| Pruebas | `flutter_test`, `bloc_test`, `mocktail`, `fake_async` |

### Estructura

```
lib/
├── app/        # configuración, router y DI
├── core/       # tema y utilidades
├── data/       # repositorios y fuentes de datos
├── domain/     # entidades y contratos
├── shared/     # widgets compartidos
└── features/   # auth, home, detail, cart, coupons, checkout,
                # tracking, orders, favorites, profile
```

## Ejecución y pruebas

```bash
flutter pub get
flutter test
flutter run
```

El usuario de demostración es `michaeldev@gmail.com`.
