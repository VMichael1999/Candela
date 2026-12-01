/// Formateadores de moneda, iniciales y tiempo para Candela.
class CdFormatters {
  const CdFormatters._();

  /// Formatea un monto numérico con 2 decimales (`21.90`).
  static String sol(num amount) => amount.toStringAsFixed(2);

  /// Formatea con prefijo `S/ 21.90`.
  static String soles(num amount) => 'S/ ${sol(amount)}';

  /// Obtiene las iniciales de hasta 2 palabras (`Michael Dev` -> `MD`).
  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'MD';
    return parts.take(2).map((w) => w[0]).join().toUpperCase();
  }

  /// Calcula la hora estimada de entrega (+28 min) igual que `etaTxt()` en el HTML.
  static String etaText([DateTime? now]) {
    final d = (now ?? DateTime.now()).add(const Duration(minutes: 28));
    var h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = h < 12 ? 'a. m.' : 'p. m.';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$m $ap';
  }

  /// Formatea segundos restantes como `MM:SS` (`00:30`).
  static String mmSs(int secondsLeft) {
    final clamped = secondsLeft < 0 ? 0 : secondsLeft;
    final mm = (clamped ~/ 60).toString().padLeft(2, '0');
    final ss = (clamped % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}
