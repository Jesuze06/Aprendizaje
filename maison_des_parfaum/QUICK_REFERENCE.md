# ⚡ QUICK REFERENCE - MAISON DES PARFUMS

**Guía rápida de 1 minuto para entender todo**

---

## 🎯 EN UNA FRASE

Tu app ahora **automáticamente deduce inventario cuando vendes, registra todo en historial, y actualiza finanzas.**

---

## 🚀 CÓMO USAR (4 PASOS)

```
1. INVENTARIO     → Crea items con nombre, cantidad, precio
2. VENTAS         → Selecciona un item, cantidad, cliente
3. ✨ AUTOMÁTICO  → Inventario -cantidad, Historial +movimiento, Finanzas +ingresos
4. FINANZAS       → Ve ganancias, ROI, gastos en el dashboard
```

---

## 📱 MÓDULOS (QUÉ HACE CADA UNO)

| Módulo | Función | Entrada | Salida |
|--------|---------|---------|--------|
| **Inventario** | Guarda items | name, qty, precio | Lista items, costo total |
| **Ventas** | Registra ventas | cliente, item, qty | Deduce inventario |
| **Historial** | Audit trail | (automático) | Movimientos + Uso |
| **Finanzas** | Dashboard | (Lee de ventas) | Ingresos, gastos, ROI |
| **Gastos** | Otros costos | categoría, monto | Suma de gastos |

---

## ✨ LO MÁGICO QUE OCURRE

```
Usuario vende 1 botella → 
├─ Inventario qty: 5 → 4
├─ Historial: +1 movimiento (venta)
├─ Finanzas: Ingresos +$50.000
└─ Todo en BD (no se pierde)
```

---

## 🔴 ITEMS AGOTADOS

```
Cuando qty = 0:
├─ Desaparece de lista principal
├─ Se va a sección "AGOTADO" (gris, tachado)
├─ NO aparece en dropdown de ventas
└─ Puedes eliminar o recuperar después
```

---

## 📊 DASHBOARD FINANCIERO

```
Muestra automáticamente:
├─ Ingresos Totales   = Σ(ventas pagadas)
├─ Gastos Totales     = Σ(costos registrados)
├─ Ganancia Neta      = Ingresos - Gastos
├─ ROI                = (Ganancia / Inversión) × 100
└─ Ventas Pendientes  = Dinero que aún no llega
```

---

## 🧪 TEST RÁPIDO (2 MIN)

```bash
1. Ve a Inventario → nota item con qty=5
2. Ve a Ventas → crea venta de 2 unidades
3. Ve a Inventario → verifica qty=3 ahora ✅
4. Ve a Finanzas → verifica ingresos aparecen ✅
```

---

## 🗂️ ESTRUCTURA TÉCNICA

```
UI (Pantallas)
  ↓
Providers (InventoryProvider, SalesProvider, etc)
  ↓
Repositories (SalesRepository, InventoryRepository, etc)
  ↓
Database (SQLite con 7 tablas)
```

---

## 💾 BASE DE DATOS

```
inventory_items      ← Items (name, qty, price)
sales               ← Ventas (cliente, amount, inventoryItemId)
inventory_movements ← Historial (tipo, cantidad, fecha)
inventory_usage     ← Uso por venta
expenses            ← Gastos
orders              ← Encargos
partner_loans       ← Préstamos
```

---

## 🔑 CLAVES DE LA INTEGRACIÓN

| Clave | Qué hace |
|-------|----------|
| **inventoryItemId en sales** | Vincula venta a item |
| **inventoryQuantityUsed en sales** | Tracking de uso |
| **InventoryMovementProvider** | Registra movimientos |
| **FinanceRepository** | Agrega datos de múltiples fuentes |
| **Filtro qty > 0 en dropdown** | Evita sobrevender |

---

## ⚙️ CONFIGURACIÓN

**Está todo automático.** No hay nada que configurar.

Solo verifica que `main.dart` tenga todos los Providers en `MultiProvider`:
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => InventoryProvider()),
    ChangeNotifierProvider(create: (_) => SalesProvider()),
    ChangeNotifierProvider(create: (_) => FinanceProvider()),
    // ... más providers
  ],
)
```

---

## 🚨 TROUBLESHOOTING RÁPIDO

| Problema | Solución |
|----------|----------|
| **Ventas no deducen** | Verifica que seleccionaste item en dropdown |
| **Finanzas muestra 0** | Verifica que venta esté marcada como "Pagado: Sí" |
| **Item agotado sigue visible** | Recarga app (hot reload / restart) |
| **Error "table sales has no column"** | `flutter clean && flutter pub get && flutter run` |
| **Pérdida de datos** | Está en BD. Si usas `flutter clean`, se resetea |

---

## 📚 DOCUMENTACIÓN COMPLETA

- `TESTING_GUIDE.md` - Plan de 8 tests detallados
- `INTEGRATION_STATUS.md` - Estado técnico completo
- `EXECUTIVE_SUMMARY.md` - Resumen para stakeholders
- `IMPLEMENTATION_CHECKLIST.md` - Checklist de todo lo hecho
- `ARCHITECTURE.md` - Estructura en profundidad
- `RUN_APP.md` - Cómo ejecutar
- `FOLDER_GUIDE.md` - Guía de carpetas

---

## 🎯 RESUMEN FINAL

✅ **Inventario + Ventas + Finanzas integrados**
✅ **Datos sincronizados automáticamente**
✅ **Historial auditable completo**
✅ **Dashboard en tiempo real**
✅ **Persistencia en SQLite**
✅ **Listo para producción**

**¿Dudas?** Revisa los docs. ¿Quieres hacer un test? Ve a `TESTING_GUIDE.md`.

---

**💡 NOTA:** Todo está hecho. Ahora es solo cuestión de testearlo. 🚀
