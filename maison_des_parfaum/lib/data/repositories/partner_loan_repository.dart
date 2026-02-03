import '../models/partner_loan.dart';
import '../services/database_service.dart';

/// Repositorio para operaciones CRUD de préstamos de socios
class PartnerLoanRepository {
  final DatabaseService _dbService = DatabaseService();

  /// Obtener todos los préstamos
  Future<List<PartnerLoan>> getAllLoans() async {
    try {
      final db = await _dbService.database;
      final result = await db.query('partner_loans', orderBy: 'loanDate DESC');
      return result.map((json) => PartnerLoan.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error obteniendo préstamos: $e');
      return [];
    }
  }

  /// Obtener préstamos por socio
  Future<List<PartnerLoan>> getLoansByPartner(String partnerName) async {
    try {
      final db = await _dbService.database;
      final result = await db.query(
        'partner_loans',
        where: 'partnerName = ?',
        whereArgs: [partnerName],
        orderBy: 'loanDate DESC',
      );
      return result.map((json) => PartnerLoan.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error obteniendo préstamos del socio: $e');
      return [];
    }
  }

  /// Obtener préstamos pendientes por socio
  Future<List<PartnerLoan>> getPendingLoansByPartner(String partnerName) async {
    try {
      final db = await _dbService.database;
      final result = await db.query(
        'partner_loans',
        where: 'partnerName = ? AND isReturned = 0',
        whereArgs: [partnerName],
        orderBy: 'loanDate DESC',
      );
      return result.map((json) => PartnerLoan.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error obteniendo préstamos pendientes: $e');
      return [];
    }
  }

  /// Crear nuevo préstamo
  Future<bool> createLoan(PartnerLoan loan) async {
    try {
      final db = await _dbService.database;
      await db.insert('partner_loans', loan.toJson());
      print('✅ Préstamo creado: ${loan.id}');
      return true;
    } catch (e) {
      print('❌ Error creando préstamo: $e');
      return false;
    }
  }

  /// Actualizar préstamo
  Future<bool> updateLoan(PartnerLoan loan) async {
    try {
      final db = await _dbService.database;
      await db.update(
        'partner_loans',
        loan.toJson(),
        where: 'id = ?',
        whereArgs: [loan.id],
      );
      print('✅ Préstamo actualizado: ${loan.id}');
      return true;
    } catch (e) {
      print('❌ Error actualizando préstamo: $e');
      return false;
    }
  }

  /// Marcar préstamo como devuelto
  Future<bool> returnLoan(String loanId) async {
    try {
      final db = await _dbService.database;
      await db.update(
        'partner_loans',
        {
          'isReturned': 1,
          'returnDate': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [loanId],
      );
      print('✅ Préstamo marcado como devuelto: $loanId');
      return true;
    } catch (e) {
      print('❌ Error devolviendo préstamo: $e');
      return false;
    }
  }

  /// Eliminar préstamo
  Future<bool> deleteLoan(String loanId) async {
    try {
      final db = await _dbService.database;
      await db.delete(
        'partner_loans',
        where: 'id = ?',
        whereArgs: [loanId],
      );
      print('✅ Préstamo eliminado: $loanId');
      return true;
    } catch (e) {
      print('❌ Error eliminando préstamo: $e');
      return false;
    }
  }

  /// Obtener total de préstamos pendientes por socio
  Future<double> getTotalPendingLoansByPartner(String partnerName) async {
    try {
      final db = await _dbService.database;
      final result = await db.query(
        'partner_loans',
        columns: ['amount'],
        where: 'partnerName = ? AND isReturned = 0',
        whereArgs: [partnerName],
      );
      
      double total = 0.0;
      for (var row in result) {
        total += (row['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('❌ Error calculando total de préstamos: $e');
      return 0.0;
    }
  }

  /// Obtener total de todos los préstamos pendientes
  Future<double> getTotalPendingLoans() async {
    try {
      final db = await _dbService.database;
      final result = await db.query(
        'partner_loans',
        columns: ['amount'],
        where: 'isReturned = 0',
      );
      
      double total = 0.0;
      for (var row in result) {
        total += (row['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('❌ Error calculando total de préstamos pendientes: $e');
      return 0.0;
    }
  }

  /// Obtener total de préstamos devueltos
  Future<double> getTotalReturnedLoans() async {
    try {
      final db = await _dbService.database;
      final result = await db.query(
        'partner_loans',
        columns: ['amount'],
        where: 'isReturned = 1',
      );
      
      double total = 0.0;
      for (var row in result) {
        total += (row['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('❌ Error calculando total de préstamos devueltos: $e');
      return 0.0;
    }
  }

  /// Obtener resumen de préstamos por socio
  Future<Map<String, dynamic>> getLoanSummaryByPartner(String partnerName) async {
    try {
      final allLoans = await getLoansByPartner(partnerName);
      final pendingLoans = await getPendingLoansByPartner(partnerName);
      final totalPending = await getTotalPendingLoansByPartner(partnerName);

      double totalReturned = 0.0;
      for (var loan in allLoans.where((l) => l.isReturned)) {
        totalReturned += loan.amount;
      }

      return {
        'partnerName': partnerName,
        'totalLoans': allLoans.length,
        'totalAmount': allLoans.fold<double>(0.0, (sum, loan) => sum + loan.amount),
        'pendingCount': pendingLoans.length,
        'pendingAmount': totalPending,
        'returnedCount': allLoans.where((l) => l.isReturned).length,
        'returnedAmount': totalReturned,
      };
    } catch (e) {
      print('❌ Error obteniendo resumen de préstamos: $e');
      return {};
    }
  }
}
