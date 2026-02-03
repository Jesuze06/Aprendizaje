import 'package:maison_des_parfaum/data/models/models.dart';
import 'package:maison_des_parfaum/data/repositories/inventory_repository.dart';
import 'package:maison_des_parfaum/data/repositories/sales_repository.dart';
import 'package:maison_des_parfaum/data/repositories/expense_repository.dart';
import 'package:maison_des_parfaum/data/repositories/order_repository.dart';

/// Repositorio de Finanzas - Centraliza cálculos financieros
class FinanceRepository {
  final InventoryRepository _inventoryRepo = InventoryRepository();
  final SalesRepository _salesRepo = SalesRepository();
  final ExpenseRepository _expenseRepo = ExpenseRepository();
  final OrderRepository _orderRepo = OrderRepository();

  /// Generar resumen financiero completo
  Future<FinancialSummary> getFinancialSummary() async {
    final now = DateTime.now();

    // Cargar datos en paralelo
    final inventoryCost = await _inventoryRepo.getTotalInventoryCost();
    final totalRevenue = await _salesRepo.getTotalRevenue();
    final totalPaid = await _salesRepo.getTotalPaidRevenue();
    final totalPending = await _salesRepo.getTotalPendingRevenue();
    final totalExpenses = await _expenseRepo.getTotalExpenses();
    final expensesByType = await _expenseRepo.getExpensesByType();
    final totalPendingOrders = await _orderRepo.getTotalPendingOrdersValue();
    final pendingOrdersCount = await _orderRepo.countPendingOrders();
    await _salesRepo.getSalesByClient();

    // Calcular deudas por cliente
    final debtsByClient = <String, double>{};
    final pendingSales = await _salesRepo.getPendingSales();
    for (final sale in pendingSales) {
      final client = sale.clientName ?? 'Sin nombre';
      debtsByClient[client] = (debtsByClient[client] ?? 0) + sale.totalPrice;
    }
    final totalClientDebts =
        debtsByClient.values.fold(0.0, (sum, debt) => sum + debt);

    // Calcular ganancias
    final grossProfit = totalRevenue - totalExpenses;
    final estimatedProfit = (totalRevenue + totalPendingOrders) - totalExpenses;

    return FinancialSummary(
      dateGenerated: now,
      totalInventoryCost: inventoryCost,
      totalSalesRevenue: totalRevenue,
      totalPaidSales: totalPaid,
      totalPendingSales: totalPending,
      totalExpenses: totalExpenses,
      expensesByType: expensesByType,
      totalPendingOrders: totalPendingOrders,
      pendingOrdersCount: pendingOrdersCount,
      grossProfit: grossProfit,
      estimatedProfit: estimatedProfit,
      totalClientDebts: totalClientDebts,
      debtsByClient: debtsByClient,
    );
  }

  /// Obtener ganancia neta (lo que realmente ganas)
  Future<double> getNetProfit() async {
    final summary = await getFinancialSummary();
    return summary.grossProfit;
  }

  /// Obtener retorno de inversión (ROI)
  Future<double> getROI() async {
    final summary = await getFinancialSummary();
    if (summary.totalInventoryCost == 0) return 0;
    return (summary.grossProfit / summary.totalInventoryCost) * 100;
  }
}
