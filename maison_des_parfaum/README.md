# 🧴 MAISON DES PARFUMS - Sistema de Gestión Integral

> Aplicación profesional para gestionar **inventario, ventas, gastos y finanzas** de un negocio de perfumes en tiempo real.

---

## 📱 ¿Qué es?

Una app completa para controlar todos los aspectos financieros y operacionales de tu negocio de perfumes:

- **📦 Inventario**: Qué materiales tienes, cuánto cuesta cada uno
- **💸 Gastos**: Recargas, pasajes, pruebas y otros costos
- **🧴 Ventas**: Registro de perfumes vendidos y pagos
- **📋 Encargos**: Pedidos pendientes de clientes
- **💰 Finanzas**: Resumen completo de ganancias/pérdidas
- **📊 Reportes**: Análisis históricos y exportación de datos

---

## 🚀 Quick Start

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Ejecutar la app
```bash
flutter run
```

### 3. Navegar
- 7 pestañas en la parte inferior
- Swipe o toca para cambiar de módulo
- Pull-to-refresh para actualizar

---

## 📚 Documentación

| Documento | Propósito |
|-----------|----------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Estructura técnica detallada + modelos de datos |
| [EXECUTIVE_SUMMARY.md](EXECUTIVE_SUMMARY.md) | Resumen ejecutivo para compartir con socio |
| [FOLDER_GUIDE.md](FOLDER_GUIDE.md) | Guía completa de carpetas |
| [RUN_APP.md](RUN_APP.md) | Cómo ejecutar localmente |
| [PROGRESS.md](PROGRESS.md) | Estado actual del desarrollo |

---

## 🎯 Funcionalidades

### ✅ Implementadas
- Sistema de navegación completo (7 módulos)
- Home/Dashboard con KPIs
- Pantallas base para todos los módulos
- Base de datos SQLite
- 5 repositorios funcionales
- Modelo de datos sólido

### ⏳ Próximas
- Formularios para agregar/editar items
- Conexión UI ↔ BD
- Gráficos en Finanzas y Reportes
- Exportar a Excel/PDF
- Estado management con Provider

---

## 🏗️ Estructura

```
lib/
├── core/              ← Tema, constantes, navegación
├── data/              ← Modelos, BD, repositorios
└── features/          ← 7 módulos (Home, Inventario, Ventas, etc)
```

**Ver [FOLDER_GUIDE.md](FOLDER_GUIDE.md) para detalles completos.**

---

## 💾 Modelos de Datos

1. **InventoryItem** - Materiales e insumos
2. **Expense** - Gastos del negocio
3. **Sale** - Perfumes vendidos
4. **Order** - Encargos pendientes
5. **FinancialSummary** - Resumen financiero

**Ver [ARCHITECTURE.md](ARCHITECTURE.md) para relaciones detalladas.**

---

## 🛠️ Requisitos Técnicos

- Flutter 3.0+
- Dart 3.0+
- Android SDK / Xcode
- SQLite (incluido en Flutter)

**Ver [RUN_APP.md](RUN_APP.md) para instrucciones detalladas.**

---

## 👥 Usuarios

- ✅ Tú (propietario)
- ✅ Tu socio (acceso compartido)
- ⏳ Empleados (con permisos limitados - próxima fase)

---

## 📊 Dashboard Principal

El Home muestra:
- 4 KPIs financieros (Invertido, Gastos, Ingresos, Ganancia)
- 3 KPIs de pagos (Pagado, Pendiente, Deudas)
- 6 botones de acciones rápidas
- Alertas de stock bajo
- Órdenes pendientes

---

## 🔐 Seguridad y Datos

- ✅ Datos guardados localmente en SQLite
- ✅ Pronto: Sincronización en la nube (opcional)
- ✅ Pronto: Login y permisos de usuario

---

## 📝 Ejemplo de Uso

```dart
// Agregar material
final item = InventoryItem(
  name: "Esencia Rosa",
  quantity: 5000,
  unit: "ml",
  costPerUnit: 0.50,
  // ...
);
await inventoryRepo.createItem(item);

// Registrar venta
final sale = Sale(
  perfumeName: "Parfum Midnight",
  quantity: 3,
  salePrice: 500,
  totalPrice: 1500,
  // ...
);
await salesRepo.createSale(sale);

// Obtener resumen financiero
final summary = await financeRepo.getFinancialSummary();
print("Ganancia: \${summary.grossProfit}");
```

---

## 🐛 Troubleshooting

### Error: "No devices found"
```bash
emulator -avd <nombre> # Iniciar emulador
adb devices            # Listar dispositivos
```

### Error de compilación
```bash
flutter clean
flutter pub get
flutter run --verbose
```

**Ver [RUN_APP.md](RUN_APP.md) para más soluciones.**

---

## 🤝 Contribuciones

Este proyecto está diseñado para ser extensible. Próximas fases:
1. Gráficos y análisis
2. Login y autenticación
3. Sincronización en la nube
4. Integración con POS

---

## 📞 Soporte

Documentación completa disponible en los archivos `.md`:
- Técnica: ARCHITECTURE.md
- Uso: EXECUTIVE_SUMMARY.md
- Desarrollo: FOLDER_GUIDE.md, PROGRESS.md

---

## 📄 Licencia

Privado - Uso exclusivo para MAISON DES PARFUMS

---

## ✨ Estado Actual

**v1.0.0** - MVP Completo
- ✅ UI profesional
- ✅ Base de datos SQLite
- ✅ Repositorios funcionales
- ✅ Estructura escalable
- ⏳ Formularios (próximas semanas)
- ⏳ Gráficos (próximas semanas)

---

Hecho con ❤️ para un negocio real. **¡Listo para el éxito!** 🚀 