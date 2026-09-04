import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 12 Culturally authentic North Eastern Region (NER) of India themes
enum NerItem {
  rhino,
  hornbill,
  redPanda,
  orchid,
  bamboo,
  teaLeaf,
  mountain,
  waterfall,
  craftJaapi,
  riverBoat,
  lotus,
  morningSun,
}

/// Metadata and styling properties for each NER theme item
extension NerItemDetails on NerItem {
  String get label {
    switch (this) {
      case NerItem.rhino:
        return 'Rhino';
      case NerItem.hornbill:
        return 'Hornbill';
      case NerItem.redPanda:
        return 'Red Panda';
      case NerItem.orchid:
        return 'Orchid';
      case NerItem.bamboo:
        return 'Bamboo';
      case NerItem.teaLeaf:
        return 'Tea';
      case NerItem.mountain:
        return 'Mountain';
      case NerItem.waterfall:
        return 'Waterfall';
      case NerItem.craftJaapi:
        return 'Jaapi';
      case NerItem.riverBoat:
        return 'Boat';
      case NerItem.lotus:
        return 'Lotus';
      case NerItem.morningSun:
        return 'Dawn Sun';
    }
  }

  Color get primaryColor {
    switch (this) {
      case NerItem.rhino:
        return const Color(0xFF455A64); // Slate grey
      case NerItem.hornbill:
        return const Color(0xFFE65100); // Amber orange
      case NerItem.redPanda:
        return const Color(0xFFD84315); // Rust cinnamon
      case NerItem.orchid:
        return const Color(0xFF8E24AA); // Vivid violet orchid
      case NerItem.bamboo:
        return const Color(0xFF2E7D32); // Lush bamboo green
      case NerItem.teaLeaf:
        return const Color(0xFF00796B); // Assam emerald teal
      case NerItem.mountain:
        return const Color(0xFF283593); // Indigo peak
      case NerItem.waterfall:
        return const Color(0xFF00838F); // Cerulean cyan
      case NerItem.craftJaapi:
        return const Color(0xFFC2185B); // Festive crimson
      case NerItem.riverBoat:
        return const Color(0xFF5D4037); // Teak wood brown
      case NerItem.lotus:
        return const Color(0xFFD81B60); // Lotus rose pink
      case NerItem.morningSun:
        return const Color(0xFFF57F17); // Dawn gold
    }
  }

  Color lightBackgroundColor(bool isDark) {
    if (isDark) {
      switch (this) {
        case NerItem.rhino:
          return const Color(0xFF1C2428);
        case NerItem.hornbill:
          return const Color(0xFF2A1F0D);
        case NerItem.redPanda:
          return const Color(0xFF2A1713);
        case NerItem.orchid:
          return const Color(0xFF251329);
        case NerItem.bamboo:
          return const Color(0xFF132616);
        case NerItem.teaLeaf:
          return const Color(0xFF0C2623);
        case NerItem.mountain:
          return const Color(0xFF141933);
        case NerItem.waterfall:
          return const Color(0xFF0C2427);
        case NerItem.craftJaapi:
          return const Color(0xFF29101B);
        case NerItem.riverBoat:
          return const Color(0xFF241B18);
        case NerItem.lotus:
          return const Color(0xFF2A101A);
        case NerItem.morningSun:
          return const Color(0xFF2A240A);
      }
    } else {
      switch (this) {
        case NerItem.rhino:
          return const Color(0xFFECEFF1);
        case NerItem.hornbill:
          return const Color(0xFFFFF8E1);
        case NerItem.redPanda:
          return const Color(0xFFFBE9E7);
        case NerItem.orchid:
          return const Color(0xFFF3E5F5);
        case NerItem.bamboo:
          return const Color(0xFFE8F5E9);
        case NerItem.teaLeaf:
          return const Color(0xFFE0F2F1);
        case NerItem.mountain:
          return const Color(0xFFE8EAF6);
        case NerItem.waterfall:
          return const Color(0xFFE0F7FA);
        case NerItem.craftJaapi:
          return const Color(0xFFFCE4EC);
        case NerItem.riverBoat:
          return const Color(0xFFEFEBE9);
        case NerItem.lotus:
          return const Color(0xFFFCE4EC);
        case NerItem.morningSun:
          return const Color(0xFFFFFDE7);
      }
    }
  }
}

