# 📋 GUÍA DE TESTING - MAISON DES PARFUMS

## ✅ ESTADO ACTUAL DEL SISTEMA

### 1. **INVENTARIO** ✅
- ✅ Crear/Editar/Eliminar items
- ✅ Items con cantidad 0 mostrados en sección "INVENTARIO AGOTADO"
- ✅ Items agotados NO aparecen en el dropdown del formulario de ventas
- ✅ Historial de movimientos registrando compras/ventas/ajustes
- ✅ Base de datos persistiendo correctamente

### 2. **VENTAS** ✅
- ✅ Crear ventas con deducción automática de inventario
- ✅ Vincular venta a item de inventario
- ✅ Registrar cantidad utilizada
- ✅ Guardar datos igual que inventario (SQLite)
- ✅ Esquema de BD actualizado con `inventoryItemId` y `inventoryQuantityUsed`

### 3. **FINANZAS** ✅
- ✅ Dashboard cargando datos
- ✅ Repositorio calculando ingresos, gastos, ganancia neta
- ✅ Provider alimentando pantalla con FinancialSummary
- ✅ Métodos para filtrar ventas pagadas vs pendientes

### 4. **INTEGRACIÓN COMPLETA** 🔄
- ✅ Venta deduce inventario automáticamente
- ✅ Movimiento se registra en historial
- ✅ Datos persisten a BD
- ⏳ **A VERIFICAR**: Financial dashboard muestra ventas correctas

---

## 🧪 PLAN DE TESTING

### **TEST 1: VERIFICAR ESTADO INICIAL DEL INVENTARIO**

**Pasos:**
1. Abre la app
2. Ve a **Inventario**
3. Verifica que ves items con cantidades

**Esperado:**
- Items con cantidad > 0 en la sección superior
- Si hay items con cantidad = 0, aparecen en sección "INVENTARIO AGOTADO" (gris, tachado)
- Puedes eliminar items agotados si lo deseas

---

### **TEST 2: CREAR UNA VENTA**

**Pasos:**
1. Ve a **Ventas** → **Nuevo**
2. Rellena los datos:
   - **Cliente**: "Test Cliente"
   - **Producto**: Selecciona UN ITEM (nota que solo ves items con cantidad > 0)
   - **Cantidad**: Usa una cantidad MENOR a la disponible
   - **Precio**: Cualquier precio
   - **Pagado**: Marca como "Sí"
3. Presiona **Guardar**

**Esperado:**
- ✅ Venta se guarda sin errores
- ✅ Inventario del item se reduce (nuevo_cantidad = anterior - cantidad_vendida)
- ✅ No hay errores en la consola sobre columnas faltantes

**Si hay error:**
- Revisa los logs del dispositivo (si ves "table sales has no column" = base de datos no actualizada)
- Solución: `flutter clean && flutter pub get && flutter run`

---

### **TEST 3: VERIFICAR DEDUCCIÓN DE INVENTARIO**

**Pasos:**
1. Después de crear la venta en TEST 2
2. Ve a **Inventario**
3. Busca el item que vendiste

**Esperado:**
- Cantidad reducida: `cantidad_original - cantidad_vendida`
- Item sigue visible (si cantidad > 0)
- Si cantidad llegó a 0, se mueve a sección "INVENTARIO AGOTADO"

---

### **TEST 4: VERIFICAR MOVIMIENTOS REGISTRADOS**

**Pasos:**
1. Ve a **Inventario** → **Historial**
2. Ve a tab **"Movimientos"**
3. Filtra por "Venta"

**Esperado:**
- Ver la venta que creaste en TEST 2
- Mostrar: fecha, tipo (Venta - rojo), cantidad, cliente, item, referencia
- Datos correctos reflejando lo que vendiste

---

### **TEST 5: VERIFICAR DASHBOARD FINANCIERO**

**Pasos:**
1. Ve a **Finanzas**
2. Observa la sección "Ingresos Totales"

**Esperado:**
- Mostrar el monto de la venta creada en TEST 2
- Formato: `COP $XXX.XX`
- Si creaste múltiples ventas, ver suma total

**Datos que debe mostrar:**
- Ingresos Totales = Suma de todas las ventas
- Gastos Totales = Suma de costos de inventario usado
- Ganancia Neta = Ingresos - Gastos
- ROI = (Ganancia / Costo Total Inventario) * 100

---

