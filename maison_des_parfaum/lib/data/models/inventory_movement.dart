/// Modelo para registrar movimientos de inventario
/// Auditoría completa de entrada/salida de materiales
class InventoryMovement {
  final String id;
  final String inventoryItemId; // ID del item de inventario
  final String inventoryItemName; // Nombre del item para referencia rápida
  final String movementType; // "compra", "venta", "ajuste", "devolucion"
  final double quantity; // Cantidad movida
  final String unit; // "unidad", "ml", "gr", etc
  final double unitCost; // Costo unitario
  final double totalAmount; // quantity × unitCost
  final DateTime movementDate;
  final String? reference; // ID de venta, compra, etc
  final String? referenceType; // "Sale", "Purchase", "Adjustment"
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  InventoryMovement({
    required this.id,
    required this.inventoryItemId,
    required this.inventoryItemName,
    required this.movementType,
    required this.quantity,
    required this.unit,
    required this.unitCost,
    required this.totalAmount,
    required this.movementDate,
    this.reference,
    this.referenceType,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  InventoryMovement copyWith({
    String? id,
    String? inventoryItemId,
    String? inventoryItemName,
    String? movementType,
    double? quantity,
    String? unit,
    double? unitCost,
    double? totalAmount,
    DateTime? movementDate,
    String? reference,
    String? referenceType,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryMovement(
      id: id ?? this.id,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      inventoryItemName: inventoryItemName ?? this.inventoryItemName,
      movementType: movementType ?? this.movementType,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitCost: unitCost ?? this.unitCost,
      totalAmount: totalAmount ?? this.totalAmount,
      movementDate: movementDate ?? this.movementDate,
      reference: reference ?? this.reference,
      referenceType: referenceType ?? this.referenceType,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryItemId': inventoryItemId,
      'inventoryItemName': inventoryItemName,
      'movementType': movementType,
      'quantity': quantity,
      'unit': unit,
      'unitCost': unitCost,
      'totalAmount': totalAmount,
      'movementDate': movementDate.toIso8601String(),
      'reference': reference,
      'referenceType': referenceType,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InventoryMovement.fromJson(Map<String, dynamic> json) {
    return InventoryMovement(
      id: json['id'],
      inventoryItemId: json['inventoryItemId'],
      inventoryItemName: json['inventoryItemName'],
      movementType: json['movementType'],
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'],
      unitCost: (json['unitCost'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      movementDate: DateTime.parse(json['movementDate']),
      reference: json['reference'],
      referenceType: json['referenceType'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
