import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static String duration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String minutes(int seconds) => '${(seconds / 60).round()} min';

  static String shortDate(DateTime d) => DateFormat('MMM d').format(d);
  static String weekday(DateTime d) => DateFormat('EEE').format(d);
  static String longDate(DateTime d) => DateFormat('EEEE, MMM d').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);

  static String number(num n) => NumberFormat.decimalPattern().format(n);

  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
