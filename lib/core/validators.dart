/// Reglas de los formularios (lógica pura, con pruebas).
final Map<String, bool Function(String)> passwordRules = {
  'Mínimo 8 caracteres': (p) => p.length >= 8,
  'Una letra mayúscula': (p) => p.contains(RegExp(r'[A-ZÁÉÍÓÚÑ]')),
  'Una letra minúscula': (p) => p.contains(RegExp(r'[a-záéíóúñ]')),
  'Un número': (p) => p.contains(RegExp(r'[0-9]')),
};

bool isStrongPassword(String p) => passwordRules.values.every((rule) => rule(p));

bool isValidEmail(String e) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e.trim());

String? Function(String?) numberInRange(int min, int max) => (value) {
      final n = int.tryParse(value ?? '');
      return n == null || n < min || n > max ? 'Entre $min y $max' : null;
    };
