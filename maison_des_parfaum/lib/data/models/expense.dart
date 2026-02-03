/// Modelo para Gastos del Negocio
class Expense {
  final String id;
  final String expenseType; // "recarga", "pasaje", "prueba", "otro"
  final double amount;
  final DateTime date;
  final String? description; // Comentario detallado
  final String? paymentMethod; // "efectivo", "tarjeta", "transferencia", etc
  final String? receipt; // Ruta a comprobante/factura
  final String category; // Para agrupar gastos
  final String? relatedItemId; // Puede vincularse con inventario o venta
  final DateTime createdAt;
  final DateTime updatedAt;

  Expense({
    required this.id,
    required this.expenseType,
    required this.amount,
    required this.date,
    this.description,
    this.paymentMethod,
    this.receipt,
    required this.category,
    this.relatedItemId,
    required this.createdAt,
    required this.updatedAt,
  });

  Expense copyWith({
    String? id,
    String? expenseType,
    double? amount,
    DateTime? date,
    String? description,
    String? paymentMethod,
    String? receipt,
    String? category,
    String? relatedItemId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      expenseType: expenseType ?? this.expenseType,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receipt: receipt ?? this.receipt,
      category: category ?? this.category,
      relatedItemId: relatedItemId ?? this.relatedItemId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expenseType': expenseType,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'paymentMethod': paymentMethod,
      'receipt': receipt,
      'category': category,
      'relatedItemId': relatedItemId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      expenseType: json['expenseType'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      description: json['description'],
      paymentMethod: json['paymentMethod'],
      receipt: json['receipt'],
      category: json['category'],
      relatedItemId: json['relatedItemId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
