import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/constants/app_constants.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/sale.dart';
import 'package:maison_des_parfaum/features/sales/providers/sales_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_movement_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_usage_provider.dart';

/// Pantalla para agregar/editar ventas
class SalesFormScreen extends StatefulWidget {
  final Sale? sale;

  const SalesFormScreen({Key? key, this.sale}) : super(key: key);

  @override
  State<SalesFormScreen> createState() => _SalesFormScreenState();
}

class _SalesFormScreenState extends State<SalesFormScreen> {
  late TextEditingController _perfumeNameController;
  late TextEditingController _quantityController;
  late TextEditingController _salePriceController;
  late TextEditingController _clientNameController;
  late TextEditingController _notesController;

  String _selectedPaymentMethod = AppConstants.paymentMethods.first;
  bool _isPaid = false;
  bool _isLoading = false;
  double _totalPrice = 0.0;
  late DateTime _saleDate;
  String? _selectedInventoryItemId;
  double? _selectedInventoryQuantity;

  @override
  void initState() {
    super.initState();
    _saleDate = widget.sale?.saleDate ?? DateTime.now();
    _selectedInventoryItemId = widget.sale?.inventoryItemId;
    _selectedInventoryQuantity = widget.sale?.inventoryQuantityUsed;
    
    _perfumeNameController = TextEditingController(text: widget.sale?.perfumeName ?? '');
    _quantityController = TextEditingController(
        text: widget.sale?.quantity.toString() ?? '');
    _salePriceController = TextEditingController(
        text: widget.sale?.salePrice.toString() ?? '');
    _clientNameController = TextEditingController(
        text: widget.sale?.clientName ?? '');
    _notesController = TextEditingController(text: widget.sale?.notes ?? '');
    
    _selectedPaymentMethod = widget.sale?.paymentMethod ?? AppConstants.paymentMethods.first;
    _isPaid = widget.sale?.isPaid ?? false;

    // Agregar listeners para calcular total
    _quantityController.addListener(_updateTotal);
    _salePriceController.addListener(_updateTotal);
    
    _updateTotal();
  }

  void _updateTotal() {
    double quantity = double.tryParse(_quantityController.text) ?? 0;
    double price = parseColombianCurrency(_salePriceController.text);
    setState(() {
      _totalPrice = quantity * price;
    });
  }

