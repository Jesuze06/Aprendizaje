import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/data/models/expense.dart';
import 'package:maison_des_parfaum/data/repositories/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository _repository = ExpenseRepository();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar gastos
  Future<void> loadExpenses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _repository.getAllExpenses();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Agregar gasto
  Future<void> addExpense(Expense expense) async {
    try {
      await _repository.createExpense(expense);
      _expenses.add(expense);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Actualizar gasto
  Future<void> updateExpense(Expense expense) async {
    try {
      await _repository.updateExpense(expense);
      final index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index >= 0) {
        _expenses[index] = expense;
      }
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Eliminar gasto
  Future<void> deleteExpense(String id) async {
    try {
      await _repository.deleteExpense(id);
      _expenses.removeWhere((expense) => expense.id == id);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Obtener gastos totales
  Future<double> getTotalExpenses() async {
    try {
      return await _repository.getTotalExpenses();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }

  // Filtrar por tipo (todos los gastos)
  Future<void> filterByType(String type) async {
    try {
      // Filtramos manualmente de la lista cargada
      _expenses = _expenses.where((e) => e.expenseType == type).toList();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
