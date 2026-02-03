# 📱 MAISON DES PARFUMS - Sistema de Gestión de Inventario y Finanzas

## 🎯 Objetivo General
App móvil profesional para controlar **inventario, ventas y finanzas** del negocio de perfumes en tiempo real. Diseñada para ser escalable, segura y fácil de usar para múltiples usuarios.

---

## 👥 Usuarios
- **Propietario 1** (Tú)
- **Propietario 2** (Tu socio)
- *(Expansión futura: empleados con permisos limitados)*

---

## 🏗️ Estructura de la Aplicación

### 📁 Carpetas Principales

```
lib/
├── core/                          # Funciones compartidas
│   ├── constants/                # Constantes de la app
│   └── utils/                    # Utilidades (formatos, etc)
│
├── data/                          # Capa de datos
│   ├── models/                   # Modelos de datos (entidades)
│   │   ├── inventory_item.dart  # Material/insumo
│   │   ├── expense.dart         # Gasto
│   │   ├── sale.dart            # Venta realizada
│   │   ├── order.dart           # Encargo/pedido pendiente
│   │   └── financial_summary.dart # Resumen financiero
│   ├── services/                # Servicios (BD, API, etc)
│   └── repositories/            # Repositorios (lógica de datos)
│
├── features/                      # Módulos de la app
│   ├── inventory/               # 📦 Gestión de Inventario
│   │   ├── screens/            # Pantallas
│   │   └── widgets/            # Componentes visuales
│   ├── expenses/                # 💸 Gestión de Gastos
│   │   ├── screens/
│   │   └── widgets/
│   ├── sales/                   # 🧴 Perfumes Vendidos
│   │   ├── screens/
│   │   └── widgets/
│   ├── orders/                  # 📋 Perfumes Encargados
│   │   ├── screens/
│   │   └── widgets/
│   ├── finance/                 # 💰 Panel Financiero
│   │   ├── screens/
│   │   └── widgets/
│   └── reports/                 # 📊 Reportes y Gráficas
│       ├── screens/
│       └── widgets/
│
└── main.dart                      # Punto de entrada
```

---

## 📊 Modelo de Datos - Relaciones

### 1️⃣ **INVENTARIO_ITEM** (Materiales e Insumos)
```dart
{
  id: String (único)
  name: String (ej: "Esencia Rosa Premium")
  quantity: double (5000 ml)
  unit: String ("ml", "gr", "pote", "unidad")
  costPerUnit: double (0.50 por ml)
  purchaseDate: DateTime
  provider: String? (proveedor)
  minimumThreshold: double? (alerta si baja de esto)
  category: String ("material", "envase", "componente")
  notes: String? (observaciones)
  createdAt: DateTime
  updatedAt: DateTime
}

CÁLCULOS:
- totalCost = quantity × costPerUnit
- isLowStock = quantity < minimumThreshold
```

**Propósito**: Rastrear TODO lo que está disponible. Base para calcular costos.

---

### 2️⃣ **EXPENSE** (Gastos del Negocio)
```dart
{
  id: String
  expenseType: String ("recarga", "pasaje", "prueba", "otro")
  amount: double (50.00)
  date: DateTime
  description: String? ("Pasaje a proveedor")
  paymentMethod: String? ("efectivo", "tarjeta", "transferencia")
  receipt: String? (ruta a imagen del comprobante)
  category: String (para agrupar)
  relatedItemId: String? (vinculado a inventario si aplica)
  createdAt: DateTime
  updatedAt: DateTime
}

TIPOS DE GASTOS:
- Recargas de materiales
- Pasajes (distribución)
- Pruebas y experimentos
- Otros gastos operacionales
```

---

### 3️⃣ **SALE** (Perfumes Vendidos) ✅
```dart
{
  id: String
  perfumeName: String ("Parfum Midnight")
  quantity: double (3 unidades)
  salePrice: double (500.00 por unidad)
  totalPrice: double (1500.00)
  clientName: String? (nombre del cliente)
  saleDate: DateTime
  isPaid: bool (true/false)
  paymentMethod: String? ("efectivo", "tarjeta")
  notes: String?
  createdAt: DateTime
  updatedAt: DateTime
}

ANÁLISIS:
- Si isPaid = false → va a "pendiente por cobrar"
- profit inicial = totalPrice (se refinará con costo de producción)
```

---

