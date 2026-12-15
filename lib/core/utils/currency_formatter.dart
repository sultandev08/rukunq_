import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(int amount) {
    return _idrFormat.format(amount);
  }

  static String formatSigned(int amount, {required bool isIncome}) {
    final prefix = isIncome ? '+ ' : '- ';
    return '$prefix${format(amount.abs())}';
  }

  static String formatPlain(int amount) {
    return NumberFormat('#,###', 'id_ID').format(amount);
  }
} 