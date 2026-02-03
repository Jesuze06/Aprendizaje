import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/constants/app_constants.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/inventory_item.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';

/// Pantalla para agregar/editar materiales de inventario
class InventoryFormScreen extends StatefulWidget {
  final InventoryItem? item;

  const InventoryFormScreen({Key? key, this.item}) : super(key: key);

  @override
  State<InventoryFormScreen> createState() => _InventoryFormScreenState();
}

class _InventoryFormScreenState extends State<InventoryFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _quantityController;
  late TextEditingController _costPerUnitController;
  late TextEditingController _minimumThresholdController;
  late TextEditingController _providerController;
  late TextEditingController _notesController;

  String _selectedCategory = AppConstants.inventoryCategories.first;
  String _selectedUnit = AppConstants.units.first;
  String _selectedSpecification = ''; // Para especificaciones dinámicas
  bool _isLoading = false;
  late DateTime _purchaseDate;

  // Especificaciones solo para material (esencias)
  static const Map<String, List<String>> categorySpecifications = {
    'material': ['Esencia', 'Alcohol', 'Agua', 'Otro'],
    'envase': ['30ml', '50ml', '100ml', '250ml', '500ml', '1L', 'potes', 'Otro'],
  };

  @override
  void initState() {
    super.initState();
    _purchaseDate = widget.item?.purchaseDate ?? DateTime.now();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _quantityController = TextEditingController(
        text: widget.item?.quantity.toString() ?? '');
    _costPerUnitController = TextEditingController(
        text: widget.item?.costPerUnit.toString() ?? '');
    _minimumThresholdController = TextEditingController(
        text: widget.item?.minimumThreshold?.toString() ?? '');
    _providerController = TextEditingController(text: widget.item?.provider ?? '');
    _notesController = TextEditingController(text: widget.item?.notes ?? '');
    
    _selectedCategory = widget.item?.category ?? AppConstants.inventoryCategories.first;
    _selectedUnit = widget.item?.unit ?? AppConstants.units.first;
    
    // Inicializar especificación desde las notas o nombre del item
    // Para envases, intentar extraer del nombre (ej: "Pote 30ml" → "30ml")
    String? extractedSpec;
    
    if (_selectedCategory == 'envase' && widget.item?.name != null) {
      // Intentar extraer especificación del nombre (ej: "Pote 30ml")
      final nameParts = widget.item!.name.split(' ');
      if (nameParts.length >= 2) {
        extractedSpec = nameParts.sublist(1).join(' '); // "30ml"
      }
    }
    
    // Si no se encontró en nombre, intentar desde notas
    if (extractedSpec == null || extractedSpec.isEmpty) {
      extractedSpec = widget.item?.notes?.split(' - ').first;
    }
    
    // Validar que el valor está en las opciones disponibles
    List<String>? validSpecs = categorySpecifications[_selectedCategory];
    
    if (extractedSpec != null && extractedSpec.isNotEmpty && 
        validSpecs != null && validSpecs.contains(extractedSpec)) {
      _selectedSpecification = extractedSpec;
    } else if (validSpecs != null && validSpecs.isNotEmpty) {
      _selectedSpecification = validSpecs.first;
    } else {
      _selectedSpecification = '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _costPerUnitController.dispose();
    _minimumThresholdController.dispose();
    _providerController.dispose();
    _notesController.dispose();
    super.dispose();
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

  Future<void> _saveItem() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el nombre del material')),
      );
      return;
    }

    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa la cantidad')),
      );
      return;
    }

    if (_costPerUnitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el costo por unidad')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<InventoryProvider>();
      
      if (widget.item == null) {
        // Crear nuevo
        final newItem = InventoryItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          quantity: double.parse(_quantityController.text),
          unit: _selectedUnit,
          costPerUnit: parseColombianCurrency(_costPerUnitController.text),
          purchaseDate: _purchaseDate,
          provider: _providerController.text.isEmpty ? null : _providerController.text,
          minimumThreshold: _minimumThresholdController.text.isEmpty 
              ? null 
              : double.parse(_minimumThresholdController.text),
          category: _selectedCategory,
          notes: _selectedSpecification.isNotEmpty 
              ? '$_selectedSpecification - ${_notesController.text}'
              : (_notesController.text.isEmpty ? null : _notesController.text),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await provider.addItem(newItem);
      } else {
        // Editar existente
        final updatedItem = widget.item!.copyWith(
          name: _nameController.text,
          quantity: double.parse(_quantityController.text),
          unit: _selectedUnit,
          costPerUnit: parseColombianCurrency(_costPerUnitController.text),
          provider: _providerController.text.isEmpty ? null : _providerController.text,
          minimumThreshold: _minimumThresholdController.text.isEmpty 
              ? null 
              : double.parse(_minimumThresholdController.text),
          category: _selectedCategory,
          notes: _selectedSpecification.isNotEmpty 
              ? '$_selectedSpecification - ${_notesController.text}'
              : (_notesController.text.isEmpty ? null : _notesController.text),
          updatedAt: DateTime.now(),
        );
        await provider.updateItem(updatedItem);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Material guardado correctamente')),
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
        title: Text(widget.item == null ? 'Nuevo Componente' : 'Editar Componente'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre
            TextField(
              controller: _nameController,
              inputFormatters: [AlphanumericInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Nombre del componente',
                hintText: 'Ej: Pote 50ml, Tapa negra',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.inventory_2, color: AppColors.primary),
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
            
            // Cantidad y Unidad - O Tamaño para envases
            if (_selectedCategory == 'envase') ...[
              // Para envases: Tamaño del envase
              DropdownButtonFormField<String>(
                value: _selectedSpecification.isNotEmpty 
                    ? _selectedSpecification 
                    : categorySpecifications[_selectedCategory]!.first,
                decoration: InputDecoration(
                  labelText: 'Tamaño del Envase',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.local_drink, color: AppColors.primary),
                ),
                items: categorySpecifications['envase']!.map((spec) {
                  return DropdownMenuItem(value: spec, child: Text(spec));
                }).toList(),
                onChanged: _isLoading ? null : (value) {
                  setState(() => _selectedSpecification = value!);
                },
              ),
              SizedBox(height: 16),
              // Cantidad de envases
              TextField(
                controller: _quantityController,
                inputFormatters: [NumericInputFormatter()],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Cantidad de envases',
                  hintText: '0',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.inventory_2, color: AppColors.primary),
                  suffixText: 'unidades',
                ),
                enabled: !_isLoading,
              ),
            ] else ...[
              // Para otros: Cantidad con unidad seleccionable
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _quantityController,
                      inputFormatters: [NumericInputFormatter()],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Cantidad',
                        hintText: '0',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.inventory_2, color: AppColors.primary),
                        suffixText: _selectedUnit,
                      ),
                      enabled: !_isLoading,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedUnit,
                      decoration: InputDecoration(
                        labelText: 'Unidad',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: AppConstants.units.map((unit) {
                        return DropdownMenuItem(value: unit, child: Text(unit));
                      }).toList(),
                      onChanged: _isLoading ? null : (value) {
                        setState(() => _selectedUnit = value!);
                      },
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: 16),

            // Costo por unidad
            TextField(
              inputFormatters: [NumericInputFormatter()],
              controller: _costPerUnitController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Costo por unidad (COP)',
                hintText: 'Ej: 2500 o 2500,75',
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
                labelText: 'Umbral mínimo (opcional)',
                hintText: 'Cantidad para alerta',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.warning_amber, color: AppColors.warning),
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

            // Notas
            TextField(
              controller: _notesController,
              inputFormatters: [AlphanumericInputFormatter()],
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
                    onPressed: _isLoading ? null : _saveItem,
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