### **TEST 6: VENDER MÚLTIPLES ITEMS**

**Pasos:**
1. Crea 3 ventas diferentes (items distintos o cantidades diferentes)
2. Ve a **Finanzas** y observa:
   - Ingresos Totales debe ser suma de las 3 ventas
   - ROI y ganancia se actualicen

**Esperado:**
- Cálculos correctos agregando múltiples ventas
- Histórico reflejando todas las transacciones

---

### **TEST 7: AGOTAR UN ITEM**

**Pasos:**
1. Ve a **Inventario**, nota un item con cantidad = 3
2. Ve a **Ventas** → **Nuevo**
3. Vende 3 unidades de ese item
4. Guarda la venta
5. Ve a **Inventario**

**Esperado:**
- Item desaparece de sección principal
- Item aparece en **"INVENTARIO AGOTADO"** (gris, tachado)
- Ya NO aparece en dropdown de ventas

**Verifica que NO puedas vender del item agotado:**
1. Ve a **Ventas** → **Nuevo**
2. Dropdown debe estar VACÍO o mostrar solo items con cantidad > 0

---

### **TEST 8: PAGADAS vs PENDIENTES**

**Pasos:**
1. Crea una venta con **Pagado = "Sí"**
2. Crea otra venta con **Pagado = "No"**
3. Ve a **Finanzas** → (busca si hay sección de Ingresos Pagados vs Pendientes)

**Esperado:**
- Dashboard distingue entre ventas pagadas y pendientes
- Muestra ingresos garantizados vs esperados

---

## 🐛 TROUBLESHOOTING

### **Error: "table sales has no column named inventoryItemId"**
- **Solución**: Ejecuta limpieza completa:
  ```bash
  flutter clean
  flutter pub get
  flutter run -d <device_id>
  ```
- Esto reconstruye la base de datos con el esquema correcto

### **Ventas no aparecen en Finanzas**
- Verifica que la venta esté marcada como Pagada (Sí)
- Revisa que el cliente no sea vacío
- En logs, busca excepciones de FinanceRepository

### **Inventario no se deduce al vender**
- Verifica que seleccionaste un item en el dropdown
- Revisa que la cantidad sea > 0
- En logs, busca "actualizar inventario"

### **Item agotado sigue visible en dropdown**
- Recarga la app (hot reload o restart)
- Verifica que la cantidad en BD sea exactamente 0 (no negativa)

---

## 📊 CHECKLIST FINAL

- [ ] TEST 1: Inventario muestra items correctamente
- [ ] TEST 2: Puedo crear una venta sin errores
- [ ] TEST 3: Inventario se deduce después de venta
- [ ] TEST 4: Movimientos registrados en historial
- [ ] TEST 5: Dashboard financiero muestra ingresos
- [ ] TEST 6: Múltiples ventas calculan correctamente
- [ ] TEST 7: Items agotados no aparecen en ventas
- [ ] TEST 8: Pagadas vs Pendientes se distinguen (si aplica)

---

## 🎯 ARQUITECTURA DE DATOS

### Flujo Completo de una Venta:

```
1. Usuario crea Venta
   ↓
2. sales_form_screen valida datos
   ↓
3. SalesRepository.addSale() guarda en BD
   ↓
4. InventoryProvider.updateItem() deduce cantidad
   ↓
5. InventoryMovementProvider.recordSale() registra movimiento
   ↓
6. InventoryUsageProvider.recordUsage() registra uso
   ↓
7. FinanceRepository.getFinancialSummary() lee ventas
   ↓
8. FinanceProvider.loadFinancialSummary() actualiza UI
```

### Bases de Datos (SQLite):
- `inventory_items` - Items del inventario
- `sales` - Ventas realizadas (con `inventoryItemId`, `inventoryQuantityUsed`)
- `inventory_movements` - Historial de movimientos
- `inventory_usage` - Tracking de uso por venta
- `expenses` - Gastos del negocio

---

## 📱 NOTAS TÉCNICAS

- **Framework**: Flutter 3.32.2
- **Estado**: Provider 6.x
- **BD**: SQLite via sqflite
- **Dispositivo**: Xiaomi 23100RN82L (Android)
- **Arquitectura**: Repository Pattern + Provider

---

**Última actualización**: Después de fix de esquema de BD
**Estado**: 🟢 SISTEMA INTEGRADO Y LISTO PARA TESTING
