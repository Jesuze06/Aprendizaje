# 📁 Guía Rápida de Carpetas

## Estructura del Proyecto

```
lib/
│
├── 🔧 core/                    ← Funciones compartidas
│   ├── constants/
│   │   └── app_constants.dart  ← Todas las constantes
│   └── utils/                  ← Funciones de utilidad
│
├── 📊 data/                    ← CAPA DE DATOS (donde vive la lógica de negocio)
│   ├── models/                 ← MODELOS (entidades)
│   │   ├── inventory_item.dart ← 📦 Material/insumo
│   │   ├── expense.dart        ← 💸 Gasto
│   │   ├── sale.dart           ← 🧴 Venta
│   │   ├── order.dart          ← 📋 Encargo
│   │   ├── financial_summary.dart ← 💰 Financiero
│   │   └── models.dart         ← Índice de exportación
│   ├── services/               ← Servicios (BD, API)
│   │   ├── database_service.dart
│   │   ├── inventory_service.dart
│   │   ├── sales_service.dart
│   │   └── finance_service.dart
│   └── repositories/           ← Repositorios (contrato entre data y features)
│       ├── inventory_repository.dart
│       ├── sales_repository.dart
│       └── finance_repository.dart
│
└── ✨ features/                ← MÓDULOS DE LA APP
    ├── 📦 inventory/           ← Gestión de Inventario
    │   ├── screens/            ← Pantallas UI
    │   │   ├── inventory_list_screen.dart
    │   │   └── add_item_screen.dart
    │   └── widgets/            ← Componentes reutilizables
    │       ├── inventory_card.dart
    │       └── stock_alert_widget.dart
    │
    ├── 💸 expenses/            ← Gestión de Gastos
    │   ├── screens/
    │   │   ├── expenses_list_screen.dart
    │   │   └── add_expense_screen.dart
    │   └── widgets/
    │       └── expense_card.dart
    │
    ├── 🧴 sales/               ← Perfumes Vendidos
    │   ├── screens/
    │   │   ├── sales_list_screen.dart
    │   │   ├── add_sale_screen.dart
    │   │   └── pending_payments_screen.dart
    │   └── widgets/
    │       ├── sale_card.dart
    │       └── payment_status_badge.dart
    │
    ├── 📋 orders/              ← Perfumes Encargados
    │   ├── screens/
    │   │   ├── orders_list_screen.dart
    │   │   ├── add_order_screen.dart
    │   │   └── order_details_screen.dart
    │   └── widgets/
    │       ├── order_card.dart
    │       └── order_status_selector.dart
    │
    ├── 💰 finance/             ← Panel Financiero (CORAZÓN)
    │   ├── screens/
    │   │   ├── finance_dashboard_screen.dart
    │   │   ├── financial_summary_screen.dart
    │   │   └── debts_screen.dart
    │   └── widgets/
    │       ├── kpi_card.dart
    │       ├── chart_widget.dart
    │       └── profit_loss_widget.dart
    │
    └── 📊 reports/             ← Reportes y Gráficas
        ├── screens/
        │   ├── reports_screen.dart
        │   ├── monthly_summary_screen.dart
        │   └── export_screen.dart
        └── widgets/
            ├── chart_card.dart
            └── export_button.dart
```

---

## 🎯 Dónde Agregar Cosas

### ❓ "Necesito agregar un nuevo campo a Ventas"
→ Ir a: `lib/data/models/sale.dart`

### ❓ "Quiero hacer una pantalla para listar materiales"
→ Crear: `lib/features/inventory/screens/inventory_list_screen.dart`

### ❓ "Necesito una función que calcule la ganancia"
→ Crear: `lib/data/services/finance_service.dart`

### ❓ "Quiero un botón reutilizable para agregar items"
→ Crear: `lib/features/inventory/widgets/add_item_button.dart`

### ❓ "Necesito una constante nueva"
→ Ir a: `lib/core/constants/app_constants.dart`

---

## 📦 Capa de Datos (Data Layer) - IMPORTANTE

### `models/` 
Aquí viven las **entidades** del negocio:
- `InventoryItem` - Un material
- `Expense` - Un gasto
- `Sale` - Una venta
- `Order` - Un encargo
- `FinancialSummary` - Resumen financiero

**Responsabilidad**: Definir estructura de datos

### `services/` 
Aquí está la **lógica pura de negocio**:
- `InventoryService` - Funciones sobre inventario
- `SalesService` - Funciones sobre ventas
- `FinanceService` - Cálculos financieros

**Responsabilidad**: Implementar reglas de negocio

### `repositories/` 
Aquí está la **interfaz de datos**:
- `InventoryRepository` - Interfaz para acceder a inventario
- `SalesRepository` - Interfaz para acceder a ventas

**Responsabilidad**: Abstraer de dónde vienen los datos (BD local, Firebase, API)

---

## ✨ Capa de Features (Presentación) - IMPORTANTE

### `screens/` 
Pantallas **completas** de la app:
```dart
// Ejemplo: inventory_list_screen.dart
class InventoryListScreen extends StatelessWidget {
  // Aquí va toda la pantalla de listar materiales
  // Llamará al repositorio/servicio
}
```

### `widgets/` 
Componentes **reutilizables**:
```dart
// Ejemplo: inventory_card.dart
class InventoryCard extends StatelessWidget {
  // Tarjeta para mostrar un material
  // Puede usarse en cualquier pantalla
}
```

---

## 🔄 Flujo de Datos Típico

```
Usuario interactúa
    ↓
Features/screens/ (UI)
    ↓
Data/repositories/ (abstracción)
    ↓
Data/services/ (lógica de negocio)
    ↓
Data/models/ (entidades)
    ↓
Data/services/ (guardar en BD)
    ↓
Mostrar resultado al usuario
```

---

## 💡 Reglas de Oro

1. **Modelos en `data/models/`** - Nunca en `features/`
2. **Lógica en `data/services/`** - Nunca en `features/`
3. **UI en `features/screens/` y `widgets/`** - Nunca en `data/`
4. **Constantes en `core/constants/`** - Nunca hardcodeadas
5. **Imports claros** - Usar `import 'package:...';` o rutas relativas

---

## 📌 Ejemplos de Rutas de Importación

```dart
// ✅ BIEN - Importar modelo
import 'package:maison_des_parfaum/data/models/models.dart';

// ✅ BIEN - Importar servicio
import 'package:maison_des_parfaum/data/services/inventory_service.dart';

// ✅ BIEN - Importar constantes
import 'package:maison_des_parfaum/core/constants/app_constants.dart';

// ❌ MAL - Hardcodear strings
final String name = "Esencia Rosa"; // Usar constante

// ❌ MAL - Lógica de negocio en pantalla
double profit = sale.totalPrice - expenses;  // Mover a service
```

---

## 📝 Checklist al Agregar Funcionalidad

- [ ] ¿Necesito nuevo modelo? → Crear en `data/models/`
- [ ] ¿Necesito nueva lógica? → Crear en `data/services/`
- [ ] ¿Necesito guardar en BD? → Usar `data/repositories/`
- [ ] ¿Necesito nueva pantalla? → Crear en `features/X/screens/`
- [ ] ¿Necesito componente reutilizable? → Crear en `features/X/widgets/`
- [ ] ¿Tengo nueva constante? → Agregar a `core/constants/`

---

Última actualización: Diciembre 18, 2024
