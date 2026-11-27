import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String formatFcfa(num amount) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    final value = formatter.format(amount.round()).replaceAll('\u202F', ' ');
    return '$value FCFA';
  }
}
