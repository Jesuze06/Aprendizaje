import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/inventory_item.dart';
import 'package:maison_des_parfaum/data/models/bottle_purchase.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_movement_provider.dart';

class _BottleItemData {
  String size;
  double quantity;
  double costPerUnit;
  double? minimumThreshold;
  String? provider;
  String? notes;
  DateTime purchaseDate;

  _BottleItemData({
    required this.size,
    required this.quantity,
    required this.costPerUnit,
    this.minimumThreshold,
    this.provider,
    this.notes,
    required this.purchaseDate,
  });

  double get totalCost => quantity * costPerUnit;
}

class BottleFormScreen extends StatefulWidget {
  final InventoryItem? bottle;

  const BottleFormScreen({Key? key, this.bottle}) : super(key: key);

  @override
  State<BottleFormScreen> createState() => _BottleFormScreenState();
}

class _BottleFormScreenState extends State<BottleFormScreen> {
  late TextEditingController _quantityController;
  late TextEditingController _costPerUnitController;
  late TextEditingController _minimumThresholdController;
  late TextEditingController _providerController;
  late TextEditingController _notesController;
  late ScrollController _scrollController;

  String _selectedSize = '50ml';
  final List<String> bottleSizes = ['30ml', '50ml', '100ml', '250ml', '500ml', '1L', 'Otro'];
  late DateTime _purchaseDate;
  List<_BottleItemData> _bottlesList = [];

