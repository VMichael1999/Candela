import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'cd_icon_data.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

final Map<String, String> _svgCache = {};

/// Ícono o símbolo vectorial de Candela (`.i` y `.art` en candela-prototipo.html).
class CdIcon extends StatelessWidget {
  const CdIcon(
    this.name, {
    super.key,
    this.size = 22,
    this.width,
    this.height,
    this.color,
    this.stroke = 1.7,
    this.fill,
    this.fit = BoxFit.contain,
  });

  final String name;
  final double size;
  final double? width;
  final double? height;
  final double stroke;
  final Color? color;
  final Color? fill;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? Colors.white;
    final isArt = name.startsWith('a-');
    final key = '$name|$stroke|${fill == null ? '' : _hex(fill!)}';
    final svg = _svgCache.putIfAbsent(key, () {
      final viewBox = kCdIconViewBox[name] ?? '0 0 24 24';
      final body = kCdIconBody[name] ?? '';
      if (isArt && name != 'a-mark') {
        return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$body</svg>';
      }
      return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox" '
          'fill="${fill == null ? 'none' : _hex(fill!)}" stroke="currentColor" '
          'stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">'
          '$body</svg>';
    });

    return SvgPicture.string(
      svg,
      width: width ?? size,
      height: height ?? size,
      fit: fit,
      theme: SvgTheme(currentColor: c),
    );
  }
}
