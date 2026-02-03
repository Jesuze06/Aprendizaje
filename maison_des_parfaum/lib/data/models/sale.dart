/// Modelo para Perfumes Vendidos
class Sale {
  final String id;
  final String perfumeName; // Nombre del perfume vendido
  final double quantity; // Cantidad vendida
  final double salePrice; // Precio unitario de venta
  final double totalPrice; // quantity * salePrice
  final String? clientName; // Nombre del cliente
  final DateTime saleDate; // Fecha de la venta
  final bool isPaid; // ¿Pagado o pendiente?
  final String? paymentMethod; // "efectivo", "tarjeta", "transferencia", etc
  final String? inventoryItemId; // ID del item de inventario usado (ej: pote, esencia)
  final double? inventoryQuantityUsed; // Cantidad usada del inventario
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Sale({
    required this.id,
    required this.perfumeName,
    required this.quantity,
    required this.salePrice,
    required this.totalPrice,
    this.clientName,
    required this.saleDate,
    required this.isPaid,
    this.paymentMethod,
    this.inventoryItemId,
    this.inventoryQuantityUsed,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Ganancia estimada (sin contar gastos fijos)
  double get profit => totalPrice; // Se refinará con costo de producción

  Sale copyWith({
    String? id,
    String? perfumeName,
    double? quantity,
    double? salePrice,
    double? totalPrice,
    String? clientName,
    DateTime? saleDate,
    bool? isPaid,
    String? paymentMethod,
    String? inventoryItemId,
    double? inventoryQuantityUsed,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Sale(
      id: id ?? this.id,
      perfumeName: perfumeName ?? this.perfumeName,
      quantity: quantity ?? this.quantity,
      salePrice: salePrice ?? this.salePrice,
      totalPrice: totalPrice ?? this.totalPrice,
      clientName: clientName ?? this.clientName,
      saleDate: saleDate ?? this.saleDate,
      isPaid: isPaid ?? this.isPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      inventoryQuantityUsed: inventoryQuantityUsed ?? this.inventoryQuantityUsed,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'perfumeName': perfumeName,
      'quantity': quantity,
      'salePrice': salePrice,
      'totalPrice': totalPrice,
      'clientName': clientName,
      'saleDate': saleDate.toIso8601String(),
      'isPaid': isPaid,
      'paymentMethod': paymentMethod,
      'inventoryItemId': inventoryItemId,
      'inventoryQuantityUsed': inventoryQuantityUsed,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'],
      perfumeName: json['perfumeName'],
      quantity: json['quantity'],
      salePrice: json['salePrice'],
      totalPrice: json['totalPrice'],
      clientName: json['clientName'],
      saleDate: DateTime.parse(json['saleDate']),
      isPaid: json['isPaid'],
      paymentMethod: json['paymentMethod'],
      inventoryItemId: json['inventoryItemId'],
      inventoryQuantityUsed: json['inventoryQuantityUsed']?.toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
