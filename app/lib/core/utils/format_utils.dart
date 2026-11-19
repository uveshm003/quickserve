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
