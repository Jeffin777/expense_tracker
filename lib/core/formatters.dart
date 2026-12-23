import 'package:intl/intl.dart';

String formatMoney(int paise) =>
    NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(paise / 100);