/// Scalable, high-contrast, elderly-friendly NER illustration widget
class NerIllustration extends StatelessWidget {
  final NerItem item;
  final double size;
  final Color? color;
  final bool showLabel;

  const NerIllustration({
    super.key,
    required this.item,
    this.size = 48,
    this.color,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? item.primaryColor;

    final graphic = CustomPaint(
      size: Size(size, size),
      painter: _NerItemPainter(item: item, primaryColor: effectiveColor),
    );

    if (!showLabel) return graphic;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        graphic,
        const SizedBox(height: 4),
        Text(
          item.label,
          style: TextStyle(
            fontSize: (size * 0.22).clamp(11.0, 15.0),
            fontWeight: FontWeight.w700,
            color: effectiveColor,
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Specialized CustomPainter that renders clean, clear, recognizable vector art for NER symbols
class _NerItemPainter extends CustomPainter {
  final NerItem item;
  final Color primaryColor;

  _NerItemPainter({required this.item, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final fillPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.07).clamp(2.0, 4.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    switch (item) {
      case NerItem.rhino:
        _drawRhino(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.hornbill:
        _drawHornbill(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.redPanda:
        _drawRedPanda(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.orchid:
        _drawOrchid(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.bamboo:
        _drawBamboo(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.teaLeaf:
        _drawTeaLeaf(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.mountain:
        _drawMountain(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.waterfall:
        _drawWaterfall(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.craftJaapi:
        _drawJaapi(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.riverBoat:
        _drawRiverBoat(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.lotus:
        _drawLotus(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
      case NerItem.morningSun:
        _drawMorningSun(canvas, w, h, fillPaint, strokePaint, accentPaint);
        break;
    }
  }

  // 1. One-Horned Rhino
  void _drawRhino(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Body & head shape
    final body = Path()
      ..moveTo(w * 0.20, h * 0.72)
      ..lineTo(w * 0.20, h * 0.52)
      ..cubicTo(w * 0.22, h * 0.38, w * 0.38, h * 0.35, w * 0.52, h * 0.35)
      ..lineTo(w * 0.68, h * 0.32)
      ..lineTo(w * 0.82, h * 0.44)
      ..lineTo(w * 0.88, h * 0.56)
      ..lineTo(w * 0.76, h * 0.66)
      ..lineTo(w * 0.55, h * 0.65)
      ..lineTo(w * 0.52, h * 0.78)
      ..lineTo(w * 0.42, h * 0.78)
      ..lineTo(w * 0.42, h * 0.65)
      ..lineTo(w * 0.28, h * 0.65)
      ..lineTo(w * 0.28, h * 0.78)
      ..lineTo(w * 0.18, h * 0.78)
      ..close();
    canvas.drawPath(body, fill);

    // Horn
    final horn = Path()
      ..moveTo(w * 0.78, h * 0.42)
      ..lineTo(w * 0.88, h * 0.22)
      ..lineTo(w * 0.85, h * 0.48)
      ..close();
    final hornPaint = Paint()
      ..color = const Color(0xFFFFA000)
      ..style = PaintingStyle.fill;
    canvas.drawPath(horn, hornPaint);

    // Ear
    final ear = Path()
      ..moveTo(w * 0.52, h * 0.36)
      ..lineTo(w * 0.56, h * 0.22)
      ..lineTo(w * 0.60, h * 0.35)
      ..close();
    canvas.drawPath(ear, fill);

    // Eye
    canvas.drawCircle(Offset(w * 0.72, h * 0.46), w * 0.035, accent);
  }

  // 2. Great Hornbill
  void _drawHornbill(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Head & neck
    final head = Path()
      ..moveTo(w * 0.25, h * 0.82)
      ..cubicTo(w * 0.28, h * 0.45, w * 0.45, h * 0.35, w * 0.60, h * 0.38)
      ..lineTo(w * 0.62, h * 0.65)
      ..lineTo(w * 0.48, h * 0.82)
      ..close();
    final darkHead = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.fill;
    canvas.drawPath(head, darkHead);

    // Huge curved beak
    final beak = Path()
      ..moveTo(w * 0.56, h * 0.42)
      ..cubicTo(w * 0.75, h * 0.45, w * 0.88, h * 0.58, w * 0.92, h * 0.70)
      ..cubicTo(w * 0.78, h * 0.65, w * 0.65, h * 0.58, w * 0.54, h * 0.60)
      ..close();
    final beakPaint = Paint()
      ..color = const Color(0xFFFFB300)
      ..style = PaintingStyle.fill;
    canvas.drawPath(beak, beakPaint);

    // Casque (horn on top of beak)
    final casque = Path()
      ..moveTo(w * 0.48, h * 0.35)
      ..lineTo(w * 0.75, h * 0.36)
      ..lineTo(w * 0.70, h * 0.46)
      ..lineTo(w * 0.50, h * 0.45)
      ..close();
    final casquePaint = Paint()
      ..color = const Color(0xFFFF6F00)
      ..style = PaintingStyle.fill;
    canvas.drawPath(casque, casquePaint);

    // Eye
    canvas.drawCircle(Offset(w * 0.48, h * 0.46), w * 0.045, accent);
    canvas.drawCircle(Offset(w * 0.48, h * 0.46), w * 0.022, Paint()..color = Colors.black);
  }

  // 3. Red Panda
  void _drawRedPanda(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Ears
    final leftEar = Path()
      ..moveTo(w * 0.22, h * 0.38)
      ..lineTo(w * 0.18, h * 0.18)
      ..lineTo(w * 0.38, h * 0.26)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.78, h * 0.38)
      ..lineTo(w * 0.82, h * 0.18)
      ..lineTo(w * 0.62, h * 0.26)
      ..close();
    canvas.drawPath(leftEar, fill);
    canvas.drawPath(rightEar, fill);

    // Face oval
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.55), width: w * 0.66, height: h * 0.54),
      fill,
    );

    // White cheek patches
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.30, h * 0.62), width: w * 0.22, height: h * 0.22),
      accent,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.70, h * 0.62), width: w * 0.22, height: h * 0.22),
      accent,
    );

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF212121);
    canvas.drawCircle(Offset(w * 0.38, h * 0.50), w * 0.04, eyePaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.50), w * 0.04, eyePaint);

    // Muzzle & nose
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.68), width: w * 0.24, height: h * 0.16),
      accent,
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.65), w * 0.035, eyePaint);
  }

  // 4. Foxtail Orchid (Kopou Phool)
  void _drawOrchid(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Arching green stem
    final stem = Path()
      ..moveTo(w * 0.25, h * 0.85)
      ..quadraticBezierTo(w * 0.35, h * 0.50, w * 0.75, h * 0.25);
    final stemPaint = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(stem, stemPaint);

    // Orchid flowers (cluster)
    void drawPetalCluster(Offset center, double radius) {
      for (int i = 0; i < 5; i++) {
        final double angle = (i * 2 * math.pi / 5) - (math.pi / 2);
        final double px = center.dx + radius * 0.7 * math.cos(angle);
        final double py = center.dy + radius * 0.7 * math.sin(angle);
        canvas.drawCircle(Offset(px, py), radius * 0.45, fill);
      }
      // Golden center
      canvas.drawCircle(center, radius * 0.32, Paint()..color = const Color(0xFFFFD54F));
    }

    drawPetalCluster(Offset(w * 0.68, h * 0.30), w * 0.18);
    drawPetalCluster(Offset(w * 0.48, h * 0.46), w * 0.20);
    drawPetalCluster(Offset(w * 0.35, h * 0.68), w * 0.17);
  }

  // 5. Bamboo Stalks
  void _drawBamboo(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // 3 Bamboo stalks
    void drawCulm(double x, double width, double y1, double y2) {
      final stalk = RRect.fromRectAndRadius(
        Rect.fromLTRB(x, y1, x + width, y2),
        const Radius.circular(3),
      );
      canvas.drawRRect(stalk, fill);

      // Node rings
      final nodePaint = Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawLine(Offset(x - 2, y1 + (y2 - y1) * 0.33), Offset(x + width + 2, y1 + (y2 - y1) * 0.33), nodePaint);
      canvas.drawLine(Offset(x - 2, y1 + (y2 - y1) * 0.66), Offset(x + width + 2, y1 + (y2 - y1) * 0.66), nodePaint);
    }

    drawCulm(w * 0.22, w * 0.13, h * 0.20, h * 0.85);
    drawCulm(w * 0.44, w * 0.15, h * 0.12, h * 0.88);
    drawCulm(w * 0.68, w * 0.13, h * 0.25, h * 0.85);

    // Bamboo leaves spray
    final leafPaint = Paint()
      ..color = const Color(0xFF43A047)
      ..style = PaintingStyle.fill;
    final leaf1 = Path()
      ..moveTo(w * 0.44, h * 0.35)
      ..quadraticBezierTo(w * 0.28, h * 0.32, w * 0.15, h * 0.40)
      ..quadraticBezierTo(w * 0.30, h * 0.42, w * 0.44, h * 0.38)
      ..close();
    final leaf2 = Path()
      ..moveTo(w * 0.60, h * 0.25)
      ..quadraticBezierTo(w * 0.75, h * 0.20, w * 0.90, h * 0.28)
      ..quadraticBezierTo(w * 0.75, h * 0.32, w * 0.60, h * 0.28)
      ..close();
    canvas.drawPath(leaf1, leafPaint);
    canvas.drawPath(leaf2, leafPaint);
  }

  // 6. Assam Tea Garden (Two leaves & bud)
  void _drawTeaLeaf(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Stem
    canvas.drawLine(
      Offset(w * 0.50, h * 0.85),
      Offset(w * 0.50, h * 0.48),
      Paint()
        ..color = const Color(0xFF004D40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06
        ..strokeCap = StrokeCap.round,
    );

    // Center young bud
    final bud = Path()
      ..moveTo(w * 0.50, h * 0.48)
      ..quadraticBezierTo(w * 0.44, h * 0.28, w * 0.50, h * 0.15)
      ..quadraticBezierTo(w * 0.56, h * 0.28, w * 0.50, h * 0.48)
      ..close();
    final budPaint = Paint()
      ..color = const Color(0xFF26A69A)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bud, budPaint);

    // Left Leaf
    final leftLeaf = Path()
      ..moveTo(w * 0.50, h * 0.52)
      ..cubicTo(w * 0.25, h * 0.45, w * 0.15, h * 0.30, w * 0.18, h * 0.20)
      ..cubicTo(w * 0.32, h * 0.25, w * 0.45, h * 0.40, w * 0.50, h * 0.52)
      ..close();
    canvas.drawPath(leftLeaf, fill);

    // Right Leaf
    final rightLeaf = Path()
      ..moveTo(w * 0.50, h * 0.52)
      ..cubicTo(w * 0.75, h * 0.45, w * 0.85, h * 0.30, w * 0.82, h * 0.20)
      ..cubicTo(w * 0.68, h * 0.25, w * 0.55, h * 0.40, w * 0.50, h * 0.52)
      ..close();
    canvas.drawPath(rightLeaf, fill);

    // Dew drop on leaf
    canvas.drawCircle(Offset(w * 0.30, h * 0.32), w * 0.045, accent);
  }

  // 7. Kanchenjunga Mountain Peaks
  void _drawMountain(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Sky sun
    canvas.drawCircle(Offset(w * 0.70, h * 0.30), w * 0.12, Paint()..color = const Color(0xFFFFCA28));

    // Large Mountain Peak
    final peak = Path()
      ..moveTo(w * 0.10, h * 0.82)
      ..lineTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.88, h * 0.82)
      ..close();
    canvas.drawPath(peak, fill);

    // Secondary smaller peak
    final smallPeak = Path()
      ..moveTo(w * 0.40, h * 0.82)
      ..lineTo(w * 0.75, h * 0.35)
      ..lineTo(w * 0.95, h * 0.82)
      ..close();
    final darkFill = Paint()
      ..color = primaryColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;
    canvas.drawPath(smallPeak, darkFill);

    // Snowcap on main peak
    final snow = Path()
      ..moveTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.36, h * 0.42)
      ..lineTo(w * 0.43, h * 0.38)
      ..lineTo(w * 0.48, h * 0.44)
      ..lineTo(w * 0.58, h * 0.42)
      ..close();
    canvas.drawPath(snow, accent);
  }

