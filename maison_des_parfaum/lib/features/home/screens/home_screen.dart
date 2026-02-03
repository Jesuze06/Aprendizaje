import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/navigation/navigation_provider.dart';
import 'package:maison_des_parfaum/features/home/widgets/dashboard_widgets.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';
import 'package:maison_des_parfaum/features/sales/providers/sales_provider.dart';
import 'package:maison_des_parfaum/features/expenses/providers/expense_provider.dart';
import 'package:maison_des_parfaum/features/orders/providers/order_provider.dart';
import 'package:maison_des_parfaum/features/finance/providers/finance_provider.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Usar addPostFrameCallback para evitar setState() durante build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    context.read<InventoryProvider>().loadItems();
    context.read<SalesProvider>().loadAllSales();
    context.read<ExpenseProvider>().loadExpenses();
    context.read<OrderProvider>().loadAllOrders();
    context.read<FinanceProvider>().loadFinancialSummary();
  }

  Future<void> _onRefresh() async {
    await _loadAllData();
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'es_ES', symbol: '\$').format(value);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('MAISON DES PARFUMS'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1️⃣ Fecha actual
              Text(
                DateFormat('EEEE, d MMMM yyyy', 'es_ES')
                    .format(DateTime.now()),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.grey500,
                ),
              ),
              SizedBox(height: 24),

              // 2️⃣ KPIs Principales - Datos de Finance
              Text(
                'Resumen Financiero',
                style: AppTypography.h3,
              ),
              SizedBox(height: 12),
              Consumer<FinanceProvider>(
                builder: (context, financeProvider, _) {
                  if (financeProvider.isLoading) {
                    return ShimmerLoader();
                  }
                  final summary = financeProvider.summary;
                  if (summary == null) {
                    return Center(child: Text('Sin datos'));
                  }
                  return GridView.count(
                    crossAxisCount: isMobile ? 2 : 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      KPICard(
                        title: 'Invertido',
                        value: _formatCurrency(summary.totalInventoryCost),
                        icon: Icons.shopping_bag,
                        backgroundColor: AppColors.infoLight,
                        textColor: AppColors.info,
                      ),
                      KPICard(
                        title: 'Gastos',
                        value: _formatCurrency(summary.totalExpenses),
                        icon: Icons.trending_down,
                        backgroundColor: AppColors.errorLight,
                        textColor: AppColors.error,
                      ),
                      KPICard(
                        title: 'Ingresos',
                        value: _formatCurrency(summary.totalSalesRevenue),
                        icon: Icons.trending_up,
                        backgroundColor: AppColors.successLight,
                        textColor: AppColors.success,
                      ),
                      KPICard(
                        title: 'Ganancia',
                        value: _formatCurrency(summary.grossProfit),
                        subtitle: 'Bruta',
                        icon: Icons.attach_money,
                        backgroundColor:
                            AppColors.primaryLight.withOpacity(0.15),
                        textColor: AppColors.primary,
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 24),

              // 3️⃣ Estado de Pagos
              Text(
                'Estado de Pagos',
                style: AppTypography.h3,
              ),
              SizedBox(height: 12),
              Consumer<FinanceProvider>(
                builder: (context, financeProvider, _) {
                  final summary = financeProvider.summary;
                  if (summary == null) {
                    return Center(child: Text('Sin datos'));
                  }
                  return GridView.count(
                    crossAxisCount: isMobile ? 2 : 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      KPICard(
                        title: 'Pagado',
                        value: _formatCurrency(summary.totalPaidSales),
                        subtitle: 'Efectivo en caja',
                        icon: Icons.verified,
                        backgroundColor: AppColors.successLight,
                        textColor: AppColors.success,
                      ),
                      KPICard(
                        title: 'Pendiente',
                        value: _formatCurrency(summary.totalPendingSales),
                        subtitle: 'Por cobrar',
                        icon: Icons.schedule,
                        backgroundColor: AppColors.warningLight,
                        textColor: AppColors.warning,
                      ),
                      KPICard(
                        title: 'Deudas',
                        value: _formatCurrency(summary.totalClientDebts),
                        subtitle: 'Clientes',
                        icon: Icons.person_outline,
                        backgroundColor: AppColors.warningLight,
                        textColor: AppColors.warning,
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 24),

              // 4️⃣ Acciones Rápidas
              Text(
                'Acciones Rápidas',
                style: AppTypography.h3,
              ),
              SizedBox(height: 12),
              GridView.count(
                crossAxisCount: isMobile ? 3 : 6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                childAspectRatio: 0.9,
                children: [
                  QuickActionCard(
                    label: 'Nueva\nVenta',
                    icon: Icons.add_shopping_cart,
                    color: AppColors.success,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.sales);
                    },
                  ),
                  QuickActionCard(
                    label: 'Gasto',
                    icon: Icons.money_off,
                    color: AppColors.error,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.expenses);
                    },
                  ),
                  QuickActionCard(
                    label: 'Inventario',
                    icon: Icons.inventory_2,
                    color: AppColors.info,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.inventory);
                    },
                  ),
                  QuickActionCard(
                    label: 'Encargo',
                    icon: Icons.assignment,
                    color: AppColors.accent,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.orders);
                    },
                  ),
                  QuickActionCard(
                    label: 'Reportes',
                    icon: Icons.bar_chart,
                    color: AppColors.primary,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.reports);
                    },
                  ),
                  QuickActionCard(
                    label: 'Finanzas',
                    icon: Icons.pie_chart,
                    color: AppColors.primaryDark,
                    onPressed: () {
                      context.read<NavigationProvider>().setTab(NavigationTab.finance);
                    },
                  ),
                ],
              ),
              SizedBox(height: 24),

              // 5️⃣ Alertas de Stock Bajo
              Consumer<InventoryProvider>(
                builder: (context, inventoryProvider, _) {
                  final lowStock = inventoryProvider.lowStockItems;
                  if (lowStock.isEmpty) {
                    return SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alertas de Stock Bajo',
                        style: AppTypography.h3,
                      ),
                      SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: lowStock.length,
                        itemBuilder: (context, index) {
                          final item = lowStock[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: StockAlertCard(
                              itemName: item.name,
                              currentQuantity: item.quantity,
                              unit: item.unit,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Editar: ${item.name}')),
                                );
                              },
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 24),
                    ],
                  );
                },
              ),

              // 6️⃣ Órdenes Pendientes
              Consumer<OrderProvider>(
                builder: (context, orderProvider, _) {
                  final pending = orderProvider.pendingOrders;
                  if (pending.isEmpty) {
                    return SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Órdenes Pendientes',
                        style: AppTypography.h3,
                      ),
                      SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: pending.length,
                        itemBuilder: (context, index) {
                          final order = pending[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: PendingOrderCard(
                              perfumeName: order.perfumeName,
                              quantity: order.quantity.toInt(),
                              clientName: order.clientName ?? 'Sin cliente',
                              expectedDate: order.expectedDeliveryDate ?? DateTime.now(),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Encargo: ${order.perfumeName}'),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget de carga tipo skeleton
class ShimmerLoader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: List.generate(
        4,
        (index) => Container(
          decoration: BoxDecoration(
            color: AppColors.grey200,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
