import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/constants/app_constants.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/number_formatter.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/order.dart';
import 'package:maison_des_parfaum/features/orders/providers/order_provider.dart';

/// Pantalla para agregar/editar órdenes/encargos
class OrderFormScreen extends StatefulWidget {
  final Order? order;

  const OrderFormScreen({Key? key, this.order}) : super(key: key);

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  late TextEditingController _perfumeNameController;
  late TextEditingController _quantityController;
  late TextEditingController _agreedPriceController;
  late TextEditingController _clientNameController;
  late TextEditingController _notesController;

  String _selectedStatus = 'pendiente';
  bool _isLoading = false;
  double _totalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _perfumeNameController = TextEditingController(text: widget.order?.perfumeName ?? '');
    _quantityController = TextEditingController(
        text: widget.order?.quantity.toString() ?? '');
    _agreedPriceController = TextEditingController(
        text: widget.order?.agreedPrice.toString() ?? '');
    _clientNameController = TextEditingController(
        text: widget.order?.clientName ?? '');
    _notesController = TextEditingController(text: widget.order?.notes ?? '');
    
    _selectedStatus = widget.order?.status ?? 'pendiente';

    // Agregar listeners para calcular total
    _quantityController.addListener(_updateTotal);
    _agreedPriceController.addListener(_updateTotal);
    
    _updateTotal();
  }

  void _updateTotal() {
    double quantity = double.tryParse(_quantityController.text) ?? 0;
    double price = parseColombianCurrency(_agreedPriceController.text);
    setState(() {
      _totalPrice = quantity * price;
    });
  }

  @override
  void dispose() {
    _perfumeNameController.dispose();
    _quantityController.dispose();
    _agreedPriceController.dispose();
    _clientNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveOrder() async {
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

    if (_agreedPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el precio acordado')),
      );
      return;
    }

    if (_clientNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el nombre del cliente')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<OrderProvider>();

      if (widget.order == null) {
        // Crear nuevo encargo
        final newOrder = Order(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          perfumeName: _perfumeNameController.text,
          quantity: double.parse(_quantityController.text),
          agreedPrice: parseColombianCurrency(_agreedPriceController.text),
          clientName: _clientNameController.text,
          orderDate: DateTime.now(),
          expectedDeliveryDate: DateTime.now().add(Duration(days: 7)),
          status: _selectedStatus,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await provider.addOrder(newOrder);
      } else {
        // Editar encargo existente
        final updatedOrder = widget.order!.copyWith(
          perfumeName: _perfumeNameController.text,
          quantity: double.parse(_quantityController.text),
          agreedPrice: parseColombianCurrency(_agreedPriceController.text),
          clientName: _clientNameController.text,
          status: _selectedStatus,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          updatedAt: DateTime.now(),
        );
        await provider.updateOrder(updatedOrder);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Encargo guardado correctamente')),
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
        title: Text(widget.order == null ? 'Nuevo Encargo' : 'Editar Encargo'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cliente
            TextField(
              controller: _clientNameController,
              inputFormatters: [LettersOnlyFormatter()],
              decoration: InputDecoration(
                labelText: 'Nombre del cliente',
                hintText: 'Ej: Juan Pérez',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.person, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Nombre del perfume
            TextField(
              controller: _perfumeNameController,
              inputFormatters: [AlphanumericInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Nombre del perfume',
                hintText: 'Ej: Perfume de Rosas',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.local_florist, color: AppColors.primary),
              ),
              enabled: !_isLoading,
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
                      prefixIcon: Icon(Icons.shopping_bag, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    inputFormatters: [NumericInputFormatter()],
                    controller: _agreedPriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Precio (COP)',
                      hintText: 'Ej: 50000',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: Icon(Icons.attach_money, color: AppColors.primary),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Estado del encargo
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.assignment, color: AppColors.primary),
              ),
              items: AppConstants.orderStatuses.map((status) {
                return DropdownMenuItem(value: status, child: Text(status));
              }).toList(),
              onChanged: _isLoading ? null : (value) {
                setState(() => _selectedStatus = value!);
              },
            ),
            SizedBox(height: 16),

            // Notas
            TextField(
              inputFormatters: [AlphanumericInputFormatter()],
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas (opcional)',
                hintText: 'Especificaciones, instrucciones especiales...',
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
                      'Resumen del Encargo',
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
                          'Precio acordado: COP \$${_agreedPriceController.text.isEmpty ? "0" : _agreedPriceController.text}',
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
                    onPressed: _isLoading ? null : _saveOrder,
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
