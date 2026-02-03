import 'package:flutter/services.dart';

/// Formatter para permitir solo números (incluyendo decimales con coma o punto)
class NumericInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Permitir string vacío
    if (newText.isEmpty) {
      return newValue;
    }

    // Permitir solo dígitos, coma y punto
    final regex = RegExp(r'^[\d,\.]*$');
    if (!regex.hasMatch(newText)) {
      return oldValue;
    }

    // Evitar múltiples comas
    final commaCount = ','.allMatches(newText).length;
    if (commaCount > 1) {
      return oldValue;
    }

    // Evitar múltiples puntos
    final dotCount = '.'.allMatches(newText).length;
    if (dotCount > 1) {
      return oldValue;
    }

    return newValue;
  }
}

/// Formatter para permitir solo letras, números y espacios (para nombres y descripciones)
class AlphanumericInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Permitir string vacío
    if (newText.isEmpty) {
      return newValue;
    }

    // Permitir solo letras (incluyendo acentos), números, espacios, guiones y puntos
    final regex = RegExp(r'^[a-zA-Z0-9áéíóúñÁÉÍÓÚÑ\s\-\.]*$');
    if (!regex.hasMatch(newText)) {
      return oldValue;
    }

    return newValue;
  }
}

/// Formatter para permitir solo letras y espacios
class LettersOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Permitir string vacío
    if (newText.isEmpty) {
      return newValue;
    }

    // Permitir solo letras (incluyendo acentos) y espacios
    final regex = RegExp(r'^[a-zA-Z\s\-áéíóúñÁÉÍÓÚÑ]*$');
    if (!regex.hasMatch(newText)) {
      return oldValue;
    }

    return newValue;
  }
}

/// Formatter para permitir solo dígitos (enteros)
class DigitsOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Permitir string vacío
    if (newText.isEmpty) {
      return newValue;
    }

    // Permitir solo dígitos
    if (!RegExp(r'^\d*$').hasMatch(newText)) {
      return oldValue;
    }

    return newValue;
  }
}
