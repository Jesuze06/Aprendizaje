/// Constantes de la aplicación
class AppConstants {
  // Tipos de gastos
  static const List<String> expenseTypes = [
    'recarga',
    'pasaje',
    'prueba',
    'otro',
  ];

  // Métodos de pago
  static const List<String> paymentMethods = [
    'efectivo',
    'tarjeta',
    'transferencia',
    'cheque',
  ];

  // Estados de órdenes
  static const List<String> orderStatuses = [
    'pendiente',
    'en_proceso',
    'entregado',
    'cancelado',
  ];

  // Categorías de inventario
  static const List<String> inventoryCategories = [
    'material',
    'envase',
    'componente',
  ];

  // Unidades de medida
  static const List<String> units = [
    'ml',
    'gr',
    'pote',
    'unidad',
    'kg',
  ];

  // Formatos
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String currencySymbol = 'COP \$';

  // Valores por defecto
  static const double defaultThresholdPercentage = 0.20; // 20% alerta
}

/// Strings y textos de la app
class AppStrings {
  // Navegación
  static const String homeTab = 'Inicio';
  static const String inventoryTab = 'Inventario';
  static const String salesTab = 'Ventas';
  static const String expensesTab = 'Gastos';
  static const String ordersTab = 'Encargos';
  static const String financeTab = 'Finanzas';
  static const String reportsTab = 'Reportes';

  // Botones
  static const String addButton = 'Agregar';
  static const String editButton = 'Editar';
  static const String deleteButton = 'Eliminar';
  static const String saveButton = 'Guardar';
  static const String cancelButton = 'Cancelar';
  static const String confirmButton = 'Confirmar';

  // Mensajes
  static const String successMessage = 'Operación completada';
  static const String errorMessage = 'Ha ocurrido un error';
  static const String confirmDeleteMessage =
      '¿Está seguro de que desea eliminar?';
}
