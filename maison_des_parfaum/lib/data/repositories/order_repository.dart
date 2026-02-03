import 'package:maison_des_parfaum/data/models/models.dart';
import 'package:maison_des_parfaum/data/services/database_service.dart';
import 'package:uuid/uuid.dart';

/// Repositorio para Órdenes
class OrderRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Obtener todas las órdenes
  Future<List<Order>> getAllOrders() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query('orders');
      return maps.map((map) => Order.fromJson(map)).toList();
    } catch (e) {
      print('Error al cargar órdenes: $e');
      return [];
    }
  }

  /// Crear nueva orden
  Future<String?> createOrder(Order order) async {
    try {
      final db = await _databaseService.database;
      final id = order.id.isEmpty ? const Uuid().v4() : order.id;
      final newOrder = order.copyWith(id: id);
      await db.insert('orders', newOrder.toJson());
      return id;
    } catch (e) {
      print('Error al crear orden: $e');
      return null;
    }
  }

  /// Actualizar orden
  Future<bool> updateOrder(Order order) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        'orders',
        order.toJson(),
        where: 'id = ?',
        whereArgs: [order.id],
      );
      return count > 0;
    } catch (e) {
      print('Error al actualizar orden: $e');
      return false;
    }
  }

  /// Eliminar orden
  Future<bool> deleteOrder(String id) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        'orders',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error al eliminar orden: $e');
      return false;
    }
  }

  /// Obtener órdenes por estado
  Future<List<Order>> getOrdersByStatus(String status) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'orders',
        where: 'status = ?',
        whereArgs: [status],
      );
      return maps.map((map) => Order.fromJson(map)).toList();
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  /// Obtener órdenes pendientes
  Future<List<Order>> getPendingOrders() async {
    return getOrdersByStatus('pendiente');
  }

  /// Total de órdenes pendientes (dinero esperado)
  Future<double> getTotalPendingOrdersValue() async {
    try {
      final pendingOrders = await getPendingOrders();
      double total = 0.0;
      for (var order in pendingOrders) {
        total += order.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error: $e');
      return 0.0;
    }
  }

  /// Contar órdenes pendientes
  Future<int> countPendingOrders() async {
    try {
      final pending = await getPendingOrders();
      return pending.length;
    } catch (e) {
      print('Error: $e');
      return 0;
    }
  }
}
