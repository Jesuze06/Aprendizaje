import 'package:flutter/material.dart';
import 'package:maison_des_parfaum/data/models/financial_summary.dart';
import 'package:maison_des_parfaum/data/repositories/finance_repository.dart';

class FinanceProvider extends ChangeNotifier {
  final FinanceRepository _repository = FinanceRepository();

  FinancialSummary? _summary;
  bool _isLoading = false;
  String? _error;

  // Getters
  FinancialSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar resumen financiero
  Future<void> loadFinancialSummary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _summary = await _repository.getFinancialSummary();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Obtener ganancia neta
  Future<double> getNetProfit() async {
    try {
      return await _repository.getNetProfit();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }

  // Obtener ROI (Return on Investment)
  Future<double> getROI() async {
    try {
      return await _repository.getROI();
    } catch (e) {
      _error = e.toString();
      return 0.0;
    }
  }
}
