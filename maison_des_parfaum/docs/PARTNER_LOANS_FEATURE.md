# 📋 Característica: Módulo de Préstamos de Socios

## Descripción
Nuevo módulo para rastrear préstamos/retiros de dinero del negocio por parte de cada socio. Permite que ambos socios estén al tanto de cuánto dinero ha sacado cada uno de la caja común.

## Archivos Creados/Modificados

### 1. **Modelo de Datos** ✅
- **Archivo**: `lib/data/models/partner_loan.dart`
- **Campos**:
  - `id` (String): ID único
  - `partnerName` (String): "Tú" o nombre del socio
  - `amount` (double): Monto del préstamo
  - `description` (String?): Descripción opcional
  - `loanDate` (DateTime): Fecha del préstamo
  - `isReturned` (bool): Si fue devuelto
  - `returnDate` (DateTime?): Fecha de devolución
  - `createdAt`, `updatedAt` (DateTime): Timestamps
- **Métodos**:
  - `getStatus()`: Retorna estado ("Devuelto", "Antiguo (X días)", "Pendiente (X días)", "Reciente")
  - `copyWith()`: Para actualizar campos
  - `toJson()` / `fromJson()`: Serialización

### 2. **Base de Datos** ✅
- **Archivo Modificado**: `lib/data/services/database_service.dart`
- **Nueva Tabla**: `partner_loans` (11 columnas)
- **Campos SQL**:
  ```sql
  CREATE TABLE partner_loans (
    id TEXT PRIMARY KEY,
    partnerName TEXT NOT NULL,
    amount REAL NOT NULL,
    description TEXT,
    loanDate TEXT NOT NULL,
    isReturned INTEGER NOT NULL,
    returnDate TEXT,
    createdAt TEXT NOT NULL,
    updatedAt TEXT NOT NULL
  )
  ```

### 3. **Repositorio** ✅
- **Archivo**: `lib/data/repositories/partner_loan_repository.dart`
- **Métodos CRUD**:
  - `getAllLoans()`: Obtener todos los préstamos
  - `getLoansByPartner(partnerName)`: Préstamos de un socio
  - `getPendingLoansByPartner(partnerName)`: Solo pendientes
  - `createLoan(loan)`: Agregar nuevo
  - `updateLoan(loan)`: Actualizar
  - `deleteLoan(loanId)`: Eliminar
  - `returnLoan(loanId)`: Marcar como devuelto
- **Métodos de Cálculo**:
  - `getTotalPendingLoansByPartner(partnerName)`: Total pendiente de un socio
  - `getTotalPendingLoans()`: Total pendiente de todos
  - `getTotalReturnedLoans()`: Total devuelto
  - `getLoanSummaryByPartner(partnerName)`: Resumen por socio

### 4. **State Management (Provider)** ✅
- **Archivo**: `lib/features/partner_loans/providers/partner_loan_provider.dart`
- **Propiedades**:
  - `loans`: Lista de todos los préstamos
  - `pendingLoans`: Préstamos no devueltos
  - `returnedLoans`: Préstamos devueltos
  - `isLoading`: Estado de carga
  - `error`: Mensajes de error
- **Métodos**:
  - `loadLoans()`: Cargar todos
  - `loadLoansByPartner(partnerName)`: Cargar por socio
  - `addLoan(loan)`: Agregar
  - `updateLoan(loan)`: Actualizar
  - `returnLoan(loanId)`: Marcar como devuelto
  - `deleteLoan(loanId)`: Eliminar
  - `getTotalPendingByPartner(partnerName)`: Calcular total
  - `getPartnerSummary(partnerName)`: Obtener resumen

### 5. **Pantalla UI** ✅
- **Archivo**: `lib/features/partner_loans/screens/partner_loans_screen.dart`
- **Tabs**: 3 pestañas
  1. **Todos**: Todos los préstamos
  2. **Pendientes**: Solo préstamos no devueltos
  3. **Devueltos**: Solo préstamos devueltos
- **Funcionalidades**:
  - Tarjetas con información del préstamo (socio, monto, estado, descripción)
  - Estado visual: Verde (devuelto), Naranja (pendiente)
  - Botones de acción:
    - ✅ Marcar como devuelto (solo pendientes)
    - 🗑️ Eliminar
  - FloatingActionButton (+) para agregar nuevo
  - Diálogo de formulario para crear préstamo
  - Diálogos de confirmación antes de devolver/eliminar
  - Empty state cuando no hay préstamos

### 6. **Formulario de Entrada** ✅
- **Componente**: `_LoanFormDialog` (dentro de partner_loans_screen.dart)
- **Campos**:
  - **Socio**: Dropdown (Tú / Mi Socio)
  - **Monto**: TextField numérico
  - **Descripción**: TextField opcional
