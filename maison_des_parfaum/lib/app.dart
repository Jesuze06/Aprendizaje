import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maison_des_parfaum/core/theme/app_theme.dart';
import 'package:maison_des_parfaum/core/navigation/navigation_provider.dart';
import 'package:maison_des_parfaum/features/home/screens/home_screen.dart';
import 'package:maison_des_parfaum/features/inventory/screens/inventory_list_screen.dart';
import 'package:maison_des_parfaum/features/sales/screens/sales_list_screen.dart';
import 'package:maison_des_parfaum/features/expenses/screens/expenses_list_screen.dart';
import 'package:maison_des_parfaum/features/orders/screens/orders_list_screen.dart';
import 'package:maison_des_parfaum/features/finance/screens/finance_dashboard_screen.dart';
import 'package:maison_des_parfaum/features/reports/screens/reports_screen.dart';
import 'package:maison_des_parfaum/features/partner_loans/screens/partner_loans_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MAISON DES PARFUMS',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: MainScaffold(),
    );
  }
}

class MainScaffold extends StatelessWidget {
  const MainScaffold({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (context, navigationProvider, child) {
        return Scaffold(
          body: _buildBody(navigationProvider.currentTab),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: navigationProvider.tabIndex,
            onTap: (index) {
              navigationProvider.setTab(NavigationTab.values[index]);
            },
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Inicio',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2),
                label: 'Inventario',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart),
                label: 'Ventas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.money_off),
                label: 'Gastos',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment),
                label: 'Encargos',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.pie_chart),
                label: 'Finanzas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Reportes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long),
                label: 'Préstamos',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(NavigationTab tab) {
    switch (tab) {
      case NavigationTab.home:
        return HomeScreen();
      case NavigationTab.inventory:
        return InventoryListScreen();
      case NavigationTab.sales:
        return SalesListScreen();
      case NavigationTab.expenses:
        return ExpensesListScreen();
      case NavigationTab.orders:
        return OrdersListScreen();
      case NavigationTab.finance:
        return FinanceDashboardScreen();
      case NavigationTab.reports:
        return ReportsScreen();
      case NavigationTab.partnerLoans:
        return PartnerLoansScreen();
    }
  }
}
