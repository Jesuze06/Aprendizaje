import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/app.dart';
import 'package:maison_des_parfaum/core/navigation/navigation_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_movement_provider.dart';
import 'package:maison_des_parfaum/features/inventory/providers/inventory_usage_provider.dart';
import 'package:maison_des_parfaum/features/sales/providers/sales_provider.dart';
import 'package:maison_des_parfaum/features/expenses/providers/expense_provider.dart';
import 'package:maison_des_parfaum/features/orders/providers/order_provider.dart';
import 'package:maison_des_parfaum/features/finance/providers/finance_provider.dart';
import 'package:maison_des_parfaum/features/partner_loans/providers/partner_loan_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  runApp(const MyAppWithProviders());
}

class MyAppWithProviders extends StatelessWidget {
  const MyAppWithProviders({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => InventoryMovementProvider()),
        ChangeNotifierProvider(create: (_) => InventoryUsageProvider()),
        ChangeNotifierProvider(create: (_) => SalesProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => PartnerLoanProvider()),
      ],
      child: const MyApp(),
    );
  }
}
