import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/constants/app_constants.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/utils/currency_parser.dart';
import 'package:maison_des_parfaum/core/utils/input_formatters.dart';
import 'package:maison_des_parfaum/data/models/expense.dart';
import 'package:maison_des_parfaum/features/expenses/providers/expense_provider.dart';

/// Pantalla para agregar/editar gastos
class ExpenseFormScreen extends StatefulWidget {
  final Expense? expense;

  const ExpenseFormScreen({Key? key, this.expense}) : super(key: key);

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _receiptController;
  late TextEditingController _rechargesQuantityController;
  late TextEditingController _testsQuantityController;

  String _selectedExpenseType = AppConstants.expenseTypes.first;
  String _selectedPaymentMethod = AppConstants.paymentMethods.first;
  String _selectedRechargeSize = '50ml';
  bool _isLoading = false;

  final List<String> _rechargeSizes = ['30ml', '50ml', '100ml'];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
        text: widget.expense?.amount.toString() ?? '');
    _descriptionController = TextEditingController(
        text: widget.expense?.description ?? '');
    _receiptController = TextEditingController(
        text: widget.expense?.receipt ?? '');
    _rechargesQuantityController = TextEditingController();
    _testsQuantityController = TextEditingController();
    
    _selectedExpenseType = widget.expense?.expenseType ?? AppConstants.expenseTypes.first;
    _selectedPaymentMethod = widget.expense?.paymentMethod ?? AppConstants.paymentMethods.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _receiptController.dispose();
    _rechargesQuantityController.dispose();
    _testsQuantityController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa el monto')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<ExpenseProvider>();

      if (widget.expense == null) {
        // Crear nuevo gasto
        final newExpense = Expense(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          expenseType: _selectedExpenseType,
          amount: parseColombianCurrency(_amountController.text),
          date: DateTime.now(),
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          paymentMethod: _selectedPaymentMethod,
          receipt: _receiptController.text.isEmpty ? null : _receiptController.text,
          category: _selectedExpenseType,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await provider.addExpense(newExpense);
      } else {
        // Editar gasto existente
        final updatedExpense = widget.expense!.copyWith(
          expenseType: _selectedExpenseType,
          amount: parseColombianCurrency(_amountController.text),
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          paymentMethod: _selectedPaymentMethod,
          receipt: _receiptController.text.isEmpty ? null : _receiptController.text,
          category: _selectedExpenseType,
          updatedAt: DateTime.now(),
        );
        await provider.updateExpense(updatedExpense);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gasto guardado correctamente')),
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
        title: Text(widget.expense == null ? 'Nuevo Gasto' : 'Editar Gasto'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tipo de gasto
            DropdownButtonFormField<String>(
              value: _selectedExpenseType,
              decoration: InputDecoration(
                labelText: 'Tipo de gasto',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.category, color: AppColors.primary),
              ),
              items: AppConstants.expenseTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: _isLoading ? null : (value) {
                setState(() => _selectedExpenseType = value!);
              },
            ),
            SizedBox(height: 16),

            // Monto
            TextField(
              controller: _amountController,
              inputFormatters: [NumericInputFormatter()],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Monto (COP)',
                hintText: 'Ej: 15000 o 15000,50',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.attach_money, color: AppColors.error),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Descripción
            TextField(
              inputFormatters: [AlphanumericInputFormatter()],
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Detalles del gasto...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.description, color: AppColors.primary),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 16),

            // Campos dinámicos según el tipo de gasto
            if (_selectedExpenseType.toLowerCase() == 'recargas') ...[
              // Cantidad de recargas
              TextField(
                controller: _rechargesQuantityController,
                inputFormatters: [NumericInputFormatter()],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Cantidad de recargas hechas',
                  hintText: '0',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.local_drink, color: AppColors.accent),
                  suffixText: 'unidades',
                ),
                enabled: !_isLoading,
              ),
              SizedBox(height: 16),

              // Tamaño de recarga
              DropdownButtonFormField<String>(
                value: _selectedRechargeSize,
                decoration: InputDecoration(
                  labelText: 'Tamaño de Recarga',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.water_drop, color: AppColors.accent),
                ),
                items: _rechargeSizes.map((size) {
                  return DropdownMenuItem(value: size, child: Text(size));
                }).toList(),
                onChanged: _isLoading ? null : (value) {
                  setState(() => _selectedRechargeSize = value!);
                },
              ),
              SizedBox(height: 16),
            ],

            if (_selectedExpenseType.toLowerCase() == 'prueba') ...[
              // Cantidad de pruebas
              TextField(
                controller: _testsQuantityController,
                inputFormatters: [NumericInputFormatter()],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Número de pruebas hechas',
                  hintText: '0',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.science, color: AppColors.warning),
                  suffixText: 'pruebas',
                ),
                enabled: !_isLoading,
              ),
              SizedBox(height: 16),
            ],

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

            // Comprobante
            TextField(
              controller: _receiptController,
              decoration: InputDecoration(
                labelText: 'Comprobante (opcional)',
                hintText: 'Número de recibo',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.receipt, color: AppColors.primary),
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
                    onPressed: _isLoading ? null : _saveExpense,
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
