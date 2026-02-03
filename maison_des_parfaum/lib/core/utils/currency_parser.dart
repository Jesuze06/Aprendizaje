/// Convierte un string en formato colombiano (3.500,50) a un double (3500.50)
/// Ejemplo: "3.500,50" → 3500.5
/// Ejemplo: "3.500" → 3500.0
double parseColombianCurrency(String value) {
  if (value.isEmpty) {
    return 0.0;
  }

  // Remover espacios
  value = value.trim();

  // Remover puntos (separadores de miles)
  value = value.replaceAll('.', '');

  // Reemplazar coma por punto (separador decimal)
  value = value.replaceAll(',', '.');

  // Remover caracteres no numéricos excepto el punto decimal
  value = value.replaceAll(RegExp(r'[^\d.]'), '');

  // Convertir a double
  return double.tryParse(value) ?? 0.0;
}
