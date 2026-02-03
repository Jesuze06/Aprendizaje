import 'package:flutter/material.dart';

/// Estados de navegación
enum NavigationTab {
  home,
  inventory,
  sales,
  expenses,
  orders,
  finance,
  reports,
  partnerLoans,
}

/// Controlador de navegación principal
class NavigationProvider extends ChangeNotifier {
  NavigationTab _currentTab = NavigationTab.home;

  NavigationTab get currentTab => _currentTab;

  void setTab(NavigationTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  int get tabIndex => _currentTab.index;
}
