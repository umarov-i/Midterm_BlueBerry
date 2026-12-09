// Owner: Mardon.
// Validators for the Login form. Each returns an error message, or null when
// the value is fine, which is what TextFormField.validator expects.

final _newuuEmail = RegExp(r'^[^@\s]+@newuu\.uz$');

String? validateNewuuEmail(String? value) {
  final email = value?.trim().toLowerCase() ?? '';
  if (email.isEmpty) return 'Enter your university email';
  if (!_newuuEmail.hasMatch(email)) return 'Use your @newuu.uz email';
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').length < 6) return 'At least 6 characters';
  return null;
}
