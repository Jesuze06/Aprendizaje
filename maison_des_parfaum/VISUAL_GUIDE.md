# 🎨 VISUAL GUIDE - ARQUITECTURA INTEGRADA

```
╔════════════════════════════════════════════════════════════════╗
║         MAISON DES PARFUMS - SISTEMA INTEGRADO                ║
║                  Estado: 🟢 OPERATIVO                          ║
╚════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────────────────────────────┐
│                    USUARIO (Mobile App)                      │
└─────────────────────────────────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
        ▼                  ▼                  ▼
    ┌─────────┐        ┌─────────┐      ┌─────────┐
    │INVENTARIO│       │ VENTAS  │      │FINANZAS │
    │ Screen  │       │ Screen  │      │ Screen  │
    └────┬────┘       └────┬────┘      └────┬────┘
         │                 │               │
         └────────────────┬┴──────────────┬┘
                          │
        ┌─────────────────▼─────────────────┐
        │    PROVIDERS (State Management)    │
        │  ┌───────────────────────────────┐│
        │  │ InventoryProvider             ││
        │  │ SalesProvider                 ││
        │  │ FinanceProvider               ││
        │  │ InventoryMovementProvider     ││
        │  │ InventoryUsageProvider        ││
        │  │ ExpenseProvider               ││
        │  └───────────────────────────────┘│
        └─────────────────┬─────────────────┘
                          │
        ┌─────────────────▼─────────────────┐
        │   REPOSITORIES (Business Logic)   │
        │  ┌───────────────────────────────┐│
        │  │ InventoryRepository           ││
        │  │ SalesRepository               ││
        │  │ FinanceRepository             ││
        │  │ ExpenseRepository             ││
        │  │ InventoryMovementRepository   ││
        │  │ InventoryUsageRepository      ││
        │  └───────────────────────────────┘│
        └─────────────────┬─────────────────┘
                          │
        ┌─────────────────▼─────────────────┐
        │  DATABASE SERVICE (SQLite Local)  │
        └─────────────────┬─────────────────┘
                          │
        ┌─────────────────▼─────────────────────┐
        │         7 TABLAS DE BD                │
        │  ┌──────────────────────────────────┐ │
        │  │ inventory_items    (items)       │ │
        │  │ sales              (ventas)      │ │
        │  │ inventory_movements(historial)   │ │
        │  │ inventory_usage    (tracking)    │ │
        │  │ expenses           (gastos)      │ │
        │  │ orders             (encargos)    │ │
        │  │ partner_loans      (préstamos)   │ │
        │  └──────────────────────────────────┘ │
        └─────────────────────────────────────┘
```

---

## 🔄 FLUJO: CUANDO USUARIO CREA UNA VENTA

```
┌──────────────────────────────────────────────────────────┐
│ USUARIO: "Crearé una venta de 2 botellas por $50.000"   │
└──────────────────────────────────────────────────────────┘
                         │
                         ▼
        ┌────────────────────────────────┐
        │  SalesForm.dart                │
        │  - Selecciona item (qty > 0) ✅│
        │  - Ingresa cantidad: 2         │
        │  - Ingresa precio: $50.000     │
        │  - Presiona GUARDAR            │
        └────────────┬───────────────────┘
                     │
                     ▼
        ┌────────────────────────────────┐
        │ SalesRepository.addSale()      │
        │ Persiste en BD: sales table    │
        │ ├─ inventoryItemId: "bot-001"  │
        │ └─ inventoryQuantityUsed: 2    │
        └────────────┬───────────────────┘
                     │
      ┌──────────────┼──────────────┐
      │              │              │
      ▼              ▼              ▼
  ┌─────────┐  ┌─────────┐  ┌──────────┐
  │INVENTORY│  │HISTORIAL│  │FINANZAS  │
  │UPDATED  │  │RECORDED │  │UPDATED   │
  └────┬────┘  └────┬────┘  └─────┬────┘
       │            │             │
       ▼            ▼             ▼
   qty: 5 →4    mov: +1          +50K
       │            │             │
       └──────────────┴─────────────┘
                  │
                  ▼
         ┌─────────────────────┐
         │ ✅ TODO SINCRONIZADO│
         │ BD PERSISTIDA       │
         │ UI ACTUALIZADA      │
         └─────────────────────┘
```

