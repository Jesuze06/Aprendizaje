import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/inventory_movement_provider.dart';
import '../providers/inventory_usage_provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';

class InventoryHistoryScreen extends StatefulWidget {
  const InventoryHistoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryHistoryScreen> createState() => _InventoryHistoryScreenState();
}

class _InventoryHistoryScreenState extends State<InventoryHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterType = 'todos'; // todos, compra, venta, ajuste

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
        title: const Text('Historial de Inventario'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Movimientos'),
            Tab(text: 'Uso Reciente'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMovementsTab(),
          _buildUsageTab(),
        ],
      ),
    );
  }

  Widget _buildMovementsTab() {
    return Consumer<InventoryMovementProvider>(
      builder: (context, provider, _) {
        final movements = _filterType == 'todos'
            ? provider.getRecentMovements(limit: 100)
            : provider.getMovementsByType(_filterType);

        if (movements.isEmpty) {
          return Center(
            child: Text(
              'No hay movimientos registrados',
              style: AppTypography.bodyMedium.copyWith(color: Colors.grey),
            ),
          );
        }

        return Column(
          children: [
            // Filtros
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    _buildFilterChip('Todos', 'todos'),
                    _buildFilterChip('Compras', 'compra'),
                    _buildFilterChip('Ventas', 'venta'),
                    _buildFilterChip('Ajustes', 'ajuste'),
                  ],
                ),
              ),
            ),
            // Lista de movimientos
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: movements.length,
                itemBuilder: (context, index) {
                  final movement = movements[index];
                  return _buildMovementCard(movement);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        label: Text(label),
        selected: _filterType == value,
        onSelected: (selected) {
          setState(() {
            _filterType = selected ? value : 'todos';
          });
        },
      ),
    );
  }

  Widget _buildMovementCard(dynamic movement) {
    final isPositive = movement.quantity >= 0;
    final color = movement.movementType == 'compra'
        ? Colors.green
        : movement.movementType == 'venta'
            ? Colors.red
            : Colors.orange;

    final icon = movement.movementType == 'compra'
        ? Icons.arrow_downward
        : movement.movementType == 'venta'
            ? Icons.arrow_upward
            : Icons.edit;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon + Tipo + Fecha
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getMovementTypeLabel(movement.movementType),
                        style: AppTypography.bodyLarge.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(movement.movementDate),
                        style: AppTypography.bodySmall.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isPositive ? '+' : ''}${movement.quantity.toStringAsFixed(2)} ${movement.unit}',
                  style: AppTypography.bodyLarge.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            // Item
            Text(
              movement.inventoryItemName,
              style: AppTypography.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8.0),
            // Costo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Valor unitario:',
                  style: AppTypography.bodySmall,
                ),
                Text(
                  '\$${movement.unitCost.toStringAsFixed(2)}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Valor total:',
                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${movement.totalAmount.toStringAsFixed(2)}',
                  style: AppTypography.bodyMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (movement.reference != null) ...[
              const SizedBox(height: 8.0),
              Text(
                'Ref: ${movement.reference}',
                style: AppTypography.bodySmall.copyWith(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUsageTab() {
    return Consumer<InventoryUsageProvider>(
      builder: (context, provider, _) {
        final usages = provider.getRecentUsage(limit: 100);

        if (usages.isEmpty) {
          return Center(
            child: Text(
              'No hay uso de inventario registrado',
              style: AppTypography.bodyMedium.copyWith(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: usages.length,
          itemBuilder: (context, index) {
            final usage = usages[index];
            return _buildUsageCard(usage);
          },
        );
      },
    );
  }

  Widget _buildUsageCard(dynamic usage) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Venta + Fecha
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Icon(Icons.shopping_cart, color: Colors.blue, size: 20),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Venta: ${usage.saleId.substring(0, 8)}...',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(usage.usageDate),
                        style: AppTypography.bodySmall.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            // Item usado
            Text(
              usage.inventoryItemName,
              style: AppTypography.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8.0),
            // Cantidad
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cantidad usada:',
                  style: AppTypography.bodySmall,
                ),
                Text(
                  '${usage.quantityUsed.toStringAsFixed(2)} ${usage.unit}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            // Costo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Costo total:',
                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${usage.totalCost.toStringAsFixed(2)}',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getMovementTypeLabel(String type) {
    switch (type) {
      case 'compra':
        return 'Entrada (Compra)';
      case 'venta':
        return 'Salida (Venta)';
      case 'ajuste':
        return 'Ajuste';
      default:
        return type;
    }
  }
}
