import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import 'brand.dart';

/// Cold-start splash: the wheel rolls in from the left edge to the centre,
/// the name fades in below it, then the whole overlay fades out and
/// [onDone] fires. The blue matches the native launch screen. It sits above
/// the Navigator, so its own Material supplies the text style.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _wheelSize = 96.0;

  /// Outer edge of the painted rim (radius 18 + half the 3-unit stroke, of 40).
  static const _wheelRadius = _wheelSize * 19.5 / 40;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final _roll = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.55, curve: Curves.easeOutCubic),
  );
  late final _text = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 0.75, curve: Curves.easeOut),
  );
  late final _exit = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.85, 1, curve: Curves.easeIn),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Opacity(
        opacity: 1 - _exit.value,
        child: Material(
          color: AppColors.primary,
          child: LayoutBuilder(
            builder: (context, box) {
              // Starts just off the left edge; turns by distance / radius.
              final travel = box.maxWidth / 2 + _wheelSize / 2;
              final dx = -travel * (1 - _roll.value);
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.translate(
                      offset: Offset(dx, 0),
                      child: Transform.rotate(
                        angle: travel * _roll.value / _wheelRadius,
                        child: const SaarathiLogo(size: _wheelSize, color: AppColors.card),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Opacity(
                      opacity: _text.value,
                      child: Column(
                        children: [
                          Text(
                            l.appName,
                            style: theme.headlineMedium?.copyWith(
                              color: AppColors.card,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l.splashTagline,
                            textAlign: TextAlign.center,
                            style: theme.bodyLarge?.copyWith(color: AppColors.navyTab),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
