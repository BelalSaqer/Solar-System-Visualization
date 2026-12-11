/// Writes a number the same way on every platform, with commas between the
/// thousands: 139,820 and 365.25. A whole number never ends in ".0", which
/// Dart adds to doubles on phones and desktops but not on the web.
String formatNumber(num value) {
  final text = value == value.truncate() ? '${value.truncate()}' : '$value';
  final [whole, ...fraction] = text.split('.');
  final grouped = whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
  return [grouped, ...fraction].join('.');
}