  // 8. Meghalaya Waterfall
  void _drawWaterfall(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Rocky cliffs
    final rocks = Path()
      ..moveTo(w * 0.08, h * 0.20)
      ..lineTo(w * 0.36, h * 0.20)
      ..lineTo(w * 0.36, h * 0.82)
      ..lineTo(w * 0.08, h * 0.82)
      ..close();
    final rockRight = Path()
      ..moveTo(w * 0.64, h * 0.20)
      ..lineTo(w * 0.92, h * 0.20)
      ..lineTo(w * 0.92, h * 0.82)
      ..lineTo(w * 0.64, h * 0.82)
      ..close();
    final cliffPaint = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.fill;
    canvas.drawPath(rocks, cliffPaint);
    canvas.drawPath(rockRight, cliffPaint);

    // Waterfall cascade
    final cascade = Path()
      ..moveTo(w * 0.36, h * 0.22)
      ..lineTo(w * 0.64, h * 0.22)
      ..lineTo(w * 0.70, h * 0.75)
      ..lineTo(w * 0.30, h * 0.75)
      ..close();
    canvas.drawPath(cascade, fill);

    // Water streams (white foam lines)
    final foamPaint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(w * 0.43, h * 0.24), Offset(w * 0.41, h * 0.72), foamPaint);
    canvas.drawLine(Offset(w * 0.50, h * 0.24), Offset(w * 0.50, h * 0.74), foamPaint);
    canvas.drawLine(Offset(w * 0.57, h * 0.24), Offset(w * 0.59, h * 0.72), foamPaint);

