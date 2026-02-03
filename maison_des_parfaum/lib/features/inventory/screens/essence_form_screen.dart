import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/inventory_item.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';

/// Pantalla especializada para registrar Esencias
class EssenceFormScreen extends StatefulWidget {
  final InventoryItem? essence;

  const EssenceFormScreen({Key? key, this.essence}) : super(key: key);

  @override
  State<EssenceFormScreen> createState() => _EssenceFormScreenState();
}

class _EssenceFormScreenState extends State<EssenceFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _quantityController;
  late TextEditingController _totalPriceController;
  late TextEditingController _minimumThresholdController;
  late TextEditingController _providerController;
  late TextEditingController _notesController;

  String _selectedEssenceType = 'Rosa';
  final List<String> essenceTypes = [
    'Rosa',
    'Lavanda',
    'Jazmín',
    'Vainilla',
    'Floral',
    'Frutal',
    'Cítrico',
    'Amaderado',
    'Otra'
  ];
  bool _isLoading = false;
  late DateTime _purchaseDate;

  @override
  void initState() {
    super.initState();
    _purchaseDate = widget.essence?.purchaseDate ?? DateTime.now();
    _nameController = TextEditingController(text: widget.essence?.name ?? '');
    _quantityController = TextEditingController(
        text: widget.essence?.quantity.toString() ?? '');
    _totalPriceController = TextEditingController(
        text: widget.essence?.totalCost.toString() ?? '');
    _minimumThresholdController = TextEditingController(
        text: widget.essence?.minimumThreshold?.toString() ?? '');
    _providerController = TextEditingController(text: widget.essence?.provider ?? '');
    _notesController = TextEditingController(text: widget.essence?.notes ?? '');
    
    _selectedEssenceType = widget.essence?.notes?.split(' - ').first ?? 'Rosa';
  }

  Future<void> _selectPurchaseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _totalPriceController.dispose();
    _minimumThresholdController.dispose();
    _providerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveEssence() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el nombre de la esencia')),
      );
      return;
    }

    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa la cantidad en gramos')),
      );
      return;
    }

    if (_totalPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el precio total')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<InventoryProvider>();
      double quantity = double.parse(_quantityController.text);
      double totalPrice = parseColombianCurrency(_totalPriceController.text);

      if (widget.essence == null) {
        // Crear nueva esencia
        final newEssence = InventoryItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          quantity: quantity,
          unit: 'g',
          costPerUnit: totalPrice / quantity, // Calcular costo por gramo automáticamente
          purchaseDate: _purchaseDate,
          provider: _providerController.text.isEmpty ? null : _providerController.text,
          minimumThreshold: _minimumThresholdController.text.isEmpty 
              ? null 
              : double.parse(_minimumThresholdController.text),
          category: 'material',
          notes: _selectedEssenceType.isNotEmpty 
              ? '$_selectedEssenceType - ${_notesController.text}'
              : (_notesController.text.isEmpty ? null : _notesController.text),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await provider.addItem(newEssence);
      } else {
        // Editar esencia existente
        double quantity = double.parse(_quantityController.text);
        double totalPrice = parseColombianCurrency(_totalPriceController.text);
        
        final updatedEssence = widget.essence!.copyWith(
          name: _nameController.text,
          quantity: quantity,
          costPerUnit: totalPrice / quantity, // Calcular costo por gramo automáticamente
          purchaseDate: _purchaseDate,
          provider: _providerController.text.isEmpty ? null : _providerController.text,
          minimumThreshold: _minimumThresholdController.text.isEmpty 
              ? null 
              : double.parse(_minimumThresholdController.text),
          notes: _selectedEssenceType.isNotEmpty 
              ? '$_selectedEssenceType - ${_notesController.text}'
              : (_notesController.text.isEmpty ? null : _notesController.text),
          updatedAt: DateTime.now(),
        );
        await provider.updateItem(updatedEssence);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Esencia guardada correctamente')),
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
        title: Text(widget.essence == null ? 'Nueva Esencia' : 'Editar Esencia'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tipo de esencia
            DropdownButtonFormField<String>(
              value: _selectedEssenceType,
              decoration: InputDecoration(
                labelText: 'Tipo de Esencia',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.opacity, color: AppColors.accent),
              ),
              items: essenceTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: _isLoading ? null : (value) {
                setState(() => _selectedEssenceType = value!);
              },
            ),
            SizedBox(height: 16),

            // Nombre de la esencia
            TextField(
              controller: _nameController,
              inputFormatters: [LettersOnlyFormatter()],
              decoration: InputDecoration(
                labelText: 'Nombre de la esencia',
                hintText: 'Ej: Esencia de Rosa Premium',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.local_florist, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Fecha de compra
            InkWell(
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
            SizedBox(height: 16),

            // Cantidad en gramos
            TextField(
              inputFormatters: [NumericInputFormatter()],
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Cantidad (g)',
                hintText: '0.00',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.water_drop, color: AppColors.primary),
                suffixText: 'g',
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Precio total
            TextField(
              inputFormatters: [NumericInputFormatter()],
              controller: _totalPriceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Precio Total (COP)',
                hintText: 'Ej: 50000 o 50000,50',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.attach_money, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Umbral mínimo
            TextField(
              inputFormatters: [NumericInputFormatter()],
              controller: _minimumThresholdController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Umbral mínimo en gramos (opcional)',
                hintText: 'Ej: 100',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.warning_amber, color: AppColors.warning),
                suffixText: 'g',
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Proveedor
            TextField(
              controller: _providerController,
              inputFormatters: [AlphanumericInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Proveedor (opcional)',
                hintText: 'Nombre del proveedor',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.business, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Notas adicionales
            TextField(
              controller: _notesController,
              inputFormatters: [AlphanumericInputFormatter()],
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas adicionales (opcional)',
                hintText: 'Ej: Aroma fuerte, mejor para mezclas...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.notes, color: AppColors.primary),
              ),
              enabled: !_isLoading,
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
                      'Resumen de Costo',
                      style: AppTypography.labelLarge,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Cantidad: ${_quantityController.text.isEmpty ? "0" : _quantityController.text} g',
                      style: AppTypography.bodySmall,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Inversión Total:',
                          style: AppTypography.labelLarge,
                        ),
                        Text(
                          'COP \$${_totalPriceController.text.isEmpty ? "0" : _totalPriceController.text}',
                          style: AppTypography.h3.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
                    onPressed: _isLoading ? null : _saveEssence,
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
