import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/data/models/inventory_item.dart';
import 'package:maison_des_parfaum/data/repositories/inventory_repository.dart';

class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repository = InventoryRepository();

  List<InventoryItem> _items = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<InventoryItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<InventoryItem> get lowStockItems =>
      _items.where((item) => item.isLowStock).toList();

  // Cargar todos los items
  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.getAllItems();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Agregar item
  Future<void> addItem(InventoryItem item) async {
    try {
      await _repository.createItem(item);
      // Verificar si el item ya existe en la lista (por ID)
      final existingIndex = _items.indexWhere((i) => i.id == item.id);
      if (existingIndex >= 0) {
        // Si existe, reemplazarlo (para mantener consistencia con BD)
        _items[existingIndex] = item;
      } else {
        // Si no existe, agregarlo
        _items.add(item);
      }
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Actualizar item
  Future<void> updateItem(InventoryItem item) async {
    try {
      await _repository.updateItem(item);
      final index = _items.indexWhere((i) => i.id == item.id);
      if (index >= 0) {
        _items[index] = item;
      }
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Eliminar item
  Future<void> deleteItem(String id) async {
    try {
      await _repository.deleteItem(id);
      _items.removeWhere((item) => item.id == id);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Buscar por nombre
  Future<void> searchByName(String name) async {
    try {
      _items = await _repository.searchByName(name);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Obtener costo total del inventario
  Future<double> getTotalCost() async {
    try {
      return await _repository.getTotalInventoryCost();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }
}