### 4️⃣ **ORDER** (Perfumes Encargados - Pedidos Pendientes)
```dart
{
  id: String
  perfumeName: String
  quantity: double
  agreedPrice: double
  clientName: String? (cliente)
  orderDate: DateTime
  expectedDeliveryDate: DateTime?
  status: String ("pendiente", "en_proceso", "entregado", "cancelado")
  notes: String?
  createdAt: DateTime
  updatedAt: DateTime
}

ESTADOS:
- pendiente: Aceptado pero no entregado
- en_proceso: En fabricación
- entregado: Completado
- cancelado: Rechazado

ANÁLISIS:
- totalPrice = quantity × agreedPrice
- dinero_esperado = SUM(totalPrice) donde status != "entregado"
```

---

### 5️⃣ **FINANCIAL_SUMMARY** (Corazón Financiero) 💰
```dart
{
  dateGenerated: DateTime
  
  // 📌 INVERSIÓN
  totalInventoryCost: double (sum de todos los materiales)
  
  // 📌 VENTAS
  totalSalesRevenue: double (todas las ventas)
  totalPaidSales: double (lo que ya cobramos)
  totalPendingSales: double (pendiente por cobrar)
  
  // 📌 GASTOS
  totalExpenses: double
  expensesByType: Map<String, double> (desglose)
  
  // 📌 ÓRDENES
  totalPendingOrders: double (dinero esperado)
  pendingOrdersCount: int
  
  // 📌 GANANCIAS
  grossProfit: double (ingresos - gastos)
  estimatedProfit: double (+ órdenes pendientes)
  
  // 📌 DEUDA
  totalClientDebts: double (total que nos deben)
  debtsByClient: Map<String, double> (quién debe qué)
}
```

---

## 🔄 Flujo de Datos

```
COMPRA → INVENTARIO → VENTA → GANANCIA
            ↓            ↓
        GASTOS → FINANZAS ← ÓRDENES
```

### Ejemplo Real:
1. Compras 5000ml de esencia a $0.50/ml → **INVENTARIO** (+$2500)
2. Gastas $100 en envases → **GASTOS** (-$100)
3. Vendes 10 perfumes a $500c/u → **SALES** (+$5000)
4. Cliente no paga 3 → **Pendiente por cobrar** ($1500)
5. Tienes 2 encargos sin entregar → **ÓRDENES** (+$1000 esperado)

**RESUMEN FINANCIERO:**
- Invertido: $2500
- Gastos: $100
- Ingresos: $5000
- Pendiente: $1500
- Esperado: +$1000
- **GANANCIA BRUTA: $5000 - $100 = $4900**
- **GANANCIA REAL (si cobran): $5000 - $100 = $4900**

---

## 📱 Pantallas Principales

### 1. **HOME** (Dashboard)
- Resumen financiero rápido
- Gráfico de ingresos vs gastos
- Alertas de stock bajo
- Órdenes pendientes

### 2. **INVENTARIO**
- Lista de materiales
- Agregar/editar material
- Búsqueda y filtros
- Alertas de stock mínimo

### 3. **VENTAS**
- Registrar nueva venta
- Historial de ventas
- Pendientes por cobrar
- Filtrar por cliente/fecha

### 4. **GASTOS**
- Registrar gasto
- Historial de gastos
- Filtrar por tipo
- Comprobantes

### 5. **ÓRDENES**
- Lista de encargos
- Crear nuevo encargo
- Cambiar estado
- Historial

### 6. **FINANZAS** (Corazón)
- KPIs principales
- Gráficos de tendencias
- Desglose de gastos
- Deudas por cliente

### 7. **REPORTES**
- Resumen mensual
- Exportar datos
- Gráficos históricos
- Comparativas

---

## 🔐 Consideraciones Futuras

### Seguridad
- [ ] Login para múltiples usuarios
- [ ] Permisos por rol
- [ ] Auditoría de cambios

### Almacenamiento
- [ ] Firebase/Firestore para sincronización
- [ ] SQLite para datos locales
- [ ] Exportar a Excel/PDF

### Análisis
- [ ] Predicción de stock
- [ ] Análisis de rentabilidad por producto
- [ ] Comparativa mes a mes

---

## 🚀 Próximos Pasos

1. ✅ Crear modelo de datos (YA HECHO)
2. ⏳ Implementar servicios de base de datos
3. ⏳ Crear pantallas UI
4. ⏳ Integrar lógica de negocios
5. ⏳ Testing y validaciones
6. ⏳ Deployment

---

## 📞 Notas para el Socio

Esta estructura está diseñada para:
- **Escalabilidad**: Fácil agregar usuarios, módulos, etc
- **Claridad**: Cada cosa en su lugar
- **Mantenibilidad**: Fácil encontrar y editar código
- **Profesionalismo**: Código listo para producción

**La app es tuya. Tu socio la puede usar sin costo. Ambos pueden acceder a toda la información.**
