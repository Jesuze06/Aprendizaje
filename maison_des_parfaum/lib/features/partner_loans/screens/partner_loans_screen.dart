import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/partner_loan.dart';
import '../providers/partner_loan_provider.dart';

class PartnerLoansScreen extends StatefulWidget {
  const PartnerLoansScreen({Key? key}) : super(key: key);

  @override
  State<PartnerLoansScreen> createState() => _PartnerLoansScreenState();
}

class _PartnerLoansScreenState extends State<PartnerLoansScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartnerLoanProvider>().loadLoans();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<PartnerLoan> _filterByStatus(List<PartnerLoan> loans, String status) {
    if (status == 'pending') {
      return loans.where((l) => !l.isReturned).toList();
    } else if (status == 'returned') {
      return loans.where((l) => l.isReturned).toList();
    }
    return loans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Préstamos de Socios',
          style: AppTypography.h3.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todos'),
            Tab(text: 'Pendientes'),
            Tab(text: 'Devueltos'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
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
      body: Consumer<PartnerLoanProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (provider.loans.isEmpty) {
            return _buildEmptyState();
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildLoansList(provider.loans),
              _buildLoansList(_filterByStatus(provider.loans, 'pending')),
              _buildLoansList(_filterByStatus(provider.loans, 'returned')),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLoanDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Sin préstamos registrados',
            style: AppTypography.bodyLarge.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Presiona + para agregar un nuevo préstamo',
            style: AppTypography.bodySmall.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoansList(List<PartnerLoan> loans) {
    if (loans.isEmpty) {
      return Center(
        child: Text(
          'No hay registros',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return _buildLoanCard(loan);
      },
    );
  }

  Widget _buildLoanCard(PartnerLoan loan) {
    final isReturned = loan.isReturned;
    final statusColor = isReturned ? Colors.green : Colors.orange;
    final statusIcon = isReturned ? Icons.check_circle : Icons.pending;
    final statusText = loan.getStatus();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                        loan.partnerName,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy', 'es').format(loan.loanDate),
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monto',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '\$${loan.amount.toStringAsFixed(2)}',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Estado',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        statusText,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (loan.description != null && loan.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Descripción',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                loan.description!,
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!isReturned)
                  TextButton.icon(
                    onPressed: () => _markAsReturned(loan),
                    icon: const Icon(Icons.check),
                    label: const Text('Devuelto'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.green,
                    ),
                  ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteLoan(loan),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddLoanDialog() {
    showDialog(
      context: context,
      builder: (context) => _LoanFormDialog(
        onSave: (partnerName, amount, description) async {
          final loan = PartnerLoan(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            partnerName: partnerName,
            amount: amount,
            description: description,
            loanDate: DateTime.now(),
            isReturned: false,
            returnDate: null,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          
          if (mounted) {
            await context.read<PartnerLoanProvider>().addLoan(loan);
          }
        },
      ),
    );
  }

  void _markAsReturned(PartnerLoan loan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar devolución'),
        content: Text(
          '¿Marcar este préstamo de \$${loan.amount.toStringAsFixed(2)} como devuelto?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PartnerLoanProvider>().returnLoan(loan.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _deleteLoan(PartnerLoan loan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar préstamo'),
        content: const Text('¿Estás seguro de que deseas eliminar este préstamo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PartnerLoanProvider>().deleteLoan(loan.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _LoanFormDialog extends StatefulWidget {
  final Function(String, double, String?) onSave;

  const _LoanFormDialog({
    Key? key,
    required this.onSave,
  }) : super(key: key);

  @override
  State<_LoanFormDialog> createState() => _LoanFormDialogState();
}

class _LoanFormDialogState extends State<_LoanFormDialog> {
  final _partnerNameController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedPartner = 'Tú';

  @override
  void dispose() {
    _partnerNameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final partnerName = _selectedPartner ?? 'Tú';
    final amount = double.tryParse(_amountController.text);
    final description = _descriptionController.text.isEmpty 
        ? null 
        : _descriptionController.text;

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido')),
      );
      return;
    }

    widget.onSave(partnerName, amount, description);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Préstamo'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedPartner,
              decoration: InputDecoration(
                labelText: 'Socio',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'Tú', child: Text('Tú')),
                DropdownMenuItem(value: 'Mi Socio', child: Text('Mi Socio')),
              ],
              onChanged: (value) {
                setState(() => _selectedPartner = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Monto (\$)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
