import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/models/inventory_usage.dart';

/// Provider para rastrear qué inventario se usa en cada venta
class InventoryUsageProvider extends ChangeNotifier {
  final List<InventoryUsage> _usages = [];

  List<InventoryUsage> get usages => List.unmodifiable(_usages);

  /// Registrar uso de inventario en una venta
  void recordUsage({
    required String saleId,
    required String inventoryItemId,
    required String inventoryItemName,
    required double quantityUsed,
    required String unit,
    required double costPerUnit,
  }) {
    final usage = InventoryUsage(
      id: const Uuid().v4(),
      saleId: saleId,
      inventoryItemId: inventoryItemId,
      inventoryItemName: inventoryItemName,
      quantityUsed: quantityUsed,
      unit: unit,
      costPerUnit: costPerUnit,
      totalCost: quantityUsed * costPerUnit,
      usageDate: DateTime.now(),
      createdAt: DateTime.now(),
    );
    _usages.add(usage);
    notifyListeners();
  }

  /// Obtener uso por venta
  List<InventoryUsage> getUsagesBySale(String saleId) {
    return _usages.where((u) => u.saleId == saleId).toList();
  }

  /// Obtener uso de un item específico
  List<InventoryUsage> getUsagesByItem(String itemId) {
    return _usages.where((u) => u.inventoryItemId == itemId).toList();
  }

  /// Obtener uso reciente (últimos N registros)
  List<InventoryUsage> getRecentUsage({int limit = 30}) {
    final sorted = List<InventoryUsage>.from(_usages);
    sorted.sort((a, b) => b.usageDate.compareTo(a.usageDate));
    return sorted.take(limit).toList();
  }

  /// Obtener uso en un rango de fechas
  List<InventoryUsage> getUsageByDateRange(DateTime startDate, DateTime endDate) {
    return _usages.where((u) {
      return u.usageDate.isAfter(startDate) && u.usageDate.isBefore(endDate);
    }).toList();
  }

  /// Estadísticas de uso por item
  Map<String, dynamic> getItemUsageStats(String itemId) {
    final itemUsages = getUsagesByItem(itemId);
    double totalQuantity = 0;
    double totalCost = 0;
    int usageCount = 0;

    for (final usage in itemUsages) {
      totalQuantity += usage.quantityUsed;
      totalCost += usage.totalCost;
      usageCount++;
    }

    return {
      'totalQuantity': totalQuantity,
      'totalCost': totalCost,
      'usageCount': usageCount,
      'averagePerUse': usageCount > 0 ? totalQuantity / usageCount : 0,
    };
  }

  /// Eliminar usos de una venta (si se borra la venta)
  void removeUsageForSale(String saleId) {
    _usages.removeWhere((u) => u.saleId == saleId);
    notifyListeners();
  }

  /// Limpiar (para testing)
  void clear() {
    _usages.clear();
    notifyListeners();
  }
}
