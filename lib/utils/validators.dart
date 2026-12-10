class Validators {
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  static String? title(String? value) {
    final error = required(value, 'Judul tugas');
    if (error != null) return error;
    if (value!.trim().length < 3) return 'Judul tugas minimal 3 karakter.';
    return null;
  }

  static String? description(String? value) {
    if (value != null && value.trim().length > 500) {
      return 'Deskripsi maksimal 500 karakter.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }
}
