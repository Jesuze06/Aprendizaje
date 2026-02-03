# 🚀 Cómo Correr la App Localmente

## ✅ Requisitos Previos

- **Flutter SDK** instalado (versión 3.0+)
- **Android Studio** o **Xcode** (para iOS)
- **Emulador o dispositivo físico**

---

## 📱 Pasos para Ejecutar

### 1. Navegar al proyecto
```bash
cd c:\Users\JESUS\Desktop\Aprendizaje\maison_des_parfaum
```

### 2. Obtener dependencias
```bash
flutter pub get
```

### 3. Listar dispositivos disponibles
```bash
flutter devices
```

### 4. Ejecutar la app
```bash
# Modo debug (desarrollo)
flutter run

# O especificar dispositivo
flutter run -d emulator-5554

# Modo release (optimizado)
flutter run --release
```

---

## 🔍 Solución de Problemas

### Error: "No devices found"
```bash
# Iniciar emulador de Android
emulator -avd <nombre_del_emulador>

# O conectar dispositivo físico con USB
adb devices
```

### Error de dependencias
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Error de compilación
```bash
flutter clean
flutter run --verbose  # Para ver detalles del error
```

---

## 📂 Estructura de Archivos Clave

```
lib/
├── main.dart                    ← Punto de entrada (ya actualizado)
├── app.dart                     ← App principal + navegación
├── core/
│   ├── theme/app_theme.dart   ← Colores y tipografía
│   └── navigation/             ← Control de navegación
├── data/
│   └── models/                 ← Entidades (InventoryItem, Sale, etc)
└── features/
    ├── home/screens/           ← Home/Dashboard
    ├── inventory/screens/      ← Inventario
    ├── sales/screens/          ← Ventas
    ├── expenses/screens/       ← Gastos
    ├── orders/screens/         ← Órdenes
    ├── finance/screens/        ← Finanzas
    └── reports/screens/        ← Reportes
```

---

## 🎯 Lo que ves en pantalla

### Navegación
- 7 pestañas en la parte inferior
- Desliza entre módulos fácilmente

### Pantalla Home (Inicio)
- ✅ 4 KPIs principales (Invertido, Gastos, Ingresos, Ganancia)
- ✅ 3 KPIs de pagos (Pagado, Pendiente, Deudas)
- ✅ 6 botones de acciones rápidas
- ✅ Alertas de stock bajo
- ✅ Órdenes pendientes

### Otras Pantallas
- 📦 **Inventario**: Lista vacía (próximas: agregar, editar)
- 🧴 **Ventas**: Lista con tabs (Todas, Pendientes)
- 💸 **Gastos**: Lista de gastos
- 📋 **Órdenes**: Tabs por estado (Pendiente, En proceso, Entregado, Cancelado)
- 💰 **Finanzas**: Pantalla base (en construcción)
- 📊 **Reportes**: Tabs (Mensual, Gráficos, Exportar)

---

## 🛠️ Comandos Útiles

```bash
# Hot reload (cambios sin perder estado)
r

# Hot restart (reinicia la app)
R

# Ver logs
flutter logs

# Build APK (Android)
flutter build apk --release

# Build iOS app
flutter build ios --release
```

---

## 📝 Notas Importantes

1. **Datos de ejemplo**: El Home tiene datos hardcodeados (pronto vienen de BD)
2. **Pantallas placeholder**: Otras módulos están vacías (agregaremos contenido)
3. **Sin BD todavía**: Todo es local/temporal
4. **Sin login**: Acceso directo (se agregará después)

---

## ✨ Próximos Pasos

1. ✅ **UI completa** (YA HECHA)
2. ⏳ **Servicios de BD** (SQLite)
3. ⏳ **Formularios** (agregar/editar items)
4. ⏳ **Validaciones** (datos correctos)
5. ⏳ **Gráficos** (charts)
6. ⏳ **Exportar** (Excel/PDF)

---

## 💬 Problemas o Preguntas

Si algo no funciona:
1. Revisa los logs: `flutter logs`
2. Corre: `flutter doctor` (para diagnóstico)
3. Limpia el proyecto: `flutter clean`
4. Intenta de nuevo: `flutter pub get && flutter run`

¡A trabajar! 🚀
