class CurrencyFormatter {
  static String formatRupiah(double amount) {
    final amountString = amount.toStringAsFixed(0);
    final parts = amountString.split('.');
    final integerPart = parts[0];

    String formatted = '';
    int count = 0;

    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count == 3) {
        formatted = '.$formatted';
        count = 0;
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    return 'Rp $formatted';
  }

  static String formatRupiahWithDecimal(
    double amount, {
    int decimalPlaces = 0,
  }) {
    if (decimalPlaces == 0) {
      return formatRupiah(amount);
    }

    final amountString = amount.toStringAsFixed(decimalPlaces);
    final parts = amountString.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    String formatted = '';
    int count = 0;

    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count == 3) {
        formatted = '.$formatted';
        count = 0;
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    if (decimalPart.isNotEmpty) {
      return 'Rp $formatted,$decimalPart';
    }

    return 'Rp $formatted';
  }
}