---

## 📊 VISTA DE DATOS: ANTES VS DESPUÉS DE UNA VENTA

```
ANTES DE VENTA:
┌────────────────┐
│ inventory_items│
├────────────────┤
│ id: bot-001    │
│ qty: 5         │
│ price: $50K    │
└────────────────┘

┌────────────────┐
│ sales          │
├────────────────┤
│ (vacía)        │
└────────────────┘

DESPUÉS DE VENTA:
┌────────────────┐
│ inventory_items│
├────────────────┤
│ id: bot-001    │
│ qty: 3 ✅      │  (qty bajó de 5 a 3)
│ price: $50K    │
└────────────────┘

┌────────────────────────┐
│ sales                  │
├────────────────────────┤
│ id: sale-001           │
│ amount: $100K          │  (2 botellas × $50K)
│ inventoryItemId: bot-1 │  ✅ NUEVO
│ inventoryQuantityUsed:2│  ✅ NUEVO
└────────────────────────┘

┌──────────────────┐
│ inventory_movement│
├──────────────────┤
│ type: "venta"    │
│ itemId: bot-001  │  ✅ NUEVO
│ qty: 2           │
│ reference: cust-1│
└──────────────────┘
```

---

## 📈 CÁLCULOS AUTOMÁTICOS EN DASHBOARD

```
                    SalesRepository
                         │
        ┌────────────────┼────────────────┐
        │                │                │
        ▼                ▼                ▼
    getTotalRevenue   getTotalPaid    getTotalPending
        │                │                │
        │                │                │
   Σ(amount)         Σ(amount          Σ(amount
   WHERE paid=true)  WHERE              WHERE
                     paid=false)        pending=true)
        │                │                │
        └────────────────┼────────────────┘
                         │
                         ▼
              FinanceRepository
                         │
        ┌────────────────┼────────────────┐
        │                │                │
        ▼                ▼                ▼
      Revenue -       Expenses -         ROI
      Gastos       Inventario Used    (P/Cost)*100
        │                │                │
        │                │                │
        └────────────────┼────────────────┘
                         │
                         ▼
                 FinancialSummary
                (actualizar UI)
```

---

## 🎯 VISTA DE MÓDULOS: CONEXIONES

```
    INVENTARIO                    VENTAS
    ┌──────────┐               ┌──────────┐
    │          │               │          │
    │ Items    │──FK────────→  │ Dropdown │ (solo qty>0)
    │ qty: 5   │               │ Select   │
    │          │               └────┬─────┘
    └─────┬────┘                    │
          │                         │ (deduce)
          │                    ┌────▼────────┐
          │                    │ Vender 2 ud │
          │                    └────┬────────┘
          │                         │
          └─────────────┬──────────┘
                        │
                        ▼ (actualizar)
                    qty: 3 ✅
                        │
                        ├──────────────┐
                        │              │
                        ▼              ▼
                   HISTORIAL      FINANZAS
                   (Movimiento)   (Ingresos)
                   ┌─────────┐    ┌─────────┐
                   │Venta    │    │+$100K   │
                   │2 botellas   │          │
                   └─────────┘    └─────────┘
```

---

## 🔐 FLUJO DE PERSISTENCIA

