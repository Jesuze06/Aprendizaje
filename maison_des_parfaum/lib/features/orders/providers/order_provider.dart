import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/data/models/order.dart';
import 'package:maison_des_parfaum/data/repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();

  List<Order> _allOrders = [];
  List<Order> _pendingOrders = [];
  List<Order> _processOrders = [];
  List<Order> _deliveredOrders = [];
  List<Order> _cancelledOrders = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Order> get allOrders => _allOrders;
  List<Order> get pendingOrders => _pendingOrders;
  List<Order> get processOrders => _processOrders;
  List<Order> get deliveredOrders => _deliveredOrders;
  List<Order> get cancelledOrders => _cancelledOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar todos los encargos
  Future<void> loadAllOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allOrders = await _repository.getAllOrders();
      _filterByStatus();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Filtrar por estado
  void _filterByStatus() {
    _pendingOrders = _allOrders
        .where((order) => order.status == 'pendiente')
        .toList();
    _processOrders = _allOrders
        .where((order) => order.status == 'en_proceso')
        .toList();
    _deliveredOrders = _allOrders
        .where((order) => order.status == 'entregado')
        .toList();
    _cancelledOrders = _allOrders
        .where((order) => order.status == 'cancelado')
        .toList();
  }

  // Agregar encargo
  Future<void> addOrder(Order order) async {
    try {
      await _repository.createOrder(order);
      _allOrders.add(order);
      _filterByStatus();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Actualizar encargo
  Future<void> updateOrder(Order order) async {
    try {
      await _repository.updateOrder(order);
      final index = _allOrders.indexWhere((o) => o.id == order.id);
      if (index >= 0) {
        _allOrders[index] = order;
      }
      _filterByStatus();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Eliminar encargo
  Future<void> deleteOrder(String id) async {
    try {
      await _repository.deleteOrder(id);
      _allOrders.removeWhere((order) => order.id == id);
      _filterByStatus();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Obtener valor total de encargos pendientes
  Future<double> getTotalPendingOrdersValue() async {
    try {
      return await _repository.getTotalPendingOrdersValue();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }
}
