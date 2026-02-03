import 'package:maison_des_parfaum/data/models/models.dart';
import 'package:maison_des_parfaum/data/services/database_service.dart';
import 'package:uuid/uuid.dart';

/// Repositorio para Ventas
class SalesRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Obtener todas las ventas
  Future<List<Sale>> getAllSales() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query('sales');
      return maps.map((map) => Sale.fromJson(map)).toList();
    } catch (e) {
      print('Error al cargar ventas: $e');
      return [];
    }
  }

  /// Crear nueva venta
  Future<String?> createSale(Sale sale) async {
    try {
      final db = await _databaseService.database;
      final id = sale.id.isEmpty ? const Uuid().v4() : sale.id;
      final newSale = sale.copyWith(id: id);
      await db.insert('sales', newSale.toJson());
      return id;
    } catch (e) {
      print('Error al crear venta: $e');
      return null;
    }
  }

  /// Actualizar venta
  Future<bool> updateSale(Sale sale) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        'sales',
        sale.toJson(),
        where: 'id = ?',
        whereArgs: [sale.id],
      );
      return count > 0;
    } catch (e) {
      print('Error al actualizar venta: $e');
      return false;
    }
  }

  /// Eliminar venta
  Future<bool> deleteSale(String id) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        'sales',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error al eliminar venta: $e');
      return false;
    }
  }

  /// Obtener ventas pagadas
  Future<List<Sale>> getPaidSales() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'sales',
        where: 'isPaid = ?',
        whereArgs: [1],
      );
      return maps.map((map) => Sale.fromJson(map)).toList();
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  /// Obtener ventas pendientes
  Future<List<Sale>> getPendingSales() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'sales',
        where: 'isPaid = ?',
        whereArgs: [0],
      );
      return maps.map((map) => Sale.fromJson(map)).toList();
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  /// Total de ingresos
  Future<double> getTotalRevenue() async {
    try {
      final sales = await getAllSales();
      double total = 0.0;
      for (var sale in sales) {
        total += sale.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error: $e');
      return 0.0;
    }
  }

  /// Total pagado
  Future<double> getTotalPaidRevenue() async {
    try {
      final sales = await getPaidSales();
      double total = 0.0;
      for (var sale in sales) {
        total += sale.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error: $e');
      return 0.0;
    }
  }

  /// Total pendiente por cobrar
  Future<double> getTotalPendingRevenue() async {
    try {
      final sales = await getPendingSales();
      double total = 0.0;
      for (var sale in sales) {
        total += sale.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error: $e');
      return 0.0;
    }
  }

  /// Ventas por cliente
  Future<Map<String, double>> getSalesByClient() async {
    try {
      final sales = await getAllSales();
      final map = <String, double>{};
      for (final sale in sales) {
        final client = sale.clientName ?? 'Sin nombre';
        map[client] = (map[client] ?? 0) + sale.totalPrice;
      }
      return map;
    } catch (e) {
      print('Error: $e');
      return {};
    }
  }
}