```
Usuario Input
    │
    ▼
Validación en UI
    │ (nombre, qty, etc)
    ▼
Provider (SalesProvider)
    │
    ├─ setLoading(true)
    │
    ▼
Repository (SalesRepository)
    │
    ├─ Crear modelo Sale
    │
    ├─ DatabaseService.insert()
    │
    ├─ InventoryRepository.updateItem()
    │
    ├─ InventoryMovementRepository.insert()
    │
    ├─ InventoryUsageRepository.insert()
    │
    ▼
SQLite (Persistencia)
    │
    ├─ sales table
    ├─ inventory_items table
    ├─ inventory_movements table
    └─ inventory_usage table
    │
    ▼
Provider notifyListeners()
    │
    ▼
UI Rebuild
    │
    ▼
Usuario ve cambios ✅
```

---

## 🏆 ESTADO FINAL

```
╔═══════════════════════════════════════════════════════╗
║              INTEGRACIÓN COMPLETADA ✅                ║
╠═══════════════════════════════════════════════════════╣
║                                                       ║
║  Inventario    ←→  Ventas  ←→  Finanzas              ║
║                                                       ║
║  ✅ Datos sincronizados en tiempo real               ║
║  ✅ Historial auditable completo                     ║
║  ✅ Cálculos automáticos                             ║
║  ✅ Persistencia en BD                               ║
║  ✅ Sin puntos de fallo                              ║
║                                                       ║
║  Estado: 🟢 OPERATIVO Y LISTO PARA PRODUCCIÓN        ║
║                                                       ║
╚═══════════════════════════════════════════════════════╝
```

---

## 📊 DISTRIBUCIÓN DE RESPONSABILIDADES

```
┌─────────────────┐
│   UI LAYER      │     Pantallas: Inventory, Sales, Finance, History
│                 │     (Le ve el usuario)
└────────────────┬┘
                 │
┌────────────────▼┐
│  PROVIDER LAYER │     State management y notificaciones
│                 │     (Maneja estado de la app)
└────────────────┬┘
                 │
┌────────────────▼┐
│ REPOSITORY LAYER│     Lógica de negocio y reglas
│                 │     (Cómo se hacen las cosas)
└────────────────┬┘
                 │
┌────────────────▼┐
│ SERVICE LAYER   │     Acceso a BD y APIs
│                 │     (Comunicación con BD)
└────────────────┬┘
                 │
┌────────────────▼┐
│  DATA LAYER     │     SQLite Database
│                 │     (Almacenamiento)
└─────────────────┘
```

---

## 🎯 MATRIZ DE DECISIONES

```
¿Usuario crea una venta?
    │
    ├─ ¿Item existe? → Sí ✅ / No ❌
    │
    ├─ ¿qty > 0? → Sí ✅ (aparece en dropdown) / No ❌
    │
    ├─ ¿Cantidad válida? → Sí ✅ / No ❌
    │
    ├─ ¿Cliente no vacío? → Sí ✅ / No ❌
    │
    ▼
Guardar en BD
    │
    ├─ ✅ Deducir inventario
    ├─ ✅ Registrar movimiento
    ├─ ✅ Registrar uso
    └─ ✅ Actualizar UI
```

---

## 💾 DIAGRAMA DE TABLAS

```
inventory_items              sales
┌────────────┐             ┌──────────────┐
│ id (PK)    │             │ id (PK)      │
│ name       │             │ clientName   │
│ quantity   │───FK────→   │ inventoryId  │ ✅ NUEVO
│ costPerUnit│             │ quantity     │ ✅ NUEVO
│ category   │             │ amount       │
└────────────┘             │ paid         │
                           └──────────────┘
                                 ▲
                                 │
inventory_movements     inventory_usage
┌────────────┐        ┌──────────────┐
│ id (PK)    │        │ id (PK)      │
│ type       │        │ saleId (FK)  │
│ itemId(FK) │        │ itemId (FK)  │
│ quantity   │        │ quantity     │
│ totalAmount│        └──────────────┘
│ reference  │
└────────────┘
```

---

**Visual Guide completa. Ver DOCUMENTATION_INDEX.md para más información.** 📚
