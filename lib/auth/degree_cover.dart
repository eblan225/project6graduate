import 'package:material_ui/material_ui.dart';

import '../ui/app_theme.dart';

/// A compact cover on phones and a full-height illustrated cover on desktop.
class DegreeCover extends StatelessWidget {
  const DegreeCover({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 34.0 : 54.0;
    final title = Text(
      'Your degree,\nmapped out.',
      style: TextStyle(
        color: Colors.white,
        fontSize: titleSize,
        height: 1.02,
        fontWeight: FontWeight.w800,
        letterSpacing: -titleSize * 0.045,
      ),
    );
    const drawing = ExcludeSemantics(child: CustomPaint(painter: _Staircase()));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppStyle.plum,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 22 : 36),
        child: compact
            ? Row(
                children: [
                  Expanded(flex: 3, child: title),
                  const SizedBox(width: 8),
                  const Expanded(
                    flex: 2,
                    child: AspectRatio(aspectRatio: 1, child: drawing),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  const SizedBox(height: 12),
                  const AspectRatio(aspectRatio: 1.65, child: drawing),
                ],
              ),
      ),
    );
  }
}

/// Isometric steps rise toward a pennant. Drawn in logical units so edges stay
/// crisp at both phone and desktop sizes.
class _Staircase extends CustomPainter {
  const _Staircase();

  @override
  void paint(Canvas canvas, Size size) {
    const design = Size(340, 210);
    final fit = applyBoxFit(BoxFit.contain, design, size).destination;
    canvas.translate(
      (size.width - fit.width) / 2,
      (size.height - fit.height) / 2,
    );
    canvas.scale(fit.width / design.width);
    final paint = Paint()..isAntiAlias = true;
    void face(List<Offset> corners, Color color) {
      canvas.drawPath(Path()..addPolygon(corners, true), paint..color = color);
    }

    // The receding axes form a printed grid under the architectural model.
    canvas.save();
    canvas.clipRect(Offset.zero & design);
    final grid = Paint()
      ..color = const Color(0xFF493D7B)
      ..strokeWidth = 0.8;
    for (var x = -320; x < 640; x += 32) {
      canvas.drawLine(Offset(x.toDouble(), 105), Offset(x + 244, 222), grid);
      canvas.drawLine(Offset(x.toDouble(), 105), Offset(x - 244, 222), grid);
    }
    canvas.restore();

    const run = Offset(31, -12);
    const width = Offset(82, 37);
    const rise = Offset(0, -13);
    for (var i = 5; i >= 0; i--) {
      final base = const Offset(34, 151) + run * i.toDouble();
      final top = base + rise * (i + 1).toDouble();
      face([base, base + width, top + width, top], const Color(0xFF8E79EE));
      face([
        base + width,
        base + width + run,
        top + width + run,
        top + width,
      ], const Color(0xFFAE9CFF));
      face([
        top,
        top + run,
        top + run + width,
        top + width,
      ], const Color(0xFFE7E0FF));
    }

    const foot = Offset(249, 34);
    const tip = Offset(249, 4);
    canvas.drawLine(
      foot,
      tip,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5,
    );
    face([
      tip,
      tip + const Offset(34, 2),
      tip + const Offset(24, 10),
      tip + const Offset(1, 14),
    ], AppStyle.coral);
  }

  @override
  bool shouldRepaint(_Staircase oldDelegate) => false;
}
