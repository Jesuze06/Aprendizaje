import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/models/inventory_movement.dart';

/// Provider para gestionar movimientos de inventario
class InventoryMovementProvider extends ChangeNotifier {
  final List<InventoryMovement> _movements = [];

  List<InventoryMovement> get movements => List.unmodifiable(_movements);

  /// Agregar nuevo movimiento
  void addMovement(InventoryMovement movement) {
    _movements.add(movement);
    notifyListeners();
  }

  /// Crear movimiento de compra (entrada)
  void recordPurchase({
    required String inventoryItemId,
    required String inventoryItemName,
    required double quantity,
    required String unit,
    required double unitCost,
    required String purchaseId,
  }) {
    final movement = InventoryMovement(
      id: const Uuid().v4(),
      inventoryItemId: inventoryItemId,
      inventoryItemName: inventoryItemName,
      movementType: 'compra',
      quantity: quantity,
      unit: unit,
      unitCost: unitCost,
      totalAmount: quantity * unitCost,
      movementDate: DateTime.now(),
      reference: purchaseId,
      referenceType: 'Purchase',
      notes: 'Compra registrada',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    addMovement(movement);
  }

  /// Crear movimiento de venta (salida)
  void recordSale({
    required String inventoryItemId,
    required String inventoryItemName,
    required double quantity,
    required String unit,
    required double unitCost,
    required String saleId,
  }) {
    final movement = InventoryMovement(
      id: const Uuid().v4(),
      inventoryItemId: inventoryItemId,
      inventoryItemName: inventoryItemName,
      movementType: 'venta',
      quantity: -quantity, // Negativo para indicar salida
      unit: unit,
      unitCost: unitCost,
      totalAmount: -(quantity * unitCost),
      movementDate: DateTime.now(),
      reference: saleId,
      referenceType: 'Sale',
      notes: 'Uso en venta',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    addMovement(movement);
  }

  /// Crear movimiento de ajuste
  void recordAdjustment({
    required String inventoryItemId,
    required String inventoryItemName,
    required double quantity,
    required String unit,
    required double unitCost,
    required String reason,
  }) {
    final movement = InventoryMovement(
      id: const Uuid().v4(),
      inventoryItemId: inventoryItemId,
      inventoryItemName: inventoryItemName,
      movementType: 'ajuste',
      quantity: quantity, // Puede ser positivo o negativo
      unit: unit,
      unitCost: unitCost,
      totalAmount: quantity * unitCost,
      movementDate: DateTime.now(),
      notes: reason,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    addMovement(movement);
  }

  /// Obtener movimientos de un item específico
  List<InventoryMovement> getMovementsByItem(String itemId) {
    return _movements.where((m) => m.inventoryItemId == itemId).toList();
  }

  /// Obtener movimientos por tipo
  List<InventoryMovement> getMovementsByType(String type) {
    return _movements.where((m) => m.movementType == type).toList();
  }

  /// Obtener movimientos de una venta específica
  List<InventoryMovement> getMovementsByReference(String referenceId) {
    return _movements.where((m) => m.reference == referenceId).toList();
  }

  /// Obtener movimientos recientes
  List<InventoryMovement> getRecentMovements({int limit = 20}) {
    final sorted = List<InventoryMovement>.from(_movements);
    sorted.sort((a, b) => b.movementDate.compareTo(a.movementDate));
    return sorted.take(limit).toList();
  }

  /// Estadísticas de un item
  Map<String, dynamic> getItemStats(String itemId) {
    final itemMovements = getMovementsByItem(itemId);
    double totalIn = 0;
    double totalOut = 0;
    double totalValue = 0;

    for (final movement in itemMovements) {
      if (movement.movementType == 'compra') {
        totalIn += movement.quantity;
      } else if (movement.movementType == 'venta') {
        totalOut += movement.quantity.abs();
      }
      totalValue += movement.totalAmount;
    }

    return {
      'totalIn': totalIn,
      'totalOut': totalOut,
      'balance': totalIn - totalOut,
      'totalValue': totalValue,
    };
  }

  /// Limpiar movimientos (para testing)
  void clear() {
    _movements.clear();
    notifyListeners();
  }
}
