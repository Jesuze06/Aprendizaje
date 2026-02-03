import 'package:sqflite/sqflite.dart';
import 'package:maison_des_parfaum/data/models/models.dart';
import 'package:maison_des_parfaum/data/services/database_service.dart';
import 'package:uuid/uuid.dart';

/// Repositorio para Inventario
class InventoryRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Obtener todos los materiales
  Future<List<InventoryItem>> getAllItems() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query('inventory_items');
      return maps.map((map) => InventoryItem.fromJson(map)).toList();
    } catch (e) {
      print('Error al cargar inventario: $e');
      return [];
    }
  }

  /// Obtener un material por ID
  Future<InventoryItem?> getItemById(String id) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'inventory_items',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return InventoryItem.fromJson(maps.first);
      }
      return null;
    } catch (e) {
      print('Error al obtener material: $e');
      return null;
    }
  }

  /// Crear nuevo material (o actualizar si existe)
  Future<String?> createItem(InventoryItem item) async {
    try {
      final db = await _databaseService.database;
      final id = item.id.isEmpty ? const Uuid().v4() : item.id;
      final newItem = item.copyWith(id: id);
      // Usar REPLACE para evitar duplicados: si existe, actualiza; si no, inserta
      await db.insert(
        'inventory_items',
        newItem.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return id;
    } catch (e) {
      print('Error al crear material: $e');
      return null;
    }
  }

  /// Actualizar material
  Future<bool> updateItem(InventoryItem item) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        'inventory_items',
        item.toJson(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      return count > 0;
    } catch (e) {
      print('Error al actualizar material: $e');
      return false;
    }
  }

  /// Eliminar material
  Future<bool> deleteItem(String id) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        'inventory_items',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error al eliminar material: $e');
      return false;
    }
  }

  /// Obtener materiales con stock bajo
  Future<List<InventoryItem>> getLowStockItems() async {
    try {
      final allItems = await getAllItems();
      return allItems.where((item) => item.isLowStock).toList();
    } catch (e) {
      print('Error al obtener stock bajo: $e');
      return [];
    }
  }

  /// Calcular costo total de inventario
  Future<double> getTotalInventoryCost() async {
    try {
      final items = await getAllItems();
      double total = 0.0;
      for (var item in items) {
        total += item.totalCost;
      }
      return total;
    } catch (e) {
      print('Error al calcular costo: $e');
      return 0.0;
    }
  }

  /// Buscar materiales por nombre
  Future<List<InventoryItem>> searchByName(String query) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'inventory_items',
        where: 'name LIKE ?',
        whereArgs: ['%$query%'],
      );
      return maps.map((map) => InventoryItem.fromJson(map)).toList();
    } catch (e) {
      print('Error en búsqueda: $e');
      return [];
    }
  }
}
