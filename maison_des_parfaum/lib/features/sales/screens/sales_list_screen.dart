import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/features/sales/providers/sales_provider.dart';
import 'package:maison_des_parfaum/features/sales/screens/sales_form_screen.dart';

/// Pantalla de lista de ventas
class SalesListScreen extends StatefulWidget {
  const SalesListScreen({Key? key}) : super(key: key);

  @override
  State<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends State<SalesListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ventas'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Todas'),
            Tab(text: 'Pendientes'),
            Tab(text: 'Pagadas'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.grey500,
          indicator: BoxDecoration(
            color: AppColors.primary,
          ),
          indicatorPadding: EdgeInsets.zero,
          labelPadding: EdgeInsets.zero,
          labelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(fontSize: 14),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<SalesProvider>(
        builder: (context, salesProvider, _) {
          if (salesProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Todas las ventas
              _buildSalesList(
                salesProvider.allSales,
                salesProvider.isLoading,
                salesProvider,
              ),
              // Tab 2: Ventas pendientes
              _buildSalesList(
                salesProvider.pendingSales,
                salesProvider.isLoading,
                salesProvider,
              ),
              // Tab 3: Ventas pagadas
              _buildSalesList(
                salesProvider.allSales.where((sale) => sale.isPaid).toList(),
                salesProvider.isLoading,
                salesProvider,
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SalesFormScreen(),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildSalesList(List sales, bool isLoading, SalesProvider salesProvider) {
    if (sales.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, size: 80, color: AppColors.grey300),
            SizedBox(height: 16),
            Text('Sin ventas', style: AppTypography.h3),
            SizedBox(height: 8),
            Text(
              'Aquí aparecerán tus ventas',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.grey700,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: sales.length,
      itemBuilder: (context, index) {
        final sale = sales[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: sale.isPaid
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.warning.withOpacity(0.2),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sale.perfumeName,
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Cliente: ${sale.clientName}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.grey700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: sale.isPaid
                            ? AppColors.successLight
                            : AppColors.warningLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        sale.isPaid ? '✓ Pagado' : '⏳ Pendiente',
                        style: AppTypography.labelSmall.copyWith(
                          color: sale.isPaid
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cantidad',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.grey700,
                          ),
                        ),
                        Text(
                          '${sale.quantity} unidades',
                          style: AppTypography.labelLarge,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.grey700,
                          ),
                        ),
                        Text(
                          'COP \$${formatNumberWithThousandsSeparator(sale.totalPrice)}',
                          style: AppTypography.h4.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(sale.saleDate),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.grey700,
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SalesFormScreen(
                                sale: sale,
                              ),
                            ),
                          );
                        },
                        icon: Icon(Icons.edit, size: 16),
                        label: Text('Editar'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          side: BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final updatedSale = sale.copyWith(
                            isPaid: !sale.isPaid,
                          );
                          await salesProvider.updateSale(updatedSale);
                        },
                        icon: Icon(
                          sale.isPaid ? Icons.check_circle : Icons.pending,
                          size: 16,
                        ),
                        label: Text(
                          sale.isPaid ? 'Marcar no pagado' : 'Marcar pagado',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          backgroundColor: sale.isPaid
                              ? AppColors.success
                              : AppColors.warning,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