  Future<void> _selectSaleDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _saleDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _saleDate) {
      setState(() {
        _saleDate = picked;
      });
    }
  }

  @override
  void dispose() {
    _perfumeNameController.dispose();
    _quantityController.dispose();
    _salePriceController.dispose();
    _clientNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveSale() async {
    if (_perfumeNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el nombre del perfume')),
      );
      return;
    }

    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa la cantidad')),
      );
      return;
    }

    if (_salePriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el precio de venta')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final salesProvider = context.read<SalesProvider>();
      final inventoryProvider = context.read<InventoryProvider>();
      final quantity = double.parse(_quantityController.text);
      final salePrice = parseColombianCurrency(_salePriceController.text);
      final totalPrice = quantity * salePrice;

      if (widget.sale == null) {
        // Crear nueva venta
        final newSale = Sale(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          perfumeName: _perfumeNameController.text,
          quantity: quantity,
          salePrice: salePrice,
          totalPrice: totalPrice,
          clientName: _clientNameController.text.isEmpty ? null : _clientNameController.text,
          saleDate: _saleDate,
          isPaid: _isPaid,
          paymentMethod: _selectedPaymentMethod,
          inventoryItemId: _selectedInventoryItemId,
          inventoryQuantityUsed: _selectedInventoryQuantity,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await salesProvider.addSale(newSale);
        
        // Descontar del inventario si está asignado
        if (_selectedInventoryItemId != null && _selectedInventoryQuantity != null) {
          final inventoryItem = inventoryProvider.items.firstWhere(
            (item) => item.id == _selectedInventoryItemId,
            orElse: () => throw Exception('Item de inventario no encontrado'),
          );
          
          final updatedItem = inventoryItem.copyWith(
            quantity: inventoryItem.quantity - _selectedInventoryQuantity!,
            updatedAt: DateTime.now(),
          );
          await inventoryProvider.updateItem(updatedItem);
          
          // Registrar movimiento de venta
          final movementProvider = context.read<InventoryMovementProvider>();
          movementProvider.recordSale(
            inventoryItemId: inventoryItem.id,
            inventoryItemName: inventoryItem.name,
            quantity: _selectedInventoryQuantity!,
            unit: inventoryItem.unit,
            unitCost: inventoryItem.costPerUnit,
            saleId: newSale.id,
          );
          
          // Registrar uso del inventario
          final usageProvider = context.read<InventoryUsageProvider>();
          usageProvider.recordUsage(
            saleId: newSale.id,
            inventoryItemId: inventoryItem.id,
            inventoryItemName: inventoryItem.name,
            quantityUsed: _selectedInventoryQuantity!,
            unit: inventoryItem.unit,
            costPerUnit: inventoryItem.costPerUnit,
          );
        }
      } else {
        // Editar venta existente
        final updatedSale = widget.sale!.copyWith(
          perfumeName: _perfumeNameController.text,
          quantity: quantity,
          salePrice: salePrice,
          totalPrice: totalPrice,
          clientName: _clientNameController.text.isEmpty ? null : _clientNameController.text,
          saleDate: _saleDate,
          isPaid: _isPaid,
          paymentMethod: _selectedPaymentMethod,
          inventoryItemId: _selectedInventoryItemId,
          inventoryQuantityUsed: _selectedInventoryQuantity,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          updatedAt: DateTime.now(),
        );
        await salesProvider.updateSale(updatedSale);
        
        // Actualizar inventario si cambió la asignación
        final movementProvider = context.read<InventoryMovementProvider>();
        final usageProvider = context.read<InventoryUsageProvider>();
        
        if (_selectedInventoryItemId != widget.sale!.inventoryItemId) {
          // Restaurar la cantidad anterior si existía
          if (widget.sale!.inventoryItemId != null && widget.sale!.inventoryQuantityUsed != null) {
            final oldItem = inventoryProvider.items.firstWhere(
              (item) => item.id == widget.sale!.inventoryItemId,
              orElse: () => throw Exception('Item de inventario anterior no encontrado'),
            );
            final restoredItem = oldItem.copyWith(
              quantity: oldItem.quantity + widget.sale!.inventoryQuantityUsed!,
              updatedAt: DateTime.now(),
            );
            await inventoryProvider.updateItem(restoredItem);
            
            // Remover uso anterior
            usageProvider.removeUsageForSale(widget.sale!.id);
          }
          
          // Descontar del nuevo inventario si está asignado
          if (_selectedInventoryItemId != null && _selectedInventoryQuantity != null) {
            final newItem = inventoryProvider.items.firstWhere(
              (item) => item.id == _selectedInventoryItemId,
              orElse: () => throw Exception('Item de inventario no encontrado'),
            );
            final updatedItem = newItem.copyWith(
              quantity: newItem.quantity - _selectedInventoryQuantity!,
              updatedAt: DateTime.now(),
            );
            await inventoryProvider.updateItem(updatedItem);
            
            // Registrar nuevo movimiento
            movementProvider.recordSale(
              inventoryItemId: newItem.id,
              inventoryItemName: newItem.name,
              quantity: _selectedInventoryQuantity!,
              unit: newItem.unit,
              unitCost: newItem.costPerUnit,
              saleId: updatedSale.id,
            );
            
            // Registrar nuevo uso
            usageProvider.recordUsage(
              saleId: updatedSale.id,
              inventoryItemId: newItem.id,
              inventoryItemName: newItem.name,
              quantityUsed: _selectedInventoryQuantity!,
              unit: newItem.unit,
              costPerUnit: newItem.costPerUnit,
            );
          }
        }
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Venta guardada correctamente')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sale == null ? 'Nueva Venta' : 'Editar Venta'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre del perfume
            TextField(
              controller: _perfumeNameController,
              inputFormatters: [AlphanumericInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Nombre del perfume',
                hintText: 'Ej: Perfume de Rosa',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.local_florist, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Cliente
            TextField(
              inputFormatters: [LettersOnlyFormatter()],
              controller: _clientNameController,
              decoration: InputDecoration(
                labelText: 'Cliente (opcional)',
                hintText: 'Nombre del cliente',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.person, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Fecha de venta
            InkWell(
              onTap: _isLoading ? null : _selectSaleDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Fecha de venta',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                ),
                child: Text(
                  '${_saleDate.day}/${_saleDate.month}/${_saleDate.year}',
                  style: AppTypography.bodyMedium,
                ),
              ),
            ),
            SizedBox(height: 16),

            // Selector de inventario (Potes, envases, etc.)
            Consumer<InventoryProvider>(
              builder: (context, inventoryProvider, _) {
                final bottleItems = inventoryProvider.items
                    .where((item) => item.category == 'envase' && item.quantity > 0)
                    .toList();
                
                if (bottleItems.isEmpty) {
                  return Card(
                    color: AppColors.warningLight,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚠ Sin envases disponibles',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Necesitas agregar potes/envases al inventario',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Envase/Pote utilizado (opcional)',
                      style: AppTypography.labelLarge,
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedInventoryItemId,
                      decoration: InputDecoration(
                        labelText: 'Selecciona envase/pote',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.local_drink, color: AppColors.primary),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text('Sin asignar'),
                        ),
                        ...bottleItems.asMap().entries.map((entry) {
                          int idx = entry.key;
                          final item = entry.value;
                          // Crear un value único basado en ID (ya es único, pero aseguramos)
                          final uniqueValue = item.id;
                          return DropdownMenuItem(
                            value: uniqueValue,
                            child: Text(
                              '${item.name} - ${item.quantity.toStringAsFixed(1)} ${item.unit} disponibles',
                            ),
                          );
                        }).toList(),
                      ],
                      onChanged: _isLoading ? null : (value) {
                        setState(() {
                          _selectedInventoryItemId = value;
                          _selectedInventoryQuantity = null;
                        });
                      },
                    ),
                    if (_selectedInventoryItemId != null) ...[
                      SizedBox(height: 12),
                      Text(
                        'Cantidad a usar del envase',
                        style: AppTypography.labelLarge,
                      ),
                      SizedBox(height: 8),
                      TextField(
                        inputFormatters: [NumericInputFormatter()],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Cantidad',
                          hintText: 'Ej: 5 potes',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.shopping_cart, color: AppColors.primary),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedInventoryQuantity = double.tryParse(value);
                          });
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
            SizedBox(height: 16),

            // Cantidad y Precio
            Row(
              children: [
                Expanded(
                  child: TextField(
                    inputFormatters: [NumericInputFormatter()],
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cantidad',
                      hintText: '0',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.shopping_cart, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    inputFormatters: [NumericInputFormatter()],
                    controller: _salePriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Precio (COP)',
                      hintText: 'Ej: 35000',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.attach_money, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Método de pago
            DropdownButtonFormField<String>(
              value: _selectedPaymentMethod,
              decoration: InputDecoration(
                labelText: 'Método de pago',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.payment, color: AppColors.primary),
              ),
              items: AppConstants.paymentMethods.map((method) {
                return DropdownMenuItem(value: method, child: Text(method));
              }).toList(),
              onChanged: _isLoading ? null : (value) {
                setState(() => _selectedPaymentMethod = value!);
              },
            ),
            SizedBox(height: 16),

            // Estado de pago
            Card(
              child: CheckboxListTile(
                title: Text('Venta pagada'),
                value: _isPaid,
                onChanged: _isLoading ? null : (value) {
                  setState(() => _isPaid = value ?? false);
                },
                activeColor: AppColors.primary,
              ),
            ),
            SizedBox(height: 16),

            // Resumen visual del total
            Card(
              color: AppColors.grey100,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumen de Venta',
                      style: AppTypography.labelLarge,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cantidad: ${_quantityController.text.isEmpty ? "0" : _quantityController.text}',
                          style: AppTypography.bodySmall,
                        ),
                        Text(
                          'Precio/unidad: COP \$${_salePriceController.text.isEmpty ? "0" : _salePriceController.text}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total a cobrar:',
                          style: AppTypography.labelLarge,
                        ),
                        Text(
                          'COP \$${formatNumberWithThousandsSeparator(_totalPrice)}',
                          style: AppTypography.h3.copyWith(
                            color: _isPaid ? AppColors.success : AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Notas
            TextField(
              inputFormatters: [AlphanumericInputFormatter()],
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas (opcional)',
                hintText: 'Agregar observaciones...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.notes, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 24),

            // Botones
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.grey300,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancelar',
                      style: AppTypography.labelLarge.copyWith(color: AppColors.black),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveSale,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            'Guardar',
                            style: AppTypography.labelLarge
                                .copyWith(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
