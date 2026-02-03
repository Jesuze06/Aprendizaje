import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/data/models/inventory_item.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';
import 'package:maison_des_parfaum/features/inventory/screens/inventory_form_screen.dart';
import 'package:maison_des_parfaum/features/inventory/screens/essence_form_screen.dart';
import 'package:maison_des_parfaum/features/inventory/screens/bottle_form_screen.dart';
import 'package:maison_des_parfaum/features/inventory/screens/inventory_history_screen.dart';

/// Pantalla de lista de inventario
class InventoryListScreen extends StatelessWidget {
  const InventoryListScreen({Key? key}) : super(key: key);

  void _showAddMaterialDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Qué tipo de material deseas agregar?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOptionButton(
              context,
              icon: Icons.water_drop,
              title: 'Esencia',
              subtitle: 'Rosa, Lavanda, Jazmín, etc.',
              color: AppColors.accent,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EssenceFormScreen()),
                );
              },
            ),
            SizedBox(height: 12),
            _buildOptionButton(
              context,
              icon: Icons.local_drink,
              title: 'Pote/Envase',
              subtitle: '30ml, 50ml, 100ml, etc.',
              color: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BottleFormScreen()),
                );
              },
            ),
            SizedBox(height: 12),
            _buildOptionButton(
              context,
              icon: Icons.extension,
              title: 'Componente',
              subtitle: 'Tapas, etiquetas, cajas, potes, etc.',
              color: AppColors.success,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InventoryFormScreen()),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  static Widget _buildOptionButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.05),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(color: color),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward, color: color),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventario de Materiales'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => InventoryHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              // TODO: Implementar búsqueda
            },
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, _) {
          if (inventoryProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          // Filtrar items activos (cantidad > 0) y agotados
          final activeItems = inventoryProvider.items
              .where((item) => item.quantity > 0)
              .toList();
          final emptyItems = inventoryProvider.items
              .where((item) => item.quantity == 0)
              .toList();

          if (inventoryProvider.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2, size: 80, color: AppColors.grey300),
                  SizedBox(height: 16),
                  Text(
                    'Sin materiales',
                    style: AppTypography.h3,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Agrega tu primer material para comenzar',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.grey700,
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      _showAddMaterialDialog(context);
                    },
                    icon: Icon(Icons.add),
                    label: Text('Agregar Material'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: activeItems.length + (emptyItems.isNotEmpty ? 1 + emptyItems.length : 0),
            itemBuilder: (context, index) {
              // Mostrar items activos primero
              if (index < activeItems.length) {
                final item = activeItems[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: item.isLowStock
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
                            child: Text(
                              item.name,
                              style: AppTypography.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.isLowStock)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warningLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '⚠ Bajo',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Proveedor: ${item.provider}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.grey700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Comprado: ${DateFormat('dd/MM/yyyy').format(item.purchaseDate)}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.grey700,
                        ),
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
                                '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                                style: AppTypography.h4,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Costo Total',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.grey700,
                                ),
                              ),
                              Text(
                                'COP \$${formatNumberWithThousandsSeparator(item.totalCost)}',
                                style: AppTypography.h4.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.edit, size: 18),
                          label: Text('Editar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () {
                            _navigateToEditForm(context, item);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
              }
              
              // Mostrar separador de agotados si existen
              if (index == activeItems.length && emptyItems.isNotEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(thickness: 2),
                      SizedBox(height: 8),
                      Text(
                        '🔴 INVENTARIO AGOTADO',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                      SizedBox(height: 12),
                    ],
                  ),
                );
              }
              
              // Mostrar items agotados
              if (index > activeItems.length) {
                final emptyIndex = index - activeItems.length - 1;
                final item = emptyItems[emptyIndex];
                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  color: AppColors.grey100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: AppColors.error.withOpacity(0.3),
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
                              child: Text(
                                item.name,
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                  decoration: TextDecoration.lineThrough,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.errorLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'AGOTADO',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Comprado: ${DateFormat('dd/MM/yyyy').format(item.purchaseDate)}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.grey700,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Utilizado completamente',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: Icon(Icons.delete_forever, size: 18),
                            label: Text('Eliminar'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            onPressed: () {
                              _showDeleteConfirmation(context, item, inventoryProvider);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              return SizedBox.shrink();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddMaterialDialog(context);
        },
        child: Icon(Icons.add),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, InventoryItem item, InventoryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar item agotado'),
        content: Text('¿Deseas eliminar "${item.name}" del inventario?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteItem(item.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.name} eliminado del inventario')),
              );
            },
            child: Text('Eliminar', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _navigateToEditForm(BuildContext context, InventoryItem item) {
    // Prevenir edición de registros de auditoría
    if (item.category == 'compra_envases') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ No se pueden editar registros de auditoría. Edita los potes individuales.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    if (item.category == 'material') {
      // Si es esencia
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EssenceFormScreen(essence: item),
        ),
      );
    } else if (item.category == 'envase') {
      // Si es pote/envase, editar como componente
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InventoryFormScreen(item: item),
        ),
      );
    } else {
      // Si es componente
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InventoryFormScreen(item: item),
        ),
      );
    }
  }
}
