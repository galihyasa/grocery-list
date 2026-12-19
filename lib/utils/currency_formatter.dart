import 'package:intl/intl.dart';

final thousands = NumberFormat.decimalPattern('id_ID');
final _currency = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);
String rupiah(int amount) => _currency.format(amount);
