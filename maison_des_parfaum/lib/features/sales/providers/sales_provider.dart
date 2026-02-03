import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/data/models/sale.dart';
import 'package:maison_des_parfaum/data/repositories/sales_repository.dart';

class SalesProvider extends ChangeNotifier {
  final SalesRepository _repository = SalesRepository();

  List<Sale> _allSales = [];
  List<Sale> _pendingSales = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Sale> get allSales => _allSales;
  List<Sale> get pendingSales => _pendingSales;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar todas las ventas
  Future<void> loadAllSales() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allSales = await _repository.getAllSales();
      _pendingSales = await _repository.getPendingSales();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Agregar venta
  Future<void> addSale(Sale sale) async {
    try {
      await _repository.createSale(sale);
      _allSales.add(sale);
      if (!sale.isPaid) {
        _pendingSales.add(sale);
      }
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Actualizar venta
  Future<void> updateSale(Sale sale) async {
    try {
      await _repository.updateSale(sale);
      final indexAll = _allSales.indexWhere((s) => s.id == sale.id);
      if (indexAll >= 0) {
        _allSales[indexAll] = sale;
      }
      final indexPending = _pendingSales.indexWhere((s) => s.id == sale.id);
      if (sale.isPaid && indexPending >= 0) {
        _pendingSales.removeAt(indexPending);
      } else if (!sale.isPaid && indexPending < 0) {
        _pendingSales.add(sale);
      }
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Eliminar venta
  Future<void> deleteSale(String id) async {
    try {
      await _repository.deleteSale(id);
      _allSales.removeWhere((sale) => sale.id == id);
      _pendingSales.removeWhere((sale) => sale.id == id);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Obtener ingresos totales
  Future<double> getTotalRevenue() async {
    try {
      return await _repository.getTotalRevenue();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }

  // Obtener ingresos pagados
  Future<double> getTotalPaidRevenue() async {
    try {
      return await _repository.getTotalPaidRevenue();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }
}
