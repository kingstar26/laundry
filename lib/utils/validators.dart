bool isValidFullName(String? value) {
  if (value == null) return false;
  final parts = value.trim().split(RegExp(r"\s+"));
  if (parts.length < 2) return false;
  // Each name part should start with a capital letter followed by letters.
  final namePart = RegExp(r"^[A-Z][a-z]+(?:[-'][A-Z][a-z]+)?$");
  for (final p in parts) {
    if (!namePart.hasMatch(p)) return false;
  }
  return true;
}

bool isValidKenyanPhone(String? value) {
  if (value == null) return false;
  final v = value.trim();
  // Accept either +2547XXXXXXXX or 07XXXXXXXX
  final reg = RegExp(r'^(?:\+2547\d{8}|07\d{8})$');
  return reg.hasMatch(v);
}

bool isValidEmail(String? value) {
  if (value == null) return false;
  final email = value.trim();
  final reg = RegExp(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$");
  return reg.hasMatch(email);
}

bool isStrongPassword(String? value) {
  if (value == null) return false;
  final s = value;
  if (s.length < 8) return false;
  final hasUpper = RegExp(r'[A-Z]').hasMatch(s);
  final hasLower = RegExp(r'[a-z]').hasMatch(s);
  final hasDigit = RegExp(r'\d').hasMatch(s);
  final hasSpecial = RegExp(r'[!@#\$%\^&*()_+\-=[\]{};:\"\\|,.<>/?]').hasMatch(s);
  return hasUpper && hasLower && hasDigit && hasSpecial;
}