  bool _isLoading = false;
  double _totalCost = 0.0;
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _quantityController = TextEditingController();
    _costPerUnitController = TextEditingController();
    _minimumThresholdController = TextEditingController();
    _providerController = TextEditingController();
    _notesController = TextEditingController();
    _purchaseDate = DateTime.now();
  }

  void _updateTotal() {
    double quantity = double.tryParse(_quantityController.text) ?? 0;
    double cost = parseColombianCurrency(_costPerUnitController.text);
    setState(() {
      _totalCost = quantity * cost;
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _costPerUnitController.dispose();
    _minimumThresholdController.dispose();
    _providerController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String? _extractSize(String text) {
    for (var size in bottleSizes) {
      if (text.contains(size)) return size;
    }
    return null;
  }

  Future<void> _selectPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  void _addBottle() {
    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa la cantidad de potes')));
      return;
    }

    if (_costPerUnitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor ingresa el costo por pote')));
      return;
    }

    final newBottle = _BottleItemData(
      size: _selectedSize,
      quantity: double.parse(_quantityController.text),
      costPerUnit: parseColombianCurrency(_costPerUnitController.text),
      minimumThreshold: _minimumThresholdController.text.isEmpty ? null : double.parse(_minimumThresholdController.text),
      provider: _providerController.text.isEmpty ? null : _providerController.text,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      purchaseDate: _purchaseDate,
    );

    setState(() {
      if (_editingIndex != null) {
        _bottlesList[_editingIndex!] = newBottle;
        _editingIndex = null;
      } else {
        _bottlesList.add(newBottle);
      }
      _clearForm();
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_editingIndex != null ? 'Pote actualizado' : 'Pote agregado'),
      duration: const Duration(seconds: 1),
    ));
  }

  void _clearForm() {
    _quantityController.clear();
    _costPerUnitController.clear();
    _minimumThresholdController.clear();
    _providerController.clear();
    _notesController.clear();
    _selectedSize = '50ml';
    _purchaseDate = DateTime.now();
    _editingIndex = null;
  }

  void _editBottle(int index) {
    final bottle = _bottlesList[index];
    _quantityController.text = bottle.quantity.toString();
    _costPerUnitController.text = bottle.costPerUnit.toString();
    _minimumThresholdController.text = bottle.minimumThreshold?.toString() ?? '';
    _providerController.text = bottle.provider ?? '';
    _notesController.text = bottle.notes ?? '';
    _selectedSize = bottle.size;
    _purchaseDate = bottle.purchaseDate;
    setState(() => _editingIndex = index);
    
    // Scroll al formulario
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _deleteBottle(int index) {
    setState(() => _bottlesList.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pote eliminado')));
  }

  Map<String, Map<String, dynamic>> _groupBySize() {
    final grouped = <String, Map<String, dynamic>>{};
    for (final bottle in _bottlesList) {
      if (!grouped.containsKey(bottle.size)) {
        grouped[bottle.size] = {'quantity': 0.0, 'totalCost': 0.0};
      }
      grouped[bottle.size]!['quantity'] = (grouped[bottle.size]!['quantity'] as double) + bottle.quantity;
      grouped[bottle.size]!['totalCost'] = (grouped[bottle.size]!['totalCost'] as double) + bottle.totalCost;
    }
    return grouped;
  }

  Future<void> _saveAllBottles() async {
    if (_bottlesList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agrega al menos un pote')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<InventoryProvider>();
      final now = DateTime.now();
      
      // Calcular total
      final totalQty = _bottlesList.fold<int>(0, (sum, b) => sum + b.quantity.toInt());
      final totalCost = _bottlesList.fold<double>(0, (sum, b) => sum + b.totalCost);
      
      // Crear detalles
      final details = _bottlesList.map((bottle) {
        return BottleDetail(
          size: bottle.size,
          quantity: bottle.quantity.toInt(),
          costPerUnit: bottle.costPerUnit,
          minimumThreshold: bottle.minimumThreshold,
          notes: bottle.notes,
        );
      }).toList();
      
      // Generar desglose para notas
      final desglose = details.map((d) => '${d.quantity}x${d.size}').join(' + ');
      
      // Crear la compra como UN SOLO registro
      final purchaseName = 'Compra Potes - ${now.day}/${now.month}/${now.year}';
      final purchase = BottlePurchase(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: purchaseName,
        totalQuantity: totalQty,
        totalCost: totalCost,
        purchaseDate: _bottlesList.first.purchaseDate,
        provider: _bottlesList.first.provider,
        details: details,
        notes: 'Desglose: $desglose',
        createdAt: now,
        updatedAt: now,
      );
      
      // Guardar como InventoryItem (para mantener compatibilidad)
      final inventoryItem = InventoryItem(
        id: purchase.id,
        name: purchase.name,
        quantity: totalQty.toDouble(),
        unit: 'potes',
        costPerUnit: totalCost / totalQty,
        purchaseDate: purchase.purchaseDate,
        provider: purchase.provider,
        category: 'compra_envases',
        notes: 'REGISTRO DE COMPRA (no usar para ventas)\n' + (purchase.notes ?? '') + '\n' + details.map((d) => '${d.quantity}x${d.size} @ COP \$${formatNumberWithThousandsSeparator(d.costPerUnit)}').join('\n'),
        createdAt: purchase.createdAt,
        updatedAt: purchase.updatedAt,
      );
      
      await provider.addItem(inventoryItem);
      
      // 2. Crear items individuales por tamaño para las ventas y registrar movimientos
      final movementProvider = context.read<InventoryMovementProvider>();
      
      for (final detail in details) {
        final itemName = 'Pote ${detail.size}';
        // Guardar tamaño en formato esperado para edición: "30ml - notas adicionales"
        final notesWithSpec = '${detail.size} - ${detail.notes ?? 'De compra ${now.day}/${now.month}/${now.year}'}';
        // Usar ID único basado en purchase ID y tamaño para evitar duplicados
        final uniqueId = '${purchase.id}_${detail.size}';
        final newItem = InventoryItem(
          id: uniqueId,
          name: itemName,
          quantity: detail.quantity.toDouble(),
          unit: 'unidad',
          costPerUnit: detail.costPerUnit,
          purchaseDate: purchase.purchaseDate,
          provider: purchase.provider,
          minimumThreshold: detail.minimumThreshold,
          category: 'envase',
          notes: notesWithSpec,
          createdAt: purchase.createdAt,
          updatedAt: purchase.updatedAt,
        );
        print('🔵 Guardando pote: $itemName (ID: $uniqueId, Cantidad: ${detail.quantity})');
        await provider.addItem(newItem);
        
        // Registrar movimiento de compra
        movementProvider.recordPurchase(
          inventoryItemId: newItem.id,
          inventoryItemName: itemName,
          quantity: detail.quantity.toDouble(),
          unit: 'unidad',
          unitCost: detail.costPerUnit,
          purchaseId: purchase.id,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Compra de $totalQty potes guardada\n1 registro de auditoría + ${details.length} items de venta'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCompra = _bottlesList.fold<double>(0, (sum, bottle) => sum + bottle.totalCost);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Potes'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Formulario para agregar potes
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 2),
                borderRadius: BorderRadius.circular(12),
                color: AppColors.grey100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _editingIndex != null ? 'Editar Pote' : 'Agregar Pote',
                    style: AppTypography.labelLarge,
                  ),
                  const SizedBox(height: 12),

                  // Tamaño del pote
                  DropdownButtonFormField<String>(
                    value: _selectedSize,
                    decoration: InputDecoration(
                      labelText: 'Tamaño del Pote',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.local_drink, color: AppColors.primary),
                    ),
                    items: bottleSizes.map((size) => DropdownMenuItem(value: size, child: Text(size))).toList(),
                    onChanged: _isLoading ? null : (value) => setState(() => _selectedSize = value!),
                  ),
                  const SizedBox(height: 12),

                  // Fecha de compra
                  GestureDetector(
                    onTap: _isLoading ? null : _selectPurchaseDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Fecha de compra',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                      ),
                      child: Text(
                        '${_purchaseDate.day}/${_purchaseDate.month}/${_purchaseDate.year}',
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Cantidad de potes
                  TextField(
                    controller: _quantityController,
                    inputFormatters: [NumericInputFormatter()],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cantidad de potes',
                      hintText: '0',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.inventory_2, color: AppColors.primary),
                      suffixText: 'unidades',
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 12),

                  // Costo por pote
                  TextField(
                    controller: _costPerUnitController,
                    inputFormatters: [NumericInputFormatter()],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Costo por pote (COP)',
                      hintText: 'Ej: 5000 o 5000,50',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.attach_money, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 12),

                  // Umbral mínimo
                  TextField(
                    inputFormatters: [NumericInputFormatter()],
                    controller: _minimumThresholdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Umbral mínimo (opcional)',
                      hintText: 'Cantidad mínima de potes',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.warning_amber, color: AppColors.warning),
                      suffixText: 'unidades',
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 12),

                  // Proveedor
                  TextField(
                    inputFormatters: [AlphanumericInputFormatter()],
                    controller: _providerController,
                    decoration: InputDecoration(
                      labelText: 'Proveedor (opcional)',
                      hintText: 'Nombre del proveedor',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.business, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 12),

                  // Notas adicionales
                  TextField(
                    inputFormatters: [AlphanumericInputFormatter()],
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notas adicionales (opcional)',
                      hintText: 'Características especiales...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.notes, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Botones del formulario
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _addBottle,
                          icon: Icon(_editingIndex != null ? Icons.edit : Icons.add),
                          label: Text(_editingIndex != null ? 'Actualizar' : 'Agregar Pote'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      if (_editingIndex != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _clearForm,
                            icon: const Icon(Icons.clear),
                            label: const Text('Cancelar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.grey300,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Lista de potes agregados
            if (_bottlesList.isNotEmpty) ...[
              Text('Potes Agregados (${_bottlesList.length})', style: AppTypography.labelLarge),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _bottlesList.length,
                itemBuilder: (context, index) {
                  final bottle = _bottlesList[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pote ${bottle.size} × ${bottle.quantity.toInt()} unid',
                                style: AppTypography.labelMedium,
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: AppColors.primary, size: 20),
                                    onPressed: () => _editBottle(index),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: AppColors.warning, size: 20),
                                    onPressed: () => _deleteBottle(index),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'COP \$${formatNumberWithThousandsSeparator(bottle.costPerUnit)}/unid',
                                style: AppTypography.bodySmall,
                              ),
                              Text(
                                'Subtotal: COP \$${formatNumberWithThousandsSeparator(bottle.totalCost)}',
                                style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          if (bottle.provider != null || bottle.notes != null) ...[
                            const SizedBox(height: 8),
                            if (bottle.provider != null)
                              Text('Proveedor: ${bottle.provider}', style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                            if (bottle.notes != null)
                              Text('Notas: ${bottle.notes}', style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Resumen total
              Card(
                color: AppColors.primary.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RESUMEN TOTAL POR TAMAÑO', style: AppTypography.labelLarge),
                      const SizedBox(height: 12),
                      ..._groupBySize().entries.map((entry) {
                        final size = entry.key;
                        final data = entry.value;
                        final qty = (data['quantity'] as double).toInt();
                        final cost = data['totalCost'] as double;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Potes $size:',
                                style: AppTypography.bodyMedium,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$qty unidades',
                                    style: AppTypography.labelMedium,
                                  ),
                                  Text(
                                    'COP \$${formatNumberWithThousandsSeparator(cost)}',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('TOTAL GENERAL:', style: AppTypography.labelLarge),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${_bottlesList.fold<int>(0, (sum, b) => sum + b.quantity.toInt())} potes',
                                style: AppTypography.labelMedium,
                              ),
                              Text(
                                'COP \$${formatNumberWithThousandsSeparator(totalCompra)}',
                                style: AppTypography.h3.copyWith(color: AppColors.success),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botones finales
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.grey300,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Cancelar', style: AppTypography.labelLarge.copyWith(color: AppColors.black)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveAllBottles,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                          : Text('Guardar Todo', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ] else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 48, color: AppColors.grey300),
                      const SizedBox(height: 12),
                      Text('Agrega potes para comenzar', style: AppTypography.bodyMedium.copyWith(color: AppColors.grey500)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
