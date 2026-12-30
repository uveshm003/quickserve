/// Formats a whole-rupee amount with thousands separators, e.g. `12345` ->
/// `12,345`. Uses the Indian digit grouping (last 3 digits, then pairs).
String formatRupees(int amount) {
  final negative = amount < 0;
  final digits = amount.abs().toString();

  if (digits.length <= 3) return (negative ? '-' : '') + digits;

  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);

  final buffer = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    final posFromEnd = rest.length - i;
    buffer.write(rest[i]);
    if (posFromEnd > 1 && posFromEnd % 2 == 1) buffer.write(',');
  }

  return '${negative ? '-' : ''}$buffer,$lastThree';
}

/// Formats a whole-rupee amount as a `₹`-prefixed string with thousands
/// separators, e.g. `12345` -> `₹12,345`.
String formatCurrency(int amount) => '₹${formatRupees(amount)}';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "31 Jul 2026"
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "Jan 2025"
String formatMonth(DateTime d) => '${_months[d.month - 1]} ${d.year}';

/// "4:05 PM"
String formatTime(DateTime d) => '${d.hour % 12 == 0 ? 12 : d.hour % 12}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';

/// "Tue, 30 Jun, 4:00 PM", with the year when it is not this one.
String formatVisit(DateTime d, {DateTime? now}) {
  final year = d.year == (now ?? DateTime.now()).year ? '' : ' ${d.year}';
  return '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}$year, ${formatTime(d)}';
}

/// "Wednesday 30 December", with the year when it is not this one.
String formatDay(DateTime d, {DateTime? now}) {
  const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  return '${weekdays[d.weekday - 1]} ${d.day} ${months[d.month - 1]}${d.year == (now ?? DateTime.now()).year ? '' : ' ${d.year}'}';
}

/// "Wed"
String formatWeekday(DateTime d) => _weekdays[d.weekday - 1];

/// "Dec"
String formatShortMonth(DateTime d) => _months[d.month - 1];

/// "1 item", "3 items"
String formatCount(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

/// "45 min", "1 hr", "2 hr 30 min"
String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return '${minutes ~/ 60} hr${rest == 0 ? '' : ' $rest min'}';
}
