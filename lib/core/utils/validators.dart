class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi.';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email atau nomor HP wajib diisi.';
    }
    final cleaned = value.trim();
    final isEmail = cleaned.contains('@') && cleaned.contains('.');
    final digitsOnly = cleaned.replaceAll(RegExp(r'[^0-9]'), '');
    final isPhone = digitsOnly.length >= 9 && digitsOnly.length <= 15;
    if (!isEmail && !isPhone) {
      return 'Masukkan format email atau nomor HP yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (value.length < 8) {
      return 'Kata sandi minimal 8 karakter.';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'[0-9]').hasMatch(value);
    if (!hasLetter || !hasDigit) {
      return 'Gunakan kombinasi huruf dan angka.';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor HP wajib diisi.';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Nomor HP harus terdiri dari 10–15 digit angka.';
    }
    return null;
  }

  static String? atmCardNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor kartu ATM wajib diisi.';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 16) {
      return 'Nomor kartu ATM harus 16 digit.';
    }
    return null;
  }

  static String? positiveAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nominal wajib diisi.';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digits);
    if (parsed == null || parsed <= 0) {
      return 'Masukkan nominal lebih dari Rp 0.';
    }
    return null;
  }
}