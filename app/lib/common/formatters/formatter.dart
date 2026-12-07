import 'package:intl/intl.dart';

class Formatter {
  static String date(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  static String dateTime(DateTime date) =>
      DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());

  static String number(double number) =>
      NumberFormat.decimalPatternDigits(locale: "pt_BR", decimalDigits: 2).format(number);

  static String value(double value) => "R\$\u00A0${number(value)}";

  static String percent(double number) => Formatter.number(number * 100);

  static String signedValue(double amount) => amount < 0
      ? "-${Formatter.value(amount.abs())}"
      : "+${Formatter.value(amount)}";

  static String relation(double relativePercentagem) {
    var v = relativePercentagem * 100;

    if (!v.isFinite) {
      return "?";
    }

    var res = relationWithoutSign(relativePercentagem);
    var sign = v > 0 ? "+" : "";
    return "$sign$res";
  }

  static String relationWithoutSign(double relativePercentagem) {
    var v = (relativePercentagem * 100).abs();

    if (!v.isFinite) {
      return "?";
    }

    if (v <= 100) {
      return "${v.round()}%";
    }

    var vTimes = v / 100 + 1;
    return "${vTimes.toStringAsFixed(2)}x";
  }
}
