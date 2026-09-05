import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:path_provider/path_provider.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'core/services/app_logger.dart';
import 'core/services/notification_service.dart';
import 'core/services/widget_service.dart';
import 'core/services/image_storage_service.dart';
import 'core/navigation/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/widgets/splash_screen.dart';
import 'core/widgets/onboarding_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const ProviderScope(child: BovaraApp()));

  // Inicializar notificaciones después del primer frame para no bloquear el startup.
  // tz.initializeTimeZones() carga ~600 zonas sincrónicamente — diferirlo evita
  // que retrase el primer frame visible.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NotificationService.initialize();
  });
}

class BovaraApp extends ConsumerStatefulWidget {
  const BovaraApp({super.key});

  @override
  ConsumerState<BovaraApp> createState() => _BovaraAppState();
}

class _BovaraAppState extends ConsumerState<BovaraApp> {
  bool _isReady = false;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _inicializarApp();
  }

  Future<void> _inicializarApp() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingCompleto = prefs.getBool('onboarding_completed') ?? false;

    if (mounted) {
      setState(() {
        _isReady = true;
        _showOnboarding = !onboardingCompleto;
      });
    }
    // El splash nativo se oculta cuando el home (u onboarding) ya está listo.
    FlutterNativeSplash.remove();
    // Actualizar widget de Android con stats actuales.
    _actualizarWidget().catchError(
      (e, st) => AppLogger.error(e, st, 'Main.actualizarWidget'),
    );
    // Corre en background: reparación de rutas + optimización de almacenamiento.
    _normalizarImagenes().catchError(
      (e, st) => AppLogger.error(e, st, 'Main.normalizarImagenes'),
    );
  }

  void _onOnboardingCompleted() {
    setState(() => _showOnboarding = false);
  }

  Future<void> _actualizarWidget() async {
    try {
      final db = ref.read(appDatabaseProvider);
      await WidgetService.updateWidgetData(db);
    } catch (e, st) {
      AppLogger.error(e, st, 'Main.actualizarWidget');
    }
  }

  Future<void> _normalizarImagenes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final db = ref.read(appDatabaseProvider);
      final marker = await _buildImageMaintenanceMarker();
      final lastMarker = prefs.getString('image_maintenance_marker');

      // Evita reprocesar si no cambió el directorio del contenedor.
      if (lastMarker == marker) return;

      await ImageStorageService().optimizeAndRepair(db);
      await prefs.setString('image_maintenance_marker', marker);
    } catch (e, st) {
      AppLogger.error(e, st, 'ImageMaintenance');
    }
  }

  Future<String> _buildImageMaintenanceMarker() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final platform = Platform.isIOS ? 'ios' : 'android';
    return '$platform|${docsDir.path}';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      );
    }

    if (_showOnboarding) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: OnboardingScreen(onCompleted: _onOnboardingCompleted),
      );
    }

    final routerConfig = ref.watch(appRouterProvider);

    // MODIFICACIÓN: Envolvemos MaterialApp.router con GestureDetector
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus
          ?.unfocus(), // Cierra teclado al tocar fuera
      child: MaterialApp.router(
        title: 'Bovara',
        debugShowCheckedModeBanner: false,
        routerConfig: routerConfig,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'MX'), Locale('es', 'ES')],
        locale: const Locale('es', 'MX'),
        theme: AppTheme.light,
      ),
    );
  }
}
