const _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatRupiah(num value, {String prefix = ''}) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final pos = digits.length - i;
    buf.write(digits[i]);
    if (pos > 1 && pos % 3 == 1) buf.write('.');
  }
  return '$prefix${negative ? '-' : ''}Rp$buf';
}

String formatMonthLabel(String yyyyMm) {
  final parts = yyyyMm.split('-');
  if (parts.length < 2) return yyyyMm;
  final idx = (int.tryParse(parts[1]) ?? 1) - 1;
  if (idx < 0 || idx >= _months.length) return yyyyMm;
  return '${_months[idx]} ${parts[0]}';
}

String formatNowStamp() {
  final d = DateTime.now();
  String p(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
}

String formatTodayDate() {
  final d = DateTime.now();
  String p(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${p(d.month)}-${p(d.day)}';
}

String onlyDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

bool isValidIndoPhone(String value) =>
    RegExp(r'^08[1-9][0-9]{7,10}$').hasMatch(value.trim());

bool isValidAddressPhone(String value) =>
    RegExp(r'^(08|628)[1-9][0-9]{7,11}$').hasMatch(value.trim());

bool isValidUsername(String value) =>
    RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(value.trim());

bool isValidEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
