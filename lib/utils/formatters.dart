import 'package:intl/intl.dart';

import '../config/app_config.dart';

class Formatters {
  const Formatters._();

  static final _number = NumberFormat('#,##0.00');

  static String currency(double value) =>
      '${AppConfig.currencySymbol}${_number.format(value)}';

  static String percentage(double value) => '${value.toStringAsFixed(1)}%';
}
