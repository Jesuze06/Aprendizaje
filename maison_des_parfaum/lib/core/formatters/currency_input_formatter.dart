import 'package:flutter/services.dart';

/// Formateador para moneda colombiana: 3.500,00
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text;

    if (text.isEmpty) {
      return newValue;
    }

    // Extraer solo dígitos y coma
    String digitsAndComma = '';
    for (int i = 0; i < text.length; i++) {
      String char = text[i];
      if (char == ',') {
        // Agregar coma solo si no existe ya
        if (!digitsAndComma.contains(',')) {
          digitsAndComma += char;
        }
      } else if (char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57) {
        // Es un dígito (ASCII 48-57)
        digitsAndComma += char;
      }
    }

    if (digitsAndComma.isEmpty) {
      return newValue;
    }

    // Dividir por coma
    List<String> parts = digitsAndComma.split(',');
    String integerPart = parts[0];
    String decimalPart = '';

    if (parts.length > 1) {
      decimalPart = parts[1];
      // Limitar a 2 decimales
      if (decimalPart.length > 2) {
        decimalPart = decimalPart.substring(0, 2);
      }
    }

    // Agregar separadores de miles
    String formatted = '';
    int count = 0;

    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count == 3) {
        formatted = '.' + formatted;
        count = 0;
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    // Construir resultado
    String result = formatted;

    if (digitsAndComma.contains(',')) {
      result += ',' + decimalPart;
    } else {
      result += ',00';
    }

    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}
