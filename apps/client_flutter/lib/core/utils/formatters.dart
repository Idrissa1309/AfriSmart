import 'package:intl/intl.dart';

final NumberFormat _xofFormat = NumberFormat.currency(locale: 'fr', symbol: 'FCFA', decimalDigits: 0);
final NumberFormat _numberFormat = NumberFormat.decimalPattern('fr');
final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

String formatXOF(num amount) => _xofFormat.format(amount);

String formatNumber(num value) => _numberFormat.format(value);

String formatDate(DateTime date) => _dateFormat.format(date);

String formatHa(num? value, {required String unavailable}) =>
    value == null ? unavailable : '${formatNumber(value)} ha';
