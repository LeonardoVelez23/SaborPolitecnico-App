import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/shared/widgets/saborhub_logo.dart';

/// Pantalla de inicio: continúa el splash nativo (mismo fondo y mismo símbolo
/// de 115 dp en el centro) y hace aparecer el nombre. Al pasar al login, el
/// símbolo vuela a su lugar (`Hero`).
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  /// Lado del símbolo; igual al del splash nativo (`pubspec.yaml`).
  static const double symbolSize = 115;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _name = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con "reducir movimiento" el nombre aparece sin animación.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bgPrimary,
      body: Semantics(
        label: context.l10n.appTitle,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              const Center(
                child: SaborHubLogo(
                  symbolSize: SplashView.symbolSize,
                  showName: false,
                  heroTag: SaborHubLogo.symbolHeroTag,
                ),
              ),
              // El nombre va debajo sin mover el símbolo del centro.
              Positioned(
                left: 24,
                right: 24,
                top: constraints.maxHeight / 2 + SplashView.symbolSize / 2 + 8,
                child: ExcludeSemantics(
                  child: FadeTransition(
                    opacity: _name,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(_name),
                      child: const SaborHubName(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
