import 'package:flutter/foundation.dart';
import '../../../data/models/partner_loan.dart';
import '../../../data/repositories/partner_loan_repository.dart';

/// Proveedor de estado para gestión de préstamos de socios
class PartnerLoanProvider extends ChangeNotifier {
  final PartnerLoanRepository _repository = PartnerLoanRepository();

  List<PartnerLoan> _loans = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<PartnerLoan> get loans => _loans;
  List<PartnerLoan> get pendingLoans => _loans.where((l) => !l.isReturned).toList();
  List<PartnerLoan> get returnedLoans => _loans.where((l) => l.isReturned).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Cargar todos los préstamos
  Future<void> loadLoans() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loans = await _repository.getAllLoans();
      print('✅ Préstamos cargados: ${_loans.length}');
    } catch (e) {
      _error = 'Error cargando préstamos: $e';
      print('❌ $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cargar préstamos de un socio específico
  Future<List<PartnerLoan>> loadLoansByPartner(String partnerName) async {
    try {
      return await _repository.getLoansByPartner(partnerName);
    } catch (e) {
      _error = 'Error cargando préstamos del socio: $e';
      print('❌ $_error');
      return [];
    }
  }

  /// Agregar nuevo préstamo
  Future<bool> addLoan(PartnerLoan loan) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.createLoan(loan);
      if (success) {
        _loans.add(loan);
        print('✅ Préstamo agregado');
        await loadLoans();
      }
      return success;
    } catch (e) {
      _error = 'Error agregando préstamo: $e';
      print('❌ $_error');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar préstamo
  Future<bool> updateLoan(PartnerLoan loan) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.updateLoan(loan);
      if (success) {
        final index = _loans.indexWhere((l) => l.id == loan.id);
        if (index != -1) {
          _loans[index] = loan;
        }
        print('✅ Préstamo actualizado');
      }
      return success;
    } catch (e) {
      _error = 'Error actualizando préstamo: $e';
      print('❌ $_error');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Marcar como devuelto
  Future<bool> returnLoan(String loanId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.returnLoan(loanId);
      if (success) {
        await loadLoans();
        print('✅ Préstamo marcado como devuelto');
      }
      return success;
    } catch (e) {
      _error = 'Error devolviendo préstamo: $e';
      print('❌ $_error');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Eliminar préstamo
  Future<bool> deleteLoan(String loanId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.deleteLoan(loanId);
      if (success) {
        _loans.removeWhere((l) => l.id == loanId);
        print('✅ Préstamo eliminado');
      }
      return success;
    } catch (e) {
      _error = 'Error eliminando préstamo: $e';
      print('❌ $_error');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener total de préstamos pendientes de un socio
  Future<double> getTotalPendingByPartner(String partnerName) async {
    try {
      return await _repository.getTotalPendingLoansByPartner(partnerName);
    } catch (e) {
      print('❌ Error obteniendo total: $e');
      return 0.0;
    }
  }

  /// Obtener total de todos los préstamos pendientes
  Future<double> getTotalPending() async {
    try {
      return await _repository.getTotalPendingLoans();
    } catch (e) {
      print('❌ Error obteniendo total pendiente: $e');
      return 0.0;
    }
  }

  /// Obtener resumen por socio
  Future<Map<String, dynamic>> getPartnerSummary(String partnerName) async {
    try {
      return await _repository.getLoanSummaryByPartner(partnerName);
    } catch (e) {
      print('❌ Error obteniendo resumen: $e');
      return {};
    }
  }
}
