import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/haptics.dart';

/// A short confetti burst in the brand colours (stars, dots, crescents),
/// fired from [origin] (or the screen centre). Respects "reduce motion".
abstract final class Celebration {
  static void burst(BuildContext context, {GlobalKey? origin, String? message}) {
    Haptics.success();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (message != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));
    }
    if (overlay == null || reduceMotion) return;
    final size = MediaQuery.sizeOf(context);
    var center = Offset(size.width / 2, size.height / 2);
    final box = origin?.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) center = box.localToGlobal(box.size.center(Offset.zero));
    late OverlayEntry entry;
    entry = OverlayEntry(builder: (_) => _Burst(center: center, onDone: () => entry.remove()));
    overlay.insert(entry);
  }
}

class _Burst extends StatefulWidget {
  const _Burst({required this.center, required this.onDone});
  final Offset center;
  final VoidCallback onDone;

  @override
  State<_Burst> createState() => _BurstState();
}

class _Particle {
  _Particle(math.Random r, int i, int n)
      : angle = (2 * math.pi * i / n) + (r.nextDouble() - 0.5) * 0.5,
        distance = 50 + r.nextDouble() * 80,
        spin = (r.nextDouble() - 0.5) * 6,
        color = const [Brand.navy, Brand.aqua, Brand.lime, Brand.sky, Color(0xFFF2A600)][i % 5],
        shape = i % 3;
  final double angle, distance, spin;
  final Color color;
  final int shape; // 0 star, 1 dot, 2 crescent
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..forward().whenComplete(widget.onDone);
  late final List<_Particle> _particles = [
    for (var i = 0; i < 16; i++) _Particle(math.Random(), i, 16),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_c.value);
            return Stack(children: [
              for (final p in _particles)
                Positioned(
                  left: widget.center.dx + math.cos(p.angle) * p.distance * t - 8,
                  top: widget.center.dy + math.sin(p.angle) * p.distance * t - 30 * t + 60 * _c.value * _c.value - 8,
                  child: Opacity(
                    opacity: (1 - _c.value).clamp(0, 1),
                    child: Transform.rotate(
                      angle: p.spin * _c.value,
                      child: Icon(
                        switch (p.shape) { 0 => Icons.star_rounded, 1 => Icons.circle, _ => Icons.nightlight_round },
                        size: p.shape == 1 ? 9 : 16,
                        color: p.color,
                      ),
                    ),
                  ),
                ),
            ]);
          },
        ),
      );
}
