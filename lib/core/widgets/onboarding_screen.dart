import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/permission_service.dart';

const _kOnboardingKey = 'onboarding_completed';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  const OnboardingScreen({super.key, required this.onCompleted});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  static const _pages = [
    _PageData(
      isAssetIcon: true,
      iconData: null,
      titulo: 'Bienvenido a Bovara',
      descripcion:
          'Tu rancho en la palma de tu mano. Gestiona todo tu ganado de forma simple y rápida.',
    ),
    _PageData(
      isAssetIcon: false,
      iconData: Icons.edit_note,
      titulo: 'Registra tu ganado',
      descripcion:
          'Lleva el control de cada animal — nombre, arete, peso, fotos y genealogía en un solo lugar.',
    ),
    _PageData(
      isAssetIcon: false,
      iconData: Icons.vaccines,
      titulo: 'Control sanitario',
      descripcion:
          'Registra vacunas y tratamientos. Recibe recordatorios para no perder ninguna aplicación.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
    // Momento ideal: el usuario acaba de ver que la app tiene alertas.
    if (mounted) {
      await PermissionService.solicitarNotificaciones(context);
    }
    widget.onCompleted();
  }

  void _siguiente() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _completar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      body: DecoratedBox(
        // Fondo único — no se mueve al deslizar páginas
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A3A1A),
              AppColors.accentDark,
              AppColors.accent,
              AppColors.accentDark,
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // PageView con transición fade + scale
              PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double scale = 1.0;
                      double opacity = 1.0;
                      if (_pageController.position.haveDimensions) {
                        final diff = (_pageController.page! - index).abs();
                        scale = (1 - diff * 0.3).clamp(0.7, 1.0);
                        opacity = (1 - diff).clamp(0.5, 1.0);
                      }
                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: child,
                        ),
                      );
                    },
                    child: _OnboardingPageWidget(data: _pages[index]),
                  );
                },
              ),

              // Botón "Omitir"
              if (!isLastPage)
                Positioned(
                  top: 8,
                  right: 16,
                  child: TextButton(
                    onPressed: _completar,
                    child: Text(
                      'Omitir',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

              // Barra inferior: dots + botón
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    // Dots indicadores
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.white
                                .withValues(alpha: active ? 1.0 : 0.3),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.s32),
                    // Botón con degradado
                    Container(
                      width: double.infinity,
                      height: 56,
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF388E3C), AppColors.accentDark],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentDark.withValues(alpha: 0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          onTap: _siguiente,
                          child: Center(
                            child: Text(
                              isLastPage ? 'Comenzar' : 'Siguiente',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageData {
  final bool isAssetIcon;
  final IconData? iconData;
  final String titulo;
  final String descripcion;

  const _PageData({
    required this.isAssetIcon,
    required this.iconData,
    required this.titulo,
    required this.descripcion,
  });
}

class _OnboardingPageWidget extends StatelessWidget {
  final _PageData data;
  const _OnboardingPageWidget({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 148),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ícono con doble anillo
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.13),
                ),
                padding: const EdgeInsets.all(24),
                child: data.isAssetIcon
                    ? Image.asset('assets/icon/icon.png', fit: BoxFit.contain)
                    : Icon(data.iconData, size: 65, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 56),
          // Título
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              data.titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          // Descripción
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              data.descripcion,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.1,
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
