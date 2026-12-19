class Validators {
  static String? name(String? s) =>
      (s ?? '').trim().isEmpty ? 'Nama wajib diisi' : null;
  static String? email(String? s) {
    final value = (s ?? '').trim();
    if (value.isEmpty) return 'Email wajib diisi';
    return RegExp(
          r"^[a-zA-Z0-9_+%-]+(?:\.[a-zA-Z0-9_+%-]+)*@(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?\.)+[A-Za-z]{2,}$",
        ).hasMatch(value)
        ? null
        : 'Format email tidak valid';
  }

  static String? password(String? s) => (s ?? '').trim().isEmpty
      ? 'Kata sandi wajib diisi'
      : s!.length < 8
      ? 'Kata sandi minimal 8 karakter'
      : null;
  static String? quantity(String? s) =>
      !RegExp(r'^\d+$').hasMatch(s ?? '') || (int.tryParse(s!) ?? 0) < 1
      ? 'Minimal 1'
      : null;
  static String? price(String? s) =>
      !RegExp(r'^\d+$').hasMatch(s ?? '') || int.tryParse(s!) == null
      ? 'Masukkan harga dalam Rupiah'
      : null;
}
