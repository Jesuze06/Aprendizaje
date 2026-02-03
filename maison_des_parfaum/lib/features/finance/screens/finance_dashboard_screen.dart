import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/features/finance/providers/finance_provider.dart';

/// Pantalla de Dashboard Financiero (Corazón de la app)
class FinanceDashboardScreen extends StatefulWidget {
  const FinanceDashboardScreen({Key? key}) : super(key: key);

  @override
  State<FinanceDashboardScreen> createState() => _FinanceDashboardScreenState();
}

class _FinanceDashboardScreenState extends State<FinanceDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().loadFinancialSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Finanzas'),
        elevation: 0,
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, financeProvider, _) {
          if (financeProvider.isLoading) {
            return Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          final summary = financeProvider.summary;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estado Financiero',
                  style: AppTypography.h2,
                ),
                SizedBox(height: 20),
                // Ingresos
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.trending_up, color: AppColors.success, size: 24),
                            SizedBox(width: 8),
                            Text('Ingresos Totales', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'COP \$${summary?.totalSalesRevenue.toStringAsFixed(2) ?? '0.00'}',
                          style: AppTypography.h2.copyWith(color: AppColors.success),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'De ${(summary?.totalSalesRevenue ?? 0) > 0 ? 'ventas realizadas' : 'sin ventas aún'}',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.grey700),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                // Gastos
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.trending_down, color: AppColors.error, size: 24),
                            SizedBox(width: 8),
                            Text('Gastos Totales', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'COP \$${summary?.totalExpenses.toStringAsFixed(2) ?? '0.00'}',
                          style: AppTypography.h2.copyWith(color: AppColors.error),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Inversión en el negocio',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.grey700),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                // Ganancias
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.attach_money, color: AppColors.primary, size: 24),
                            SizedBox(width: 8),
                            Text('Ganancia Neta', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'COP \$${((summary?.totalSalesRevenue ?? 0) - (summary?.totalExpenses ?? 0)).toStringAsFixed(2)}',
                          style: AppTypography.h2.copyWith(
                            color: ((summary?.totalSalesRevenue ?? 0) - (summary?.totalExpenses ?? 0)) >= 0
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          (summary?.totalPendingSales ?? 0) > 0
                              ? '+COP \$${summary?.totalPendingSales.toStringAsFixed(2)} pendiente de cobrar'
                              : 'Tus cuentas están al día',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.grey700),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // Inventario
                Text('Inventario', style: AppTypography.h4),
                SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Valor Total en Stock', style: AppTypography.bodyMedium),
                            Text(
                              'COP \$${summary?.totalInventoryCost.toStringAsFixed(2) ?? '0.00'}',
                              style: AppTypography.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                // Órdenes Pendientes
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Órdenes Pendientes', style: AppTypography.bodyMedium),
                            Text(
                              'COP \$${summary?.totalPendingOrders.toStringAsFixed(2) ?? '0.00'}',
                              style: AppTypography.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // Desglose de Gastos
                if ((summary?.expensesByType.isNotEmpty) ?? false) ...[
                  Text('Desglose de Gastos', style: AppTypography.h4),
                  SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: (summary?.expensesByType.entries.toList() ?? [])
                            .map((entry) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: AppTypography.bodyMedium,
                                    ),
                                    Text(
                                      'COP \$${entry.value.toStringAsFixed(2)}',
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            })
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}