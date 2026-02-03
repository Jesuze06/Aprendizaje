import 'package:maison_des_parfaum/data/models/models.dart';
import 'package:maison_des_parfaum/data/services/database_service.dart';
import 'package:uuid/uuid.dart';

/// Repositorio para Gastos
class ExpenseRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Obtener todos los gastos
  Future<List<Expense>> getAllExpenses() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query('expenses');
      return maps.map((map) => Expense.fromJson(map)).toList();
    } catch (e) {
      print('Error al cargar gastos: $e');
      return [];
    }
  }

  /// Crear nuevo gasto
  Future<String?> createExpense(Expense expense) async {
    try {
      final db = await _databaseService.database;
      final id = expense.id.isEmpty ? const Uuid().v4() : expense.id;
      final newExpense = expense.copyWith(id: id);
      await db.insert('expenses', newExpense.toJson());
      return id;
    } catch (e) {
      print('Error al crear gasto: $e');
      return null;
    }
  }

  /// Actualizar gasto
  Future<bool> updateExpense(Expense expense) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        'expenses',
        expense.toJson(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );
      return count > 0;
    } catch (e) {
      print('Error al actualizar gasto: $e');
      return false;
    }
  }

  /// Eliminar gasto
  Future<bool> deleteExpense(String id) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error al eliminar gasto: $e');
      return false;
    }
  }

  /// Total de gastos
  Future<double> getTotalExpenses() async {
    try {
      final expenses = await getAllExpenses();
      double total = 0.0;
      for (var expense in expenses) {
        total += expense.amount;
      }
      return total;
    } catch (e) {
      print('Error: $e');
      return 0.0;
    }
  }

  /// Gastos por tipo
  Future<Map<String, double>> getExpensesByType() async {
    try {
      final expenses = await getAllExpenses();
      final map = <String, double>{};
      for (final exp in expenses) {
        map[exp.expenseType] = (map[exp.expenseType] ?? 0) + exp.amount;
      }
      return map;
    } catch (e) {
      print('Error: $e');
      return {};
    }
  }

  /// Gastos en rango de fechas
  Future<List<Expense>> getExpensesByDateRange(
      DateTime start, DateTime end) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        'expenses',
        where: 'date BETWEEN ? AND ?',
        whereArgs: [start.toIso8601String(), end.toIso8601String()],
      );
      return maps.map((map) => Expense.fromJson(map)).toList();
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }
}
