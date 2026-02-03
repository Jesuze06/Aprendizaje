import 'dart:convert';

/// Modelo para registrar compras de potes/envases
/// Una compra puede contener múltiples tamaños de potes
class BottlePurchase {
  final String id;
  final String name; // "Compra de Potes - 22/12/2025"
  final int totalQuantity; // Total de potes comprados
  final double totalCost; // Costo total de la compra
  final DateTime purchaseDate;
  final String? provider; // Proveedor
  final List<BottleDetail> details; // Desglose por tamaño
  final String? notes; // Notas generales
  final DateTime createdAt;
  final DateTime updatedAt;

  BottlePurchase({
    required this.id,
    required this.name,
    required this.totalQuantity,
    required this.totalCost,
    required this.purchaseDate,
    this.provider,
    required this.details,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Copiar con cambios
  BottlePurchase copyWith({
    String? id,
    String? name,
    int? totalQuantity,
    double? totalCost,
    DateTime? purchaseDate,
    String? provider,
    List<BottleDetail>? details,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BottlePurchase(
      id: id ?? this.id,
      name: name ?? this.name,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      totalCost: totalCost ?? this.totalCost,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      provider: provider ?? this.provider,
      details: details ?? this.details,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'totalQuantity': totalQuantity,
      'totalCost': totalCost,
      'purchaseDate': purchaseDate.toIso8601String(),
      'provider': provider,
      'details': jsonEncode(details.map((d) => d.toJson()).toList()),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Convertir desde JSON
  factory BottlePurchase.fromJson(Map<String, dynamic> json) {
    final detailsList = <BottleDetail>[];
    try {
      if (json['details'] is String) {
        final decoded = jsonDecode(json['details']) as List;
        detailsList.addAll(
          decoded.map((d) => BottleDetail.fromJson(d as Map<String, dynamic>)),
        );
      } else if (json['details'] is List) {
        detailsList.addAll(
          (json['details'] as List).map((d) => BottleDetail.fromJson(d as Map<String, dynamic>)),
        );
      }
    } catch (e) {
      print('Error parsing bottle details: $e');
    }

    return BottlePurchase(
      id: json['id'],
      name: json['name'],
      totalQuantity: json['totalQuantity'],
      totalCost: (json['totalCost'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate']),
      provider: json['provider'],
      details: detailsList,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

/// Detalle de cada tamaño en una compra
class BottleDetail {
  final String size; // "30ml", "50ml", etc
  final int quantity; // Cantidad de potes de este tamaño
  final double costPerUnit; // Costo unitario
  final double? minimumThreshold; // Umbral mínimo
  final String? notes; // Notas específicas para este tamaño

  BottleDetail({
    required this.size,
    required this.quantity,
    required this.costPerUnit,
    this.minimumThreshold,
    this.notes,
  });

  /// Costo total para este tamaño
  double get totalCost => quantity * costPerUnit;

  Map<String, dynamic> toJson() {
    return {
      'size': size,
      'quantity': quantity,
      'costPerUnit': costPerUnit,
      'minimumThreshold': minimumThreshold,
      'notes': notes,
    };
  }

  factory BottleDetail.fromJson(Map<String, dynamic> json) {
    return BottleDetail(
      size: json['size'],
      quantity: json['quantity'],
      costPerUnit: (json['costPerUnit'] as num).toDouble(),
      minimumThreshold: json['minimumThreshold'] != null ? (json['minimumThreshold'] as num).toDouble() : null,
      notes: json['notes'],
    );
  }
}