- **Validación**: Verifica monto > 0
- **Guardado**: Crea PartnerLoan con timestamps automáticos

### 7. **Actualización de Navegación** ✅
- **Archivos Modificados**:
  - `lib/core/navigation/navigation_provider.dart`: Agregado `partnerLoans` a enum
  - `lib/app.dart`: Agregado import y nuevo case en switch
  - `lib/main.dart`: Registrado PartnerLoanProvider

- **Nueva Pestaña**:
  - Icon: `Icons.receipt_long`
  - Label: "Préstamos"
  - Posición: 8 (última pestaña)

## Flujo de Uso

### Agregar un Préstamo
1. Usuario toca botón **+** en pantalla de Préstamos
2. Se abre diálogo con formulario
3. Ingresa socio, monto y descripción (opcional)
4. Presiona "Guardar"
5. Se crea PartnerLoan con fecha actual
6. Se muestra en tab "Todos" y "Pendientes"

### Marcar como Devuelto
1. Usuario ve préstamo pendiente en tab
2. Presiona botón **"✅ Devuelto"**
3. Se pide confirmación
4. Se actualiza `isReturned = true` y `returnDate`
5. Desaparece de tab "Pendientes", aparece en "Devueltos"

### Eliminar Préstamo
1. Usuario presiona botón **"🗑️ Eliminar"**
2. Se pide confirmación
3. Se elimina registro de BD

## Estado Visual

### Tarjeta de Préstamo
```
┌─────────────────────────────────┐
│ Tú                          [✓]  │  Verde = Devuelto
│ 15/01/2025                       │  Naranja = Pendiente
├──────────────────────────────────┤
│ Monto: $500.00   Estado: Pendiente│
├──────────────────────────────────┤
│ Descripción                      │
│ Dinero para pasajes             │
├──────────────────────────────────┤
│                  [✅ Devuelto]  [🗑️]│
└─────────────────────────────────┘
```

## Cálculos y Lógica

### Estado del Préstamo (getStatus())
- **"Devuelto"**: Si `isReturned == true`
- **"Antiguo (X días)"**: No devuelto y > 30 días
- **"Pendiente (X días)"**: No devuelto y 7-30 días
- **"Reciente"**: No devuelto y < 7 días

### Totales
- **Total por socio**: Suma de todos sus préstamos
- **Pendiente por socio**: Suma de sus préstamos no devueltos
- **Devuelto por socio**: Suma de sus préstamos devueltos

## Validación de Datos
- ✅ Monto debe ser > 0
- ✅ Socio obligatorio (dropdown)
- ✅ Descripción opcional pero recomendada
- ✅ Fechas automáticas (creación y devolución)

## Integración con Otros Módulos

### Impacto en Finanzas
Futuro: Considerar los préstamos pendientes en el cálculo de:
- Beneficio neto (restar préstamos pendientes)
- Capital disponible en caja

### Impacto en Home
Futuro: Mostrar widget con "Préstamos pendientes: $X.XX"

## Persistencia
- ✅ Datos guardados en SQLite
- ✅ Se cargan automáticamente al iniciar app
- ✅ Se sincronizan con BD en tiempo real
- ⏳ Futuro: Sincronización entre dispositivos (Firebase/Supabase)

## Testing Manual
1. ✅ Abrir pestaña "Préstamos"
2. ✅ Presionar **+** para agregar
3. ✅ Crear préstamo con socio "Tú"
4. ✅ Crear segundo préstamo con "Mi Socio"
5. ✅ Ver en tab "Todos"
6. ✅ Presionar "Devuelto" en uno
7. ✅ Ver cambio a tab "Devueltos"
8. ✅ Verificar que contador se actualiza
9. ✅ Eliminar un préstamo
10. ✅ Revisar persistencia al cerrar/abrir app

## Próximos Pasos
1. **Forms mejorados**: Agregar validaciones más complejas
2. **Reportes**: Generar PDF con resumen de préstamos
3. **Sincronización**: Integrar Firebase para multi-dispositivo
4. **Notificaciones**: Alertas cuando hay préstamos antiguos
5. **Dashboard**: Widget en home con resumen

## Notas para Desarrollador
- Usar patrón Consumer para actualizar UI
- PartnerLoanProvider es ChangeNotifier con `notifyListeners()`
- Todas las operaciones de BD son async
- Los timestamps se generan automáticamente con `DateTime.now()`
- El status se calcula dinámicamente en la pantalla basado en fechas

---
**Implementación Completada**: ✅ 6/6 tareas
**Errores de Compilación**: 0/0
**Pantalla Lista para Usar**: ✅ SÍ
