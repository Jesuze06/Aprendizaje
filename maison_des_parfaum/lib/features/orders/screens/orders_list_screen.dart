import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/features/orders/providers/order_provider.dart';
import 'package:maison_des_parfaum/features/orders/screens/order_form_screen.dart';

/// Pantalla de lista de órdenes
class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({Key? key}) : super(key: key);

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        title: Text('Encargos'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Pendientes'),
            Tab(text: 'En Proceso'),
            Tab(text: 'Entregados'),
            Tab(text: 'Cancelados'),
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
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersList(orderProvider.pendingOrders),
              _buildOrdersList(orderProvider.processOrders),
              _buildOrdersList(orderProvider.deliveredOrders),
              _buildOrdersList(orderProvider.cancelledOrders),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderFormScreen(),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildOrdersList(List orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 80, color: AppColors.grey300),
            SizedBox(height: 16),
            Text('Sin encargos', style: AppTypography.h3),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final isUrgent = order.expectedDeliveryDate
                .difference(DateTime.now())
                .inDays <=
            1;

        return Card(
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isUrgent
                  ? AppColors.warning.withOpacity(0.3)
                  : AppColors.grey300,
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
                            order.perfumeName,
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Cliente: ${order.clientName}',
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
                        color: isUrgent
                            ? AppColors.warningLight
                            : AppColors.infoLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isUrgent ? '⚠ URGENTE' : '✓ En tiempo',
                        style: AppTypography.labelSmall.copyWith(
                          color: isUrgent
                              ? AppColors.warning
                              : AppColors.info,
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
                          '${order.quantity} unidades',
                          style: AppTypography.labelLarge,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Precio Acordado',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.grey700,
                          ),
                        ),
                        Text(
                          'COP \$${formatNumberWithThousandsSeparator(order.agreedPrice * order.quantity)}',
                          style: AppTypography.h4.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Entrega: ${DateFormat('dd/MM/yyyy').format(order.expectedDeliveryDate)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.grey700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
