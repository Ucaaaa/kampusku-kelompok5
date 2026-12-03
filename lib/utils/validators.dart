class Validators {
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  static String? email(String? value) {
    if (value == null || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) return 'Kata sandi minimal 6 karakter.';
    return null;
  }
}
