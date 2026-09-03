# Bovara

App de gestion ganadera para Android. Controla tu hato desde el telefono: ganado, salud, reproduccion, produccion lechera, finanzas, lotes y mas. 100% offline, sin servidores, sin cuentas.

## Modulos

- **Ganado** — Registro de animales, fotos, arbol genealogico, pesajes, salidas (venta/muerte)
- **Salud** — Vacunas, desparasitaciones, tratamientos. Individual y en lote. Catalogo de medicamentos
- **Reproduccion** — Celos, montas, inseminaciones, partos. Indicadores: tasa de concepcion, dias abiertos, intervalo entre partos
- **Produccion** — Ordenas diarias, ciclos de lactancia, dashboard con graficas y ranking de productoras
- **Finanzas** — Ingresos y gastos por categoria, balance, graficas mensuales
- **Lotes y Potreros** — Agrupacion de animales, croquis visual del rancho
- **Bitacora** — Notas manuales + registro automatico de eventos
- **Calendario** — Vista mensual con eventos de salud, reproduccion y salidas
- **Comparador** — Hasta 3 animales lado a lado con graficas
- **Reportes PDF** — Inventario, hato general, trazabilidad SINIIGA, ficha individual
- **Respaldo** — Exportar/importar hato completo en formato `.bovara`

## Stack

- **Flutter** (Dart 3.9+)
- **Riverpod 2.x** — Estado
- **GoRouter 13.x** — Navegacion
- **Drift + SQLCipher** — Base de datos local con cifrado AES-256
- **fl_chart** — Graficas
- **pdf + printing** — Generacion de reportes

## Comandos

```bash
# Instalar dependencias
flutter pub get

# Correr la app
flutter run

# Regenerar codigo Drift (despues de cambiar tablas)
dart run build_runner build --delete-conflicting-outputs

# Tests (333 pruebas)
flutter test

# Build release para Google Play
flutter build appbundle --release
```

## Firma de release

Crear `android/key.properties` (no se commitea):

```properties
storePassword=TU_PASSWORD
keyPassword=TU_PASSWORD
keyAlias=bovara
storeFile=bovara-release.jks
```

## Estructura

```
lib/
├── core/           # Database, navegacion, servicios, tema
└── features/       # Un directorio por modulo
    ├── ganado/     # Cada feature tiene:
    │   ├── data/           # DAOs, repositorios, tablas
    │   ├── domain/         # Logica de negocio
    │   └── presentation/   # Providers, pantallas, widgets
    ├── salud/
    ├── reproduccion/
    ├── produccion/
    ├── finanzas/
    ├── lotes/
    ├── bitacora/
    ├── calendario/
    ├── comparador/
    ├── home/
    └── settings/
```
