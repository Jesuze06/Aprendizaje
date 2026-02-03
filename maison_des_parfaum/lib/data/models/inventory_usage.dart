/// Modelo para registrar qué inventario específico se usó en cada venta
/// Proporciona trazabilidad de qué material → en qué venta
class InventoryUsage {
  final String id;
  final String saleId; // ID de la venta
  final String inventoryItemId; // ID del item usado
  final String inventoryItemName; // Nombre del item
  final double quantityUsed; // Cantidad que se usó
  final String unit; // Unidad (ml, gr, unidad)
  final double costPerUnit; // Costo unitario
  final double totalCost; // quantityUsed × costPerUnit
  final String? notes;
  final DateTime usageDate;
  final DateTime createdAt;

  InventoryUsage({
    required this.id,
    required this.saleId,
    required this.inventoryItemId,
    required this.inventoryItemName,
    required this.quantityUsed,
    required this.unit,
    required this.costPerUnit,
    required this.totalCost,
    this.notes,
    required this.usageDate,
    required this.createdAt,
  });

  InventoryUsage copyWith({
    String? id,
    String? saleId,
    String? inventoryItemId,
    String? inventoryItemName,
    double? quantityUsed,
    String? unit,
    double? costPerUnit,
    double? totalCost,
    String? notes,
    DateTime? usageDate,
    DateTime? createdAt,
  }) {
    return InventoryUsage(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      inventoryItemName: inventoryItemName ?? this.inventoryItemName,
      quantityUsed: quantityUsed ?? this.quantityUsed,
      unit: unit ?? this.unit,
      costPerUnit: costPerUnit ?? this.costPerUnit,
      totalCost: totalCost ?? this.totalCost,
      notes: notes ?? this.notes,
      usageDate: usageDate ?? this.usageDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleId': saleId,
      'inventoryItemId': inventoryItemId,
      'inventoryItemName': inventoryItemName,
      'quantityUsed': quantityUsed,
      'unit': unit,
      'costPerUnit': costPerUnit,
      'totalCost': totalCost,
      'notes': notes,
      'usageDate': usageDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory InventoryUsage.fromJson(Map<String, dynamic> json) {
    return InventoryUsage(
      id: json['id'],
      saleId: json['saleId'],
      inventoryItemId: json['inventoryItemId'],
      inventoryItemName: json['inventoryItemName'],
      quantityUsed: (json['quantityUsed'] as num).toDouble(),
      unit: json['unit'],
      costPerUnit: (json['costPerUnit'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      notes: json['notes'],
      usageDate: DateTime.parse(json['usageDate']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
