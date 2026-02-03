/// Formatea un número con separadores de miles (punto)
/// Ejemplo: 35000 → "35.000", 3500 → "3.500"
String formatNumberWithThousandsSeparator(double number) {
  // Convertir a entero sin decimales
  int intValue = number.toInt();
  String numStr = intValue.toString();

  // Si es menor a 1000, no necesita separadores
  if (numStr.length <= 3) {
    return numStr;
  }

  // Agregar separadores de miles de derecha a izquierda
  String result = '';
  int count = 0;

  for (int i = numStr.length - 1; i >= 0; i--) {
    if (count == 3) {
      result = '.' + result;
      count = 0;
    }
    result = numStr[i] + result;
    count++;
  }

  return result;
}
