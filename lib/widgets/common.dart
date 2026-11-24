import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/theme.dart';

/// Soft, rounded surface used for every card in the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final radius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        color: color ?? t.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? t.colorScheme.outlineVariant),
        boxShadow: dark
            ? null
            : const [BoxShadow(color: Color(0x0D1B3A2E), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Eight-point star number badge (Rub el Hizb shape).
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.n, {super.key, this.size = 44, this.filled = false});
  final int n;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: StarPainter(
          stroke: Pal.gold,
          fill: filled ? Pal.gold.withOpacity(0.22) : cs.secondaryContainer.withOpacity(0.55),
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size * 0.2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                toArabicDigits(n),
                style: TextStyle(
                    fontSize: size * 0.33, fontWeight: FontWeight.w700, color: cs.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StarPainter extends CustomPainter {
  const StarPainter({required this.stroke, required this.fill, this.strokeWidth = 1.3});
  final Color stroke, fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - strokeWidth;
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final ang = -math.pi / 2 + i * math.pi / 8;
      final rad = i.isEven ? r : r * 0.76;
      final p = Offset(c.dx + rad * math.cos(ang), c.dy + rad * math.sin(ang));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(StarPainter old) =>
      old.stroke != stroke || old.fill != fill || old.strokeWidth != strokeWidth;
}

/// Faint repeating star lattice used as a background texture.
class PatternPainter extends CustomPainter {
  const PatternPainter(this.color, {this.cell = 44});
  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = cell * 0.32;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = 0.0; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        final path = Path();
        for (var i = 0; i < 16; i++) {
          final ang = -math.pi / 2 + i * math.pi / 8;
          final rad = i.isEven ? r : r * 0.76;
          final p = Offset(c.dx + rad * math.cos(ang), c.dy + rad * math.sin(ang));
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(PatternPainter old) => old.color != color || old.cell != cell;
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 72,
    this.stroke = 7,
    this.color,
    this.track,
    this.child,
  });
  final double value;
  final double size, stroke;
  final Color? color, track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            value: value.clamp(0.0, 1.0).toDouble(),
            stroke: stroke,
            color: color ?? cs.primary,
            track: track ?? cs.outlineVariant,
          ),
        ),
        if (child != null) child!,
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(
      {required this.value, required this.stroke, required this.color, required this.track});
  final double value, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.stroke != stroke || old.color != color || old.track != track;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(color: Pal.gold, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Expanded(child: Divider(color: cs.secondary.withOpacity(0.4), height: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: SizedBox(
          width: 14,
          height: 14,
          child: CustomPaint(painter: StarPainter(stroke: Pal.gold, fill: Pal.gold.withOpacity(0.3), strokeWidth: 1)),
        ),
      ),
      Expanded(child: Divider(color: cs.secondary.withOpacity(0.4), height: 1)),
    ]);
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(shape: BoxShape.circle, color: cs.secondaryContainer.withOpacity(0.6)),
            child: Icon(icon, size: 42, color: cs.secondary),
          ),
          const SizedBox(height: 20),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurface.withOpacity(0.7), height: 1.7)),
          ],
        ]),
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String title, String body) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(body, style: const TextStyle(height: 1.7)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد')),
      ],
    ),
  );
  return r ?? false;
}
