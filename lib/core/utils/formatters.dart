import 'package:intl/intl.dart';

/// Indian digit grouping: 1500000 -> 15,00,000.
String formatInr(String digits) {
  final n = int.tryParse(digits);
  if (n == null) return digits;
  return NumberFormat.decimalPattern('en_IN').format(n);
}

const _ones = [
  '', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
  'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen',
];
const _tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];

String _belowHundred(int n) =>
    n < 20 ? _ones[n] : [_tens[n ~/ 10], if (n % 10 > 0) _ones[n % 10]].join('-');

String _belowThousand(int n) => [
  if (n >= 100) '${_ones[n ~/ 100]} hundred',
  if (n % 100 > 0) _belowHundred(n % 100),
].join(' ');

/// Indian system, always in English: 1250000 -> "Twelve lakh fifty thousand rupees".
String inrInWords(String digits) {
  final n = int.tryParse(digits);
  if (n == null || n <= 0) return '';
  final parts = [
    if (n >= 10000000) '${_belowThousand(n ~/ 10000000)} crore',
    if (n % 10000000 >= 100000) '${_belowHundred(n % 10000000 ~/ 100000)} lakh',
    if (n % 100000 >= 1000) '${_belowHundred(n % 100000 ~/ 1000)} thousand',
    if (n % 1000 > 0) _belowThousand(n % 1000),
  ];
  final text = '${parts.join(' ')} ${n == 1 ? 'rupee' : 'rupees'}';
  return text[0].toUpperCase() + text.substring(1);
}

String formatDate(String iso, String locale) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return DateFormat('d MMM y', locale).format(d);
}

String formatMonth(String yearMonth, String locale) {
  final d = DateTime.tryParse('$yearMonth-01');
  if (d == null) return yearMonth;
  return DateFormat('MMMM y', locale).format(d);
}

String formatTime(DateTime local, String locale) =>
    DateFormat('d MMM, h:mm a', locale).format(local);

String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String isoMonth(DateTime d) => DateFormat('yyyy-MM').format(d);
