import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';

/// Turned off in widget tests so they start on the real screen.
final splashEnabledProvider = Provider<bool>((ref) => true);

/// Launch animation shown over the app while it starts: a gradient ring in
/// the logo colours draws itself around the logo, closes with a soft ripple,
/// the name fades in, then everything dissolves into the app underneath.
class AppSplash extends ConsumerStatefulWidget {
  const AppSplash({super.key, required this.child});
  final Widget child;

  static const duration = Duration(milliseconds: 2200);

  @override
  ConsumerState<AppSplash> createState() => _AppSplashState();
}

class _AppSplashState extends ConsumerState<AppSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppSplash.duration);
  late bool _visible = ref.read(splashEnabledProvider);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible && !_started) {
      _started = true;
      // Start once the logo is decoded (or after 400 ms at most), so the
      // first frames never show an empty ring.
      Future.any([precacheImage(const AssetImage(BrandLogo.asset), context), Future<void>.delayed(const Duration(milliseconds: 400))])
          .whenComplete(() {
        if (!mounted) return;
        _c.forward().whenComplete(() {
          if (mounted) setState(() => _visible = false);
        });
      });
    }
    // Respect "reduce motion": jump to the end of the animation quickly.
    if (_visible && MediaQuery.maybeDisableAnimationsOf(context) == true && _c.isAnimating) {
      _c.animateTo(1, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return widget.child;
    return Stack(fit: StackFit.expand, children: [
      widget.child,
      AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          // Last 18 %: fade the overlay out and zoom slightly towards the user.
          final out = Curves.easeInCubic.transform(_interval(t, 0.82, 1));
          return IgnorePointer(
            ignoring: t > 0.82,
            child: Opacity(
              opacity: 1 - out,
              child: Transform.scale(scale: 1 + 0.06 * out, child: _SplashView(t: t)),
            ),
          );
        },
      ),
    ]);
  }
}

double _interval(double t, double begin, double end) => ((t - begin) / (end - begin)).clamp(0.0, 1.0);

class _SplashView extends StatelessWidget {
  const _SplashView({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l = context.l10n;
    final logoIn = Curves.easeOutBack.transform(_interval(t, 0.0, 0.35));
    final textIn = Curves.easeOutCubic.transform(_interval(t, 0.45, 0.72));
    // Material gives the text the theme's default style (and Uyghur font).
    return Material(
      color: dark ? Colors.black : Brand.paper,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(
            dimension: 200,
            child: CustomPaint(
              painter: _RingPainter(t: t, dark: dark),
              child: Center(
                child: Opacity(
                  opacity: _interval(t, 0.0, 0.25),
                  child: Transform.scale(scale: 0.7 + 0.3 * logoIn, child: const BrandLogo(size: 104)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Opacity(
            opacity: textIn,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - textIn)),
              child: Column(children: [
                Text(
                  l.appTitle,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: dark ? const Color(0xFFA9D4FF) : Brand.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.appTagline,
                  style: TextStyle(fontSize: 13, color: (dark ? Colors.white : Brand.navy).withValues(alpha: 0.6)),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// The gradient ring: draws itself while spinning, closes into a full
/// circle, then sends out a soft ripple.
class _RingPainter extends CustomPainter {
  _RingPainter({required this.t, required this.dark});
  final double t;
  final bool dark;

  static const _colors = [Brand.aqua, Brand.sky, Brand.lime, Brand.aqua];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const stroke = 6.0;

    // Faint track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = (dark ? Colors.white : Brand.navy).withValues(alpha: 0.06),
    );

    // Arc grows from 0 to a full turn while the whole ring spins.
    final sweep = 2 * math.pi * Curves.easeInOutCubic.transform(_interval(t, 0.05, 0.6));
    final spin = 2 * math.pi * Curves.easeOutCubic.transform(_interval(t, 0.0, 0.75)) * 1.25 - math.pi / 2;
    if (sweep > 0.001) {
      final shader = SweepGradient(colors: _colors, transform: GradientRotation(spin)).createShader(rect);
      // Soft glow under the ring.
      canvas.drawArc(
        rect,
        spin,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke + 6
          ..strokeCap = StrokeCap.round
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
          ..color = Colors.white.withValues(alpha: 0.5),
      );
      canvas.drawArc(
        rect,
        spin,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..shader = shader,
      );
      // Bright head on the leading end while drawing.
      final headAlpha = 1 - _interval(t, 0.55, 0.65);
      if (headAlpha > 0) {
        final a = spin + sweep;
        final head = center + Offset(math.cos(a), math.sin(a)) * radius;
        canvas.drawCircle(head, stroke * 1.4, Paint()..color = Brand.lime.withValues(alpha: 0.35 * headAlpha));
        canvas.drawCircle(head, stroke * 0.55, Paint()..color = Colors.white.withValues(alpha: headAlpha));
      }
    }

    // Ripple once the ring is closed.
    final r = _interval(t, 0.58, 0.9);
    if (r > 0 && r < 1) {
      final eased = Curves.easeOutCubic.transform(r);
      canvas.drawCircle(
        center,
        radius + 34 * eased,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - eased) + 0.5
          ..color = Brand.aqua.withValues(alpha: 0.45 * (1 - eased)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.dark != dark;
}
