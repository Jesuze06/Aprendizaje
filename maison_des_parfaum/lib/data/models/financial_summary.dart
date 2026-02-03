/// Modelo para el Corazón Financiero de la App
class FinancialSummary {
  final DateTime dateGenerated;
  
  // Inversión
  final double totalInventoryCost; // Total invertido en materiales
  
  // Ventas
  final double totalSalesRevenue; // Total vendido
  final double totalPaidSales; // Total pagado
  final double totalPendingSales; // Pendiente por cobrar
  
  // Gastos
  final double totalExpenses; // Total de gastos
  final Map<String, double> expensesByType; // Desglose por tipo
  
  // Órdenes pendientes
  final double totalPendingOrders; // Dinero esperado de órdenes
  final int pendingOrdersCount;
  
  // Ganancias
  final double grossProfit; // Ingresos - Gastos
  final double estimatedProfit; // Incluyendo órdenes pendientes
  
  // Deuda
  final double totalClientDebts; // Quién debe dinero
  final Map<String, double> debtsByClient; // Desglose por cliente

  FinancialSummary({
    required this.dateGenerated,
    required this.totalInventoryCost,
    required this.totalSalesRevenue,
    required this.totalPaidSales,
    required this.totalPendingSales,
    required this.totalExpenses,
    required this.expensesByType,
    required this.totalPendingOrders,
    required this.pendingOrdersCount,
    required this.grossProfit,
    required this.estimatedProfit,
    required this.totalClientDebts,
    required this.debtsByClient,
  });

  /// Convertir a JSON para almacenamiento
  Map<String, dynamic> toJson() {
    return {
      'dateGenerated': dateGenerated.toIso8601String(),
      'totalInventoryCost': totalInventoryCost,
      'totalSalesRevenue': totalSalesRevenue,
      'totalPaidSales': totalPaidSales,
      'totalPendingSales': totalPendingSales,
      'totalExpenses': totalExpenses,
      'expensesByType': expensesByType,
      'totalPendingOrders': totalPendingOrders,
      'pendingOrdersCount': pendingOrdersCount,
      'grossProfit': grossProfit,
      'estimatedProfit': estimatedProfit,
      'totalClientDebts': totalClientDebts,
      'debtsByClient': debtsByClient,
    };
  }

  /// Crear desde JSON
  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      dateGenerated: DateTime.parse(json['dateGenerated']),
      totalInventoryCost: json['totalInventoryCost'],
      totalSalesRevenue: json['totalSalesRevenue'],
      totalPaidSales: json['totalPaidSales'],
      totalPendingSales: json['totalPendingSales'],
      totalExpenses: json['totalExpenses'],
      expensesByType: Map<String, double>.from(json['expensesByType']),
      totalPendingOrders: json['totalPendingOrders'],
      pendingOrdersCount: json['pendingOrdersCount'],
      grossProfit: json['grossProfit'],
      estimatedProfit: json['estimatedProfit'],
      totalClientDebts: json['totalClientDebts'],
      debtsByClient: Map<String, double>.from(json['debtsByClient']),
    );
  }
}
