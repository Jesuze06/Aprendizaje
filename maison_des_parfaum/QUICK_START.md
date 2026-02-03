# ✅ INSTRUCCIONES PASO A PASO

## Para ejecutar la app en 5 minutos

---

## 📋 REQUISITOS PREVIOS

Asegúrate de tener:
- [ ] Flutter instalado
- [ ] Un dispositivo o emulador
- [ ] Git (opcional)

¿No tienes Flutter? → Descargalo aquí: https://flutter.dev/docs/get-started/install

---

## 🚀 PASOS PARA EJECUTAR

### Paso 1: Abre Terminal/PowerShell
```
Windows: Win + R → cmd
Mac: Cmd + Space → terminal
Linux: Ctrl + Alt + T
```

### Paso 2: Navega al proyecto
```bash
cd c:\Users\JESUS\Desktop\Aprendizaje\maison_des_parfaum
```

### Paso 3: Obtén las dependencias
```bash
flutter pub get
```

Espera a que termine (30-60 segundos)

### Paso 4: Verifica tu dispositivo
```bash
flutter devices
```

Deberías ver al menos un dispositivo listado.

Si no hay ninguno:
- Android: Inicia el emulador desde Android Studio
- iPhone: Abre Xcode
- USB: Conecta tu teléfono por USB

### Paso 5: Ejecuta la app
```bash
flutter run
```

Espera a que compile (1-3 minutos la primera vez)

### Paso 6: ¡Listo!
Deberías ver la app en tu dispositivo/emulador

---

## 📱 ¿QUÉ VES?

### Pantalla Home (Principal)
- 7 pestañas en la parte inferior
- Logo "MAISON DES PARFUMS" arriba
- Datos de ejemplo para ver cómo se vería
- Botones de acciones rápidas
- Alertas y órdenes pendientes

### Cómo navegar
- Toca una pestaña para ir a ese módulo
- O desliza hacia los lados
- Tira hacia arriba para refrescar

### Módulos disponibles
```
🏠 Home      - Dashboard
📦 Inventory - Materiales
🧴 Sales     - Ventas
💸 Expenses  - Gastos
📋 Orders    - Encargos
💰 Finance   - Finanzas
📊 Reports   - Reportes
```

---

## ⌨️ CONTROLES EN LA APP

Mientras ejecutas `flutter run`:

| Tecla | Acción |
|-------|--------|
| `r` | Hot reload (cambios sin perder estado) |
| `R` | Hot restart (reinicia todo) |
| `q` | Salir |

---

## ❌ SOLUCIÓN DE PROBLEMAS

### Error: "Device not found"
```bash
# Ver dispositivos disponibles
flutter devices

# Si Android:
# 1. Abre Android Studio
# 2. AVD Manager
# 3. Inicia un emulador

# Si iOS:
# 1. Abre Xcode
# 2. Crea un simulator
```

### Error: "flutter pub get failed"
```bash
# Intenta limpiar y reintentar
flutter clean
flutter pub get
```

### Error de compilación
```bash
# Análisis detallado
flutter run --verbose

# Si sigue fallando
flutter doctor
# Copia el output en un documento
```

### La app está lenta
- Es normal la primera ejecución
- Las siguientes son mucho más rápidas
- Hot reload funciona en segundos

---

## 📂 DESPUÉS DE EJECUTAR

### Explora la app
- Navega entre módulos
- Lee la Home
- Mira los componentes
- Prueba los botones

### Lee la documentación
1. [SUMMARY_FOR_YOU.md](SUMMARY_FOR_YOU.md) - Qué hicimos
2. [ARCHITECTURE.md](ARCHITECTURE.md) - Cómo está hecho
3. [EXECUTIVE_SUMMARY.md](EXECUTIVE_SUMMARY.md) - Para presentar

### Comparte con tu socio
- Muéstrale la app
- Lee juntos el EXECUTIVE_SUMMARY.md
- Recopila feedback

---

## 🎯 PRÓXIMOS PASOS

### Esta semana:
- [x] Ejecutar la app
- [ ] Explorar todas las pantallas
- [ ] Compartir con socio
- [ ] Recibir feedback

### Próximas 2-3 semanas:
- [ ] Agregar formularios
- [ ] Conectar con BD
- [ ] Poder guardar datos reales

### Mes siguiente:
- [ ] Gráficos
- [ ] Reportes
- [ ] Exportar datos

---

## 💡 TIPS

### Tip 1: Usa hot reload
- Cambias código
- Presionas `r`
- Ves los cambios al instante
- Rápido y fácil

### Tip 2: Mira los logs
```bash
flutter logs
```
Así ves qué está pasando si hay errores

### Tip 3: Lee mientras compila
La primera compilación tarda:
- Mientras esperas, lee [ARCHITECTURE.md](ARCHITECTURE.md)
- Aprenderás qué estás ejecutando
- Las siguientes veces es mucho más rápido

### Tip 4: Guarda la terminal
Si cierras la terminal, la app se detiene
- Mantén la terminal abierta mientras desarrollas
- O ejecuta con `&` para dejarla en background

---

## 🆘 NECESITO AYUDA

### Si algo no funciona:

1. **Lee [RUN_APP.md](RUN_APP.md)**
   - Tiene soluciones detalladas

2. **Ejecuta flutter doctor**
   ```bash
   flutter doctor
   ```
   Copia el output y revísalo

3. **Intenta estos comandos**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

4. **Si sigue fallando**
   - Verifica que Flutter esté instalado: `flutter --version`
   - Verifica Dart: `dart --version`
   - Actualiza: `flutter upgrade`

---

## ✨ ¡LISTO!

Si llegaste aquí:
- ✅ Ejecutaste la app
- ✅ Ves todas las pantallas
- ✅ La estructura funciona

Ahora:
1. Lee [SUMMARY_FOR_YOU.md](SUMMARY_FOR_YOU.md)
2. Planifica la Fase 2
3. ¡Sigue adelante!

---

## 📞 RESUMEN

| Paso | Comando | Tiempo |
|------|---------|--------|
| 1 | cd proyecto | 30 seg |
| 2 | flutter pub get | 1 min |
| 3 | flutter devices | 10 seg |
| 4 | flutter run | 2-3 min |
| **Total** | | **5-6 min** |

---

## 🎉 ENHORABUENA

¡Tienes tu app ejecutándose!

Ahora:
- Explora
- Aprende
- Crea

**¡El viaje apenas comienza!** 🚀

---

Creado: Diciembre 18, 2024