    // Pool at bottom
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.78), width: w * 0.55, height: h * 0.16),
      fill,
    );
  }

  // 9. Assamese Jaapi Sunhat
  void _drawJaapi(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    final center = Offset(w * 0.50, h * 0.50);
    final double radius = w * 0.40;

    // Outer bamboo woven cone base
    final basePaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, basePaint);

    // Outer decorative red ring
    final borderPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08;
    canvas.drawCircle(center, radius * 0.82, borderPaint);

    // Inner patterned circle
    canvas.drawCircle(center, radius * 0.45, fill);
    canvas.drawCircle(center, radius * 0.20, accent);

    // Geometric rays
    final rayPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (int i = 0; i < 6; i++) {
      final double angle = i * math.pi / 3;
      canvas.drawLine(
        Offset(center.dx + radius * 0.45 * math.cos(angle), center.dy + radius * 0.45 * math.sin(angle)),
        Offset(center.dx + radius * 0.78 * math.cos(angle), center.dy + radius * 0.78 * math.sin(angle)),
        rayPaint,
      );
    }
  }

  // 10. Brahmaputra Country Boat
  void _drawRiverBoat(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Boat hull
    final hull = Path()
      ..moveTo(w * 0.10, h * 0.52)
      ..quadraticBezierTo(w * 0.50, h * 0.78, w * 0.90, h * 0.52)
      ..lineTo(w * 0.82, h * 0.46)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.18, h * 0.46)
      ..close();
    canvas.drawPath(hull, fill);

    // Canopy / shelter
    final canopy = Path()
      ..moveTo(w * 0.35, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.28, w * 0.65, h * 0.50)
      ..close();
    final canopyPaint = Paint()
      ..color = const Color(0xFFFFB74D)
      ..style = PaintingStyle.fill;
    canvas.drawPath(canopy, canopyPaint);

    // Oar
    final oarPaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(w * 0.65, h * 0.42), Offset(w * 0.85, h * 0.74), oarPaint);

    // Water waves
    final wavePaint = Paint()
      ..color = const Color(0xFF0288D1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final wave = Path()
      ..moveTo(w * 0.12, h * 0.80)
      ..quadraticBezierTo(w * 0.30, h * 0.74, w * 0.50, h * 0.80)
      ..quadraticBezierTo(w * 0.70, h * 0.86, w * 0.88, h * 0.80);
    canvas.drawPath(wave, wavePaint);
  }

  // 11. Loktak Lotus
  void _drawLotus(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Lily Pad
    final pad = Path()
      ..addOval(Rect.fromCenter(center: Offset(w * 0.50, h * 0.74), width: w * 0.76, height: h * 0.24));
    final padPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;
    canvas.drawPath(pad, padPaint);

    // Center bud / petal
    final centerPetal = Path()
      ..moveTo(w * 0.50, h * 0.68)
      ..quadraticBezierTo(w * 0.42, h * 0.36, w * 0.50, h * 0.22)
      ..quadraticBezierTo(w * 0.58, h * 0.36, w * 0.50, h * 0.68)
      ..close();
    canvas.drawPath(centerPetal, fill);

    // Left petal
    final leftPetal = Path()
      ..moveTo(w * 0.50, h * 0.68)
      ..quadraticBezierTo(w * 0.30, h * 0.50, w * 0.26, h * 0.34)
      ..quadraticBezierTo(w * 0.44, h * 0.42, w * 0.50, h * 0.68)
      ..close();
    final lightPetal = Paint()
      ..color = const Color(0xFFF06292)
      ..style = PaintingStyle.fill;
    canvas.drawPath(leftPetal, lightPetal);

    // Right petal
    final rightPetal = Path()
      ..moveTo(w * 0.50, h * 0.68)
      ..quadraticBezierTo(w * 0.70, h * 0.50, w * 0.74, h * 0.34)
      ..quadraticBezierTo(w * 0.56, h * 0.42, w * 0.50, h * 0.68)
      ..close();
    canvas.drawPath(rightPetal, lightPetal);

    // Golden pistil
    canvas.drawCircle(Offset(w * 0.50, h * 0.56), w * 0.05, Paint()..color = const Color(0xFFFFD54F));
  }

  // 12. Dawning Sun over Hills
  void _drawMorningSun(Canvas canvas, double w, double h, Paint fill, Paint stroke, Paint accent) {
    // Sun Rays
    final rayPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final center = Offset(w * 0.50, h * 0.50);
    for (int i = 0; i < 7; i++) {
      final double angle = math.pi + (i * math.pi / 6);
      canvas.drawLine(
        Offset(center.dx + w * 0.28 * math.cos(angle), center.dy + h * 0.28 * math.sin(angle)),
        Offset(center.dx + w * 0.42 * math.cos(angle), center.dy + h * 0.42 * math.sin(angle)),
        rayPaint,
      );
    }

    // Sun Disc
    canvas.drawCircle(center, w * 0.22, fill);

    // Rolling green hills in front
    final hillLeft = Path()
      ..moveTo(w * 0.05, h * 0.85)
      ..quadraticBezierTo(w * 0.30, h * 0.55, w * 0.65, h * 0.85)
      ..close();
    final hillPaint1 = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hillLeft, hillPaint1);

    final hillRight = Path()
      ..moveTo(w * 0.35, h * 0.85)
      ..quadraticBezierTo(w * 0.70, h * 0.58, w * 0.95, h * 0.85)
      ..close();
    final hillPaint2 = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hillRight, hillPaint2);
  }

  @override
  bool shouldRepaint(covariant _NerItemPainter oldDelegate) {
    return oldDelegate.item != item || oldDelegate.primaryColor != primaryColor;
  }
}

/// A tactile traditional card-back widget featuring an embossed golden Jaapi/floral mandala
class NerCardBack extends StatelessWidget {
  final double size;
  const NerCardBack({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: size * 0.75,
        height: size * 0.75,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFFFD54F).withValues(alpha: 0.5), width: 2),
          color: Colors.white.withValues(alpha: 0.08),
        ),
        child: Icon(
          Icons.spa_rounded,
          size: size * 0.42,
          color: const Color(0xFFFFD54F),
        ),
      ),
    );
  }
}
