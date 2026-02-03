/// Modelo para Materiales e Insumos del Inventario
class InventoryItem {
  final String id;
  final String name;
  final double quantity; // En unidades (ml, gramos, potes, etc)
  final String unit; // "ml", "gr", "pote", "unidad"
  final double costPerUnit; // Costo unitario
  final DateTime purchaseDate;
  final String? provider; // Proveedor
  final double? minimumThreshold; // Mínimo recomendado
  final String category; // "material", "envase", "componente"
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.costPerUnit,
    required this.purchaseDate,
    this.provider,
    this.minimumThreshold,
    required this.category,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Total invertido en este material
  double get totalCost => quantity * costPerUnit;

  /// ¿Está bajo de stock?
  bool get isLowStock =>
      minimumThreshold != null && quantity < minimumThreshold!;

  /// Copiar con cambios
  InventoryItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? costPerUnit,
    DateTime? purchaseDate,
    String? provider,
    double? minimumThreshold,
    String? category,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      costPerUnit: costPerUnit ?? this.costPerUnit,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      provider: provider ?? this.provider,
      minimumThreshold: minimumThreshold ?? this.minimumThreshold,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convertir a JSON (para guardar en BD)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'costPerUnit': costPerUnit,
      'purchaseDate': purchaseDate.toIso8601String(),
      'provider': provider,
      'minimumThreshold': minimumThreshold,
      'category': category,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Crear desde JSON
  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      unit: json['unit'],
      costPerUnit: json['costPerUnit'],
      purchaseDate: DateTime.parse(json['purchaseDate']),
      provider: json['provider'],
      minimumThreshold: json['minimumThreshold'],
      category: json['category'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
