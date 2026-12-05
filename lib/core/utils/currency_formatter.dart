
class CurrencyFormatter {
  static String format(dynamic amount, {String symbol = '₹'}) {
    final String curr = symbol.trim().isNotEmpty ? symbol.trim() : '₹';
    if (amount == null || amount.toString().trim().isEmpty) {
      return '${curr}0';
    }

    final double value =
        double.tryParse(amount.toString()) ?? 0;

    final double absValue = value.abs();
    final String sign = value < 0 ? '-' : '';

    if (absValue >= 10000000) {
      return '$sign$curr${_formatValue(absValue / 10000000)} Cr';
    } else if (absValue >= 100000) {
      return '$sign$curr${_formatValue(absValue / 100000)} Lakh';
    } else if (absValue >= 1000) {
      return '$sign$curr${_formatValue(absValue / 1000)}K';
    }

    return '$sign$curr${_formatValue(absValue)}';
  }

  static String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(1);
  }
}
