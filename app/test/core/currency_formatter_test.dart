import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/core/utils/currency_formatter.dart';

void main() {
  test('formats FCFA amount', () {
    expect(CurrencyFormatter.formatFcfa(2500), '2 500 FCFA');
    expect(CurrencyFormatter.formatFcfa(1500), '1 500 FCFA');
  });
}
