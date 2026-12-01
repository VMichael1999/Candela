import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/models/burger_product.dart';

/// Renderiza la ilustración/foto de una hamburguesa o escena de Candela (`artOf` y `burger(o)`).
class CdBurgerArt extends StatelessWidget {
  const CdBurgerArt({
    super.key,
    required this.product,
    this.extraIds = const [],
    this.patties,
    this.useTallPhoto = false,
    this.useProceduralTower = false,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  final BurgerProduct product;
  final List<String> extraIds;
  final int? patties;
  final bool useTallPhoto;
  final bool useProceduralTower;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    if (!useProceduralTower) {
      final asset = useTallPhoto ? product.tallPhotoAsset : product.photoAsset;
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => _buildProceduralSvg(),
      );
    }
    return _buildProceduralSvg();
  }

  Widget _buildProceduralSvg() {
    var anatomy = product.anatomy;
    if (patties != null) {
      anatomy = anatomy.copyWith(patties: patties);
    }
    if (extraIds.contains('queso')) {
      anatomy = anatomy.copyWith(cheese: anatomy.cheese + 1);
    }
    if (extraIds.contains('tocino')) {
      anatomy = anatomy.copyWith(bacon: true);
    }
    if (extraIds.contains('huevo')) {
      anatomy = anatomy.copyWith(egg: true);
    }
    final svg = buildBurgerTowerSvg(anatomy);
    return SvgPicture.string(
      svg,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }
}

/// Generador capa por capa idéntico a `function burger(o)` en `candela-prototipo.html`.
String buildBurgerTowerSvg(BurgerAnatomy o) {
  final p = o.patties <= 0 ? 1 : o.patties;
  const cx = 120.0;
  final layers = <String>[
    'bunB',
    if (o.lettuce) 'let',
    for (var i = 0; i < p; i++) ...[
      o.chicken
          ? 'chick'
          : o.veggie
              ? 'veg'
              : 'patty',
      if (o.cheese > 0) 'cheese',
      if (o.cheese > 1 && i == 0) 'cheese',
    ],
    if (o.bacon) 'bac',
    if (o.egg) 'egg',
    if (o.tomato) 'tom',
    if (o.onion) 'oni',
    'bunT',
  ];

  const heights = <String, double>{
    'bunB': 30,
    'let': 15,
    'patty': 23,
    'chick': 25,
    'veg': 22,
    'cheese': 9,
    'bac': 11,
    'egg': 15,
    'tom': 13,
    'oni': 11,
    'bunT': 52,
  };

  final total = layers.fold<double>(0, (a, t) => a + (heights[t] ?? 15));
  final sc = math.min(1.0, 176.0 / total);
  var y = 196.0 / sc;
  final out = <String>[];

  String cyl(double w, double h, String fill, String top, [double? ry]) {
    final r = ry ?? math.min(w * 0.06, h * 0.55);
    return '<path d="M${cx - w / 2} ${y - h} V${y - r} a${w / 2} $r 0 0 0 $w 0 V${y - h} Z" fill="$fill"/>'
        '<ellipse cx="$cx" cy="${y - h}" rx="${w / 2}" ry="$r" fill="$top"/>';
  }

  var first = true;
  for (final t in layers) {
    final h = heights[t] ?? 15;
    if (!first) y += 3;
    first = false;
    if (t == 'bunB') {
      out.add('<path d="M${cx - 98} ${y - h} V${y - 16} a98 16 0 0 0 196 0 V${y - h} Z" fill="#D28939"/>');
      out.add('<ellipse cx="$cx" cy="${y - h}" rx="98" ry="12" fill="#EFB469"/>');
    } else if (t == 'let') {
      const w = 214.0;
      var d = 'M${cx - w / 2} ${y - 4}';
      for (var i = 0; i < 9; i++) {
        final x0 = cx - w / 2 + (w / 9) * i;
        final x1 = x0 + w / 9;
        d += ' Q${(x0 + x1) / 2} ${y + 11} $x1 ${y - 4}';
      }
      d += ' L${cx + w / 2} ${y - h} a${w / 2} 12 0 0 1 ${-w} 0 Z';
      out.add('<path d="$d" fill="#74AD30"/>');
      out.add('<ellipse cx="$cx" cy="${y - h}" rx="${w / 2}" ry="12" fill="#A4D45B"/>');
    } else if (t == 'patty') {
      out.add(cyl(196, h, '#522616', '#6B3A20'));
      out.add('<ellipse cx="${cx - 34}" cy="${y - h - 1}" rx="22" ry="4" fill="#2B1309" opacity=".22"/>');
    } else if (t == 'chick') {
      out.add(cyl(192, h, '#C9761F', '#E8A040'));
      out.add('<path d="M${cx - 70} ${y - h + 5} q16 -10 30 0 q16 -10 32 1 q15 -10 30 1" fill="none" stroke="#FFC978" stroke-width="4.5" stroke-linecap="round" opacity=".85"/>');
    } else if (t == 'veg') {
      out.add(cyl(190, h, '#5E4426', '#876238'));
      out.add('<circle cx="${cx - 30}" cy="${y - h - 1}" r="4" fill="#C9B07A"/><circle cx="${cx + 16}" cy="${y - h + 2}" r="3.4" fill="#C9B07A"/><circle cx="${cx + 44}" cy="${y - h - 3}" r="3" fill="#9CBF5C"/>');
    } else if (t == 'cheese') {
      const w = 206.0;
      out.add('<path d="M${cx - w / 2} ${y - h} h$w l-8 13 q-7 9 -14 1 l-7 -8 q-6 -6 -12 1 l-8 9 q-7 7 -13 -1 l-8 -9 q-6 -6 -12 1 l-7 8 q-7 8 -13 -1 Z" fill="#F8BC32"/>');
      out.add('<ellipse cx="$cx" cy="${y - h}" rx="${w / 2}" ry="10" fill="#FFD95E"/>');
    } else if (t == 'bac') {
      out.add('<path d="M${cx - 96} ${y - 2} q24 -14 48 -2 t48 -2 q24 -12 48 0 v-$h q-24 -12 -48 0 t-48 2 q-24 12 -48 -2 Z" fill="#C9472F"/>');
    } else if (t == 'egg') {
      out.add('<path d="M${cx - 96} ${y - 6} q10 -14 30 -10 q6 -16 26 -12 q22 -10 38 4 q20 -4 26 12 q14 2 12 14 q-66 12 -132 -8 Z" fill="#FAF3E6"/>');
      out.add('<ellipse cx="${cx + 4}" cy="${y - h - 1}" rx="21" ry="13" fill="#F6A81C"/><ellipse cx="${cx - 1}" cy="${y - h - 4}" rx="9" ry="5" fill="#FFCB55" opacity=".8"/>');
    } else if (t == 'tom') {
      out.add(cyl(190, h, '#D94131', '#F26A52'));
      out.add('<ellipse cx="$cx" cy="${y - h}" rx="60" ry="6" fill="#FF8E72" opacity=".75"/>');
    } else if (t == 'oni') {
      out.add(cyl(188, h, '#E8D7E4', '#FBF2F8'));
      out.add('<ellipse cx="$cx" cy="${y - h}" rx="56" ry="6" fill="none" stroke="#CDAEC6" stroke-width="2.5"/>');
    } else if (t == 'bunT') {
      out.add('<ellipse cx="$cx" cy="${y - 4}" rx="100" ry="13" fill="#C07A2C"/>');
      out.add('<path d="M${cx - 100} ${y - 4} a100 ${h - 2} 0 0 1 200 0 Z" fill="#DE9440"/>');
      out.add('<ellipse cx="${cx - 34}" cy="${y - h + 14}" rx="30" ry="12" fill="#F6CD8B" opacity=".45"/>');
      if (o.seeds) {
        const seeds = [
          [-62.0, -14.0],
          [-34.0, -26.0],
          [-4.0, -32.0],
          [26.0, -28.0],
          [54.0, -18.0],
          [-48.0, -4.0],
          [-14.0, -12.0],
          [16.0, -14.0],
          [44.0, -4.0],
          [68.0, -6.0],
        ];
        for (final sd in seeds) {
          final dx = sd[0];
          final dy = sd[1];
          final cySeed = y - h / 1.35 + dy + 10;
          out.add('<ellipse cx="${cx + dx}" cy="$cySeed" rx="5.4" ry="3.1" fill="#F5E2BD" transform="rotate(${dx * 0.35} ${cx + dx} $cySeed)"/>');
        }
      }
    }
    y -= h;
  }

  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 215">'
      '<ellipse cx="$cx" cy="200" rx="92" ry="12" fill="#201A14" opacity=".10"/>'
      '<g transform="translate(${120 - 120 * sc} ${215 - 215 * sc}) scale($sc)">'
      '${out.join()}'
      '</g></svg>';
}
