import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/outfit_lookbook_service.dart';

/// Editorial-style vector lookbook illustration tailored to gender & weather.
class OutfitIllustration extends StatelessWidget {
  const OutfitIllustration({
    super.key,
    required this.kind,
    required this.palette,
    this.gender = OutfitGender.all,
  });

  final OutfitIllustrationKind kind;
  final List<Color> palette;
  final OutfitGender gender;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OutfitIllustrationPainter(
        kind: kind,
        palette: palette,
        gender: gender,
        accentColor: Theme.of(context).colorScheme.primary,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _OutfitIllustrationPainter extends CustomPainter {
  const _OutfitIllustrationPainter({
    required this.kind,
    required this.palette,
    required this.gender,
    required this.accentColor,
  });

  final OutfitIllustrationKind kind;
  final List<Color> palette;
  final OutfitGender gender;
  final Color accentColor;

  bool get _isFemale => gender == OutfitGender.female;

  Color _colorAt(int index, Color fallback) {
    return index < palette.length ? palette[index] : fallback;
  }

  Color _darken(Color color, [double amount = 0.14]) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _lighten(Color color, [double amount = 0.10]) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  Shader _fabricShader(Rect bounds, Color base) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_lighten(base, 0.06), base, _darken(base, 0.08)],
      stops: const [0.0, 0.52, 1.0],
    ).createShader(bounds);
  }

  Paint _seamPaint(Color base, {double darken = 0.18, double width = 1.15}) {
    return Paint()
      ..color = _darken(base, darken)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Color primary = _colorAt(0, const Color(0xFF42464D));
    final Color secondary = _colorAt(1, const Color(0xFFD8CFC2));
    final Color tertiary = _colorAt(2, const Color(0xFF27282C));

    final Rect fullRect = Offset.zero & size;
    final Paint bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accentColor.withValues(alpha: 0.07),
          secondary.withValues(alpha: 0.16),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, bgPaint);

    final double artSize = math.min(size.width, size.height);
    final double dx = (size.width - artSize) * 0.5;
    final double dy = (size.height - artSize) * 0.5;
    final double scale = artSize / 200.0;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    _drawStudioBackdrop(canvas);

    switch (kind) {
      case OutfitIllustrationKind.hotSummer:
        if (_isFemale) {
          _drawGroundShadow(canvas, 160, 42);
          _drawPleatedSkirt(canvas, secondary, hemY: 156);
          _drawFemaleCroppedTee(canvas, primary, tertiary);
        } else {
          _drawGroundShadow(canvas, 146, 35);
          _drawShorts(canvas, secondary);
          _drawMaleTeeShirt(canvas, primary, tertiary);
        }
        _drawSunglasses(canvas, const Offset(152, 46), tertiary);

      case OutfitIllustrationKind.warmShirt:
        if (_isFemale) {
          _drawGroundShadow(canvas, 170, 43);
          _drawPleatedSkirt(canvas, secondary, hemY: 165);
          _drawFemaleBlouse(canvas, primary, tertiary);
        } else {
          _drawGroundShadow(canvas, 172, 38);
          _drawTrousers(canvas, secondary);
          _drawMaleOpenCollarShirt(canvas, primary, tertiary);
        }

      case OutfitIllustrationKind.mildCardigan:
        if (_isFemale) {
          _drawGroundShadow(canvas, 170, 43);
          _drawPleatedSkirt(canvas, secondary, hemY: 165);
          _drawFemaleCroppedCardigan(canvas, primary, tertiary);
        } else {
          _drawGroundShadow(canvas, 172, 38);
          _drawTrousers(canvas, secondary);
          _drawMaleCardigan(canvas, primary, tertiary);
        }

      case OutfitIllustrationKind.coolSweatshirt:
        if (_isFemale) {
          _drawGroundShadow(canvas, 170, 43);
          _drawPleatedSkirt(canvas, tertiary, hemY: 164);
          _drawFemaleSweatshirt(canvas, primary, secondary);
        } else {
          _drawGroundShadow(canvas, 172, 40);
          _drawWideTrousers(canvas, tertiary);
          _drawMaleLayeredSweatshirt(canvas, primary, secondary);
        }

      case OutfitIllustrationKind.chillyJacket:
        if (_isFemale) {
          _drawGroundShadow(canvas, 172, 42);
          _drawWideTrousers(canvas, tertiary, topY: 94);
          _drawFemaleTweedJacket(canvas, primary, secondary);
        } else {
          _drawGroundShadow(canvas, 172, 38);
          _drawTrousers(canvas, tertiary);
          _drawMaleBlousonJacket(canvas, primary, secondary);
        }

      case OutfitIllustrationKind.trenchCoat:
        if (_isFemale) {
          _drawGroundShadow(canvas, 172, 43);
          _drawPleatedSkirt(canvas, tertiary, topY: 100, hemY: 167);
          _drawFemaleBeltedTrench(canvas, primary, secondary);
        } else {
          _drawGroundShadow(canvas, 172, 39);
          _drawTrousers(canvas, tertiary);
          _drawMaleTrenchCoat(canvas, primary, secondary);
        }

      case OutfitIllustrationKind.woolCoat:
        if (_isFemale) {
          _drawGroundShadow(canvas, 172, 43);
          _drawPleatedSkirt(canvas, tertiary, topY: 100, hemY: 167);
          _drawFemaleBeltedWoolCoat(canvas, primary, secondary);
        } else {
          _drawGroundShadow(canvas, 172, 39);
          _drawTrousers(canvas, tertiary);
          _drawMaleWoolCoat(canvas, primary, secondary);
        }

      case OutfitIllustrationKind.winterPuffer:
        if (_isFemale) {
          _drawGroundShadow(canvas, 172, 43);
          _drawWideTrousers(canvas, tertiary, topY: 96);
          _drawFemaleCroppedPuffer(canvas, primary, secondary, showSnow: false);
        } else {
          _drawGroundShadow(canvas, 172, 41);
          _drawTrousers(canvas, tertiary);
          _drawMaleWinterPuffer(canvas, primary, secondary, showSnow: false);
        }

      case OutfitIllustrationKind.rainyLook:
        if (_isFemale) {
          _drawGroundShadow(canvas, 174, 41);
          _drawFemaleRainPantsWithBoots(canvas, secondary, tertiary);
          _drawFemaleRainCoat(canvas, primary);
        } else {
          _drawGroundShadow(canvas, 172, 41);
          _drawTrousers(canvas, secondary);
          _drawMaleRainWindbreaker(canvas, primary);
        }
        _drawUmbrella(canvas, const Offset(155, 48), tertiary);
        _drawRaindrops(canvas, tertiary);

      case OutfitIllustrationKind.snowyLook:
        if (_isFemale) {
          _drawGroundShadow(canvas, 172, 43);
          _drawPleatedSkirt(canvas, secondary, topY: 96, hemY: 166);
          _drawFemaleCroppedPuffer(canvas, primary, tertiary, showSnow: true);
          _drawKnitBeanie(canvas, tertiary);
        } else {
          _drawGroundShadow(canvas, 172, 41);
          _drawTrousers(canvas, secondary);
          _drawMaleWinterPuffer(canvas, primary, tertiary, showSnow: true);
        }
    }

    canvas.restore();
  }

  void _drawStudioBackdrop(Canvas canvas) {
    const Offset center = Offset(100, 96);
    final Rect haloRect = Rect.fromCircle(center: center, radius: 82);
    final Paint haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.92),
          Colors.white.withValues(alpha: 0.54),
        ],
      ).createShader(haloRect);
    canvas.drawCircle(center, 82, haloPaint);

    final Paint rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, 81.5, rimPaint);
  }

  void _drawGroundShadow(Canvas canvas, double y, double rx) {
    final Rect oval = Rect.fromCenter(
      center: Offset(100, y),
      width: rx * 2,
      height: 11,
    );
    final Paint paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A2030).withValues(alpha: 0.16),
          const Color(0xFF1A2030).withValues(alpha: 0.0),
        ],
      ).createShader(oval);
    canvas.drawOval(oval, paint);
  }

  void _drawCastShadow(Canvas canvas, Path path, {double dy = 3.5}) {
    canvas.save();
    canvas.translate(0, dy);
    final Paint shadow = Paint()
      ..color = const Color(0xFF141923).withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8);
    canvas.drawPath(path, shadow);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Bottoms (Male Straight vs Female Skirt / High-Waist Wide)
  // ---------------------------------------------------------------------------

  void _drawTrousers(Canvas canvas, Color color) {
    final Path path = Path()
      ..moveTo(74, 100)
      ..lineTo(126, 100)
      ..lineTo(129, 168)
      ..lineTo(105, 168)
      ..lineTo(100, 120)
      ..lineTo(95, 168)
      ..lineTo(71, 168)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = _fabricShader(const Rect.fromLTWH(71, 100, 58, 68), color),
    );
    canvas.drawPath(path, _seamPaint(color, darken: 0.22, width: 1.1));

    final Paint crease = _seamPaint(color, darken: 0.13, width: 1.0);
    canvas.drawLine(const Offset(85, 113), const Offset(83, 166), crease);
    canvas.drawLine(const Offset(115, 113), const Offset(117, 166), crease);
    canvas.drawLine(const Offset(72, 164), const Offset(95, 164), crease);
    canvas.drawLine(const Offset(105, 164), const Offset(128, 164), crease);
  }

  void _drawWideTrousers(Canvas canvas, Color color, {double topY = 100}) {
    final Path path = Path()
      ..moveTo(78, topY)
      ..lineTo(122, topY)
      ..lineTo(134, 168)
      ..lineTo(104, 168)
      ..lineTo(100, topY + 20)
      ..lineTo(96, 168)
      ..lineTo(66, 168)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = _fabricShader(
          Rect.fromLTWH(66, topY, 68, 168 - topY),
          color,
        ),
    );
    canvas.drawPath(path, _seamPaint(color, darken: 0.22, width: 1.1));

    final Paint crease = _seamPaint(color, darken: 0.13, width: 1.0);
    canvas.drawLine(Offset(86, topY + 12), const Offset(80, 166), crease);
    canvas.drawLine(Offset(114, topY + 12), const Offset(120, 166), crease);
  }

  void _drawShorts(Canvas canvas, Color color) {
    final Path path = Path()
      ..moveTo(74, 100)
      ..lineTo(126, 100)
      ..lineTo(130, 141)
      ..lineTo(104, 141)
      ..lineTo(100, 119)
      ..lineTo(96, 141)
      ..lineTo(70, 141)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = _fabricShader(const Rect.fromLTWH(70, 100, 60, 41), color),
    );
    canvas.drawPath(path, _seamPaint(color, darken: 0.22, width: 1.1));

    final Paint cuff = _seamPaint(color, darken: 0.14, width: 1.0);
    canvas.drawLine(const Offset(71, 136), const Offset(96, 136), cuff);
    canvas.drawLine(const Offset(104, 136), const Offset(129, 136), cuff);
  }

  void _drawPleatedSkirt(
    Canvas canvas,
    Color color, {
    double topY = 93,
    double hemY = 165,
  }) {
    final Path skirt = Path()
      ..moveTo(80, topY)
      ..lineTo(120, topY)
      ..quadraticBezierTo(132, (topY + hemY) * 0.5, 138, hemY)
      ..lineTo(62, hemY)
      ..quadraticBezierTo(68, (topY + hemY) * 0.5, 80, topY)
      ..close();

    canvas.drawPath(
      skirt,
      Paint()
        ..shader = _fabricShader(
          Rect.fromLTWH(62, topY, 76, hemY - topY),
          color,
        ),
    );
    canvas.drawPath(skirt, _seamPaint(color, darken: 0.22, width: 1.1));

    // High waistband & A-line pleat lines
    final Paint seam = _seamPaint(color, darken: 0.14, width: 1.05);
    canvas.drawLine(Offset(79, topY + 6), Offset(121, topY + 6), seam);
    canvas.drawLine(Offset(89, topY + 7), Offset(80, hemY - 2), seam);
    canvas.drawLine(Offset(100, topY + 7), Offset(100, hemY - 2), seam);
    canvas.drawLine(Offset(111, topY + 7), Offset(120, hemY - 2), seam);
  }

  void _drawFemaleRainPantsWithBoots(
    Canvas canvas,
    Color pantColor,
    Color bootColor,
  ) {
    // Slim tapered pants ending at mid-calf
    final Path pants = Path()
      ..moveTo(80, 96)
      ..lineTo(120, 96)
      ..lineTo(122, 140)
      ..lineTo(104, 140)
      ..lineTo(100, 116)
      ..lineTo(96, 140)
      ..lineTo(78, 140)
      ..close();
    canvas.drawPath(
      pants,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(78, 96, 44, 44),
          pantColor,
        ),
    );
    canvas.drawPath(pants, _seamPaint(pantColor, darken: 0.22, width: 1.0));

    // Glossy tall rain boots
    final Paint bootFill = Paint()
      ..shader = _fabricShader(const Rect.fromLTWH(74, 134, 52, 36), bootColor);
    final Paint bootStroke = _seamPaint(bootColor, darken: 0.26, width: 1.1);

    final Path leftBoot = Path()
      ..moveTo(78, 134)
      ..lineTo(95, 134)
      ..lineTo(95, 169)
      ..lineTo(73, 169)
      ..quadraticBezierTo(73, 162, 78, 160)
      ..close();
    final Path rightBoot = Path()
      ..moveTo(105, 134)
      ..lineTo(122, 134)
      ..lineTo(122, 160)
      ..quadraticBezierTo(127, 162, 127, 169)
      ..lineTo(105, 169)
      ..close();

    canvas.drawPath(leftBoot, bootFill);
    canvas.drawPath(rightBoot, bootFill);
    canvas.drawPath(leftBoot, bootStroke);
    canvas.drawPath(rightBoot, bootStroke);

    // Boot top collar & shine highlight
    final Paint shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(83, 139), const Offset(83, 158), shine);
    canvas.drawLine(const Offset(117, 139), const Offset(117, 158), shine);
  }

  // ---------------------------------------------------------------------------
  // Male Tops & Outerwear (Broad Shoulders, Boxy Torso, Straight Hem)
  // ---------------------------------------------------------------------------

  void _drawMaleTeeShirt(Canvas canvas, Color teeColor, Color trimColor) {
    final Path body = Path()
      ..moveTo(84, 45)
      ..quadraticBezierTo(100, 52, 116, 45)
      ..lineTo(135, 52)
      ..lineTo(151, 77)
      ..lineTo(136, 84)
      ..lineTo(127, 69)
      ..lineTo(127, 106)
      ..lineTo(73, 106)
      ..lineTo(73, 69)
      ..lineTo(64, 84)
      ..lineTo(49, 77)
      ..lineTo(65, 52)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.0);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(49, 45, 102, 61),
          teeColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(teeColor, darken: 0.20));

    final Path neck = Path()
      ..moveTo(83, 46)
      ..quadraticBezierTo(100, 57, 117, 46);
    canvas.drawPath(neck, _seamPaint(teeColor, darken: 0.22, width: 2.5));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(109, 65, 11, 12),
        const Radius.circular(1.5),
      ),
      Paint()
        ..color = trimColor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  void _drawMaleOpenCollarShirt(
    Canvas canvas,
    Color shirtColor,
    Color detailColor,
  ) {
    final Path body = Path()
      ..moveTo(84, 45)
      ..lineTo(116, 45)
      ..lineTo(135, 52)
      ..lineTo(151, 77)
      ..lineTo(136, 84)
      ..lineTo(127, 69)
      ..lineTo(127, 107)
      ..lineTo(73, 107)
      ..lineTo(73, 69)
      ..lineTo(64, 84)
      ..lineTo(49, 77)
      ..lineTo(65, 52)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.0);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(49, 45, 102, 62),
          shirtColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(shirtColor, darken: 0.20));

    final Path innerV = Path()
      ..moveTo(86, 45)
      ..lineTo(100, 64)
      ..lineTo(114, 45)
      ..close();
    canvas.drawPath(innerV, Paint()..color = const Color(0xFFF6F4EF));

    final Paint lapelFill = Paint()..color = _lighten(shirtColor, 0.08);
    final Paint lapelStroke = _seamPaint(shirtColor, darken: 0.18, width: 1.0);
    final Path leftLapel = Path()
      ..moveTo(85, 45)
      ..lineTo(78, 60)
      ..lineTo(95, 62)
      ..close();
    final Path rightLapel = Path()
      ..moveTo(115, 45)
      ..lineTo(122, 60)
      ..lineTo(105, 62)
      ..close();
    canvas.drawPath(leftLapel, lapelFill);
    canvas.drawPath(rightLapel, lapelFill);
    canvas.drawPath(leftLapel, lapelStroke);
    canvas.drawPath(rightLapel, lapelStroke);

    canvas.drawLine(
      const Offset(100, 64),
      const Offset(100, 107),
      _seamPaint(shirtColor, darken: 0.18, width: 1.1),
    );
    final Paint btn = Paint()..color = detailColor.withValues(alpha: 0.7);
    for (final double y in [72, 83, 94]) {
      canvas.drawCircle(Offset(100, y), 1.4, btn);
    }
  }

  void _drawMaleCardigan(Canvas canvas, Color cardiColor, Color innerColor) {
    final Path body = Path()
      ..moveTo(83, 45)
      ..lineTo(117, 45)
      ..lineTo(136, 53)
      ..lineTo(150, 104)
      ..lineTo(138, 106)
      ..lineTo(127, 71)
      ..lineTo(127, 108)
      ..lineTo(73, 108)
      ..lineTo(73, 71)
      ..lineTo(62, 106)
      ..lineTo(50, 104)
      ..lineTo(64, 53)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(50, 45, 100, 63),
          cardiColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(cardiColor, darken: 0.20));

    final Path innerV = Path()
      ..moveTo(85, 45)
      ..lineTo(100, 74)
      ..lineTo(115, 45)
      ..close();
    canvas.drawPath(innerV, Paint()..color = innerColor);

    final Paint rib = _seamPaint(cardiColor, darken: 0.18, width: 1.9);
    canvas.drawLine(const Offset(85, 46), const Offset(100, 75), rib);
    canvas.drawLine(const Offset(115, 46), const Offset(100, 75), rib);
    canvas.drawLine(const Offset(100, 75), const Offset(100, 108), rib);

    final Paint btn = Paint()..color = const Color(0xFF4A3B32);
    for (final double y in [80, 90, 100]) {
      canvas.drawCircle(Offset(100, y), 1.7, btn);
    }
  }

  void _drawMaleLayeredSweatshirt(
    Canvas canvas,
    Color sweatColor,
    Color shirtColor,
  ) {
    final RRect shirtHem = RRect.fromRectAndRadius(
      const Rect.fromLTWH(74, 100, 52, 11),
      const Radius.circular(2.5),
    );
    _drawCastShadow(canvas, Path()..addRRect(shirtHem), dy: 2.5);
    canvas.drawRRect(shirtHem, Paint()..color = shirtColor);
    canvas.drawRRect(
      shirtHem,
      _seamPaint(shirtColor, darken: 0.20, width: 1.0),
    );

    final Path body = Path()
      ..moveTo(83, 45)
      ..quadraticBezierTo(100, 53, 117, 45)
      ..lineTo(137, 53)
      ..lineTo(151, 103)
      ..lineTo(138, 105)
      ..lineTo(128, 71)
      ..lineTo(128, 104)
      ..lineTo(72, 104)
      ..lineTo(72, 71)
      ..lineTo(62, 105)
      ..lineTo(49, 103)
      ..lineTo(63, 53)
      ..close();

    _drawCastShadow(canvas, body, dy: 2.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(49, 45, 102, 59),
          sweatColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(sweatColor, darken: 0.22));

    final Path collar = Path()
      ..moveTo(85, 45)
      ..quadraticBezierTo(100, 55, 115, 45)
      ..quadraticBezierTo(100, 50, 85, 45)
      ..close();
    canvas.drawPath(collar, Paint()..color = shirtColor);

    final Paint seam = _seamPaint(sweatColor, darken: 0.16, width: 1.1);
    canvas.drawLine(const Offset(83, 46), const Offset(72, 71), seam);
    canvas.drawLine(const Offset(117, 46), const Offset(128, 71), seam);
    canvas.drawLine(const Offset(72, 98), const Offset(128, 98), seam);
  }

  void _drawMaleBlousonJacket(
    Canvas canvas,
    Color jacketColor,
    Color innerColor,
  ) {
    final Path body = Path()
      ..moveTo(82, 44)
      ..lineTo(118, 44)
      ..lineTo(138, 53)
      ..lineTo(151, 104)
      ..lineTo(138, 106)
      ..lineTo(128, 71)
      ..lineTo(128, 108)
      ..lineTo(72, 108)
      ..lineTo(72, 71)
      ..lineTo(62, 106)
      ..lineTo(49, 104)
      ..lineTo(62, 53)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(49, 44, 102, 64),
          jacketColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(jacketColor, darken: 0.22));

    canvas.drawRect(
      const Rect.fromLTWH(92, 46, 16, 56),
      Paint()..color = innerColor,
    );

    final Paint collarFill = Paint()..color = _lighten(jacketColor, 0.08);
    final Paint collarStroke = _seamPaint(
      jacketColor,
      darken: 0.20,
      width: 1.0,
    );
    final Path leftCollar = Path()
      ..moveTo(82, 44)
      ..lineTo(75, 56)
      ..lineTo(93, 54)
      ..close();
    final Path rightCollar = Path()
      ..moveTo(118, 44)
      ..lineTo(125, 56)
      ..lineTo(107, 54)
      ..close();
    canvas.drawPath(leftCollar, collarFill);
    canvas.drawPath(rightCollar, collarFill);
    canvas.drawPath(leftCollar, collarStroke);
    canvas.drawPath(rightCollar, collarStroke);

    final Paint detail = _seamPaint(jacketColor, darken: 0.18, width: 1.15);
    canvas.drawLine(const Offset(72, 102), const Offset(128, 102), detail);
    canvas.drawLine(const Offset(78, 85), const Offset(85, 97), detail);
    canvas.drawLine(const Offset(122, 85), const Offset(115, 97), detail);
  }

  void _drawMaleWoolCoat(Canvas canvas, Color coatColor, Color innerColor) {
    final Path coat = Path()
      ..moveTo(81, 43)
      ..lineTo(119, 43)
      ..lineTo(139, 52)
      ..lineTo(152, 109)
      ..lineTo(139, 111)
      ..lineTo(129, 72)
      ..lineTo(131, 136)
      ..lineTo(69, 136)
      ..lineTo(71, 72)
      ..lineTo(61, 111)
      ..lineTo(48, 109)
      ..lineTo(61, 52)
      ..close();

    _drawCastShadow(canvas, coat, dy: 4.0);
    canvas.drawPath(
      coat,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(48, 43, 104, 93),
          coatColor,
        ),
    );
    canvas.drawPath(coat, _seamPaint(coatColor, darken: 0.24));

    final Path innerKnit = Path()
      ..moveTo(85, 44)
      ..lineTo(115, 44)
      ..lineTo(100, 86)
      ..close();
    canvas.drawPath(innerKnit, Paint()..color = innerColor);

    final Paint lapelFill = Paint()..color = _lighten(coatColor, 0.07);
    final Paint lapelStroke = _seamPaint(coatColor, darken: 0.22, width: 1.0);
    final Path leftLapel = Path()
      ..moveTo(84, 44)
      ..lineTo(76, 65)
      ..lineTo(82, 67)
      ..lineTo(78, 73)
      ..lineTo(99, 86)
      ..close();
    final Path rightLapel = Path()
      ..moveTo(116, 44)
      ..lineTo(124, 65)
      ..lineTo(118, 67)
      ..lineTo(122, 73)
      ..lineTo(101, 86)
      ..close();
    canvas.drawPath(leftLapel, lapelFill);
    canvas.drawPath(rightLapel, lapelFill);
    canvas.drawPath(leftLapel, lapelStroke);
    canvas.drawPath(rightLapel, lapelStroke);

    final Paint seam = _seamPaint(coatColor, darken: 0.22, width: 1.15);
    canvas.drawLine(const Offset(100, 86), const Offset(100, 136), seam);
    canvas.drawLine(const Offset(76, 105), const Offset(90, 105), seam);
    canvas.drawLine(const Offset(110, 105), const Offset(124, 105), seam);

    final Paint btn = Paint()..color = _darken(coatColor, 0.34);
    canvas.drawCircle(const Offset(95, 93), 2.0, btn);
    canvas.drawCircle(const Offset(95, 107), 2.0, btn);
  }

  void _drawMaleTrenchCoat(Canvas canvas, Color coatColor, Color innerColor) {
    final Path coat = Path()
      ..moveTo(81, 43)
      ..lineTo(119, 43)
      ..lineTo(139, 52)
      ..lineTo(152, 110)
      ..lineTo(139, 112)
      ..lineTo(129, 72)
      ..lineTo(133, 141)
      ..lineTo(67, 141)
      ..lineTo(71, 72)
      ..lineTo(61, 112)
      ..lineTo(48, 110)
      ..lineTo(61, 52)
      ..close();

    _drawCastShadow(canvas, coat, dy: 4.0);
    canvas.drawPath(
      coat,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(48, 43, 104, 98),
          coatColor,
        ),
    );
    canvas.drawPath(coat, _seamPaint(coatColor, darken: 0.22));

    final Path turtleneck = Path()
      ..moveTo(87, 43)
      ..lineTo(113, 43)
      ..lineTo(100, 77)
      ..close();
    canvas.drawPath(turtleneck, Paint()..color = innerColor);

    final Paint lapelFill = Paint()..color = _lighten(coatColor, 0.08);
    final Paint lapelStroke = _seamPaint(coatColor, darken: 0.20, width: 1.0);
    final Path leftLapel = Path()
      ..moveTo(84, 43)
      ..lineTo(73, 66)
      ..lineTo(98, 77)
      ..close();
    final Path rightLapel = Path()
      ..moveTo(116, 43)
      ..lineTo(127, 66)
      ..lineTo(102, 77)
      ..close();
    canvas.drawPath(leftLapel, lapelFill);
    canvas.drawPath(rightLapel, lapelFill);
    canvas.drawPath(leftLapel, lapelStroke);
    canvas.drawPath(rightLapel, lapelStroke);

    final Paint beltFill = Paint()..color = _darken(coatColor, 0.13);
    final Paint beltStroke = _seamPaint(coatColor, darken: 0.24, width: 1.0);
    final RRect belt = RRect.fromRectAndRadius(
      const Rect.fromLTWH(71, 91, 58, 6),
      const Radius.circular(2),
    );
    canvas.drawRRect(belt, beltFill);
    canvas.drawRRect(belt, beltStroke);

    final Paint btn = Paint()..color = const Color(0xFF4B3A28);
    for (final double y in [78, 86, 105]) {
      canvas.drawCircle(Offset(93, y), 1.8, btn);
      canvas.drawCircle(Offset(107, y), 1.8, btn);
    }
  }

  void _drawMaleWinterPuffer(
    Canvas canvas,
    Color pufferColor,
    Color scarfColor, {
    required bool showSnow,
  }) {
    final Path puffer = Path()
      ..moveTo(81, 44)
      ..lineTo(119, 44)
      ..quadraticBezierTo(139, 48, 143, 61)
      ..lineTo(153, 106)
      ..lineTo(139, 109)
      ..lineTo(130, 74)
      ..lineTo(131, 117)
      ..quadraticBezierTo(100, 121, 69, 117)
      ..lineTo(70, 74)
      ..lineTo(61, 109)
      ..lineTo(47, 106)
      ..lineTo(57, 61)
      ..quadraticBezierTo(61, 48, 81, 44)
      ..close();

    _drawCastShadow(canvas, puffer, dy: 4.0);
    canvas.drawPath(
      puffer,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(47, 44, 106, 77),
          pufferColor,
        ),
    );
    canvas.drawPath(puffer, _seamPaint(pufferColor, darken: 0.22));

    final Paint quiltSeam = _seamPaint(pufferColor, darken: 0.18, width: 1.25);
    for (final double y in [69, 85, 101]) {
      canvas.drawLine(Offset(70, y), Offset(130, y), quiltSeam);
    }
    canvas.drawLine(const Offset(100, 57), const Offset(100, 118), quiltSeam);

    _drawScarf(canvas, scarfColor);
    if (showSnow) _drawSnowflakes(canvas);
  }

  void _drawMaleRainWindbreaker(Canvas canvas, Color parkaColor) {
    final RRect hood = RRect.fromRectAndRadius(
      const Rect.fromLTWH(79, 36, 42, 16),
      const Radius.circular(8),
    );
    canvas.drawRRect(hood, Paint()..color = _darken(parkaColor, 0.12));
    canvas.drawRRect(hood, _seamPaint(parkaColor, darken: 0.24, width: 1.0));

    final Path body = Path()
      ..moveTo(82, 45)
      ..lineTo(118, 45)
      ..lineTo(137, 53)
      ..lineTo(150, 105)
      ..lineTo(138, 107)
      ..lineTo(128, 72)
      ..lineTo(129, 114)
      ..lineTo(71, 114)
      ..lineTo(72, 72)
      ..lineTo(62, 107)
      ..lineTo(50, 105)
      ..lineTo(63, 53)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(50, 45, 100, 69),
          parkaColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(parkaColor, darken: 0.22));

    final Paint seam = _seamPaint(parkaColor, darken: 0.18, width: 1.15);
    canvas.drawLine(const Offset(100, 45), const Offset(100, 114), seam);
    canvas.drawRect(const Rect.fromLTWH(76, 88, 15, 13), seam);
    canvas.drawRect(const Rect.fromLTWH(109, 88, 15, 13), seam);
  }

  // ---------------------------------------------------------------------------
  // Female Tops & Outerwear (Sloped Shoulders, Cinched Waist, Cropped/Flared)
  // ---------------------------------------------------------------------------

  void _drawFemaleCroppedTee(Canvas canvas, Color teeColor, Color trimColor) {
    final Path body = Path()
      ..moveTo(87, 49)
      ..quadraticBezierTo(100, 58, 113, 49)
      ..lineTo(128, 55)
      ..lineTo(143, 74)
      ..lineTo(131, 80)
      ..lineTo(122, 69)
      ..lineTo(120, 95)
      ..lineTo(80, 95)
      ..lineTo(78, 69)
      ..lineTo(69, 80)
      ..lineTo(57, 74)
      ..lineTo(72, 55)
      ..close();

    _drawCastShadow(canvas, body, dy: 2.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(const Rect.fromLTWH(57, 49, 86, 46), teeColor),
    );
    canvas.drawPath(body, _seamPaint(teeColor, darken: 0.20));

    // Scoop neckline rib & vertical ribbed texture
    final Path neck = Path()
      ..moveTo(86, 50)
      ..quadraticBezierTo(100, 62, 114, 50);
    canvas.drawPath(neck, _seamPaint(teeColor, darken: 0.22, width: 2.1));

    final Paint rib = Paint()
      ..color = trimColor.withValues(alpha: 0.14)
      ..strokeWidth = 0.9;
    for (final double x in [88, 94, 100, 106, 112]) {
      canvas.drawLine(Offset(x, 63), Offset(x, 93), rib);
    }
  }

  void _drawFemaleBlouse(Canvas canvas, Color blouseColor, Color detailColor) {
    final Path body = Path()
      ..moveTo(87, 47)
      ..lineTo(113, 47)
      ..quadraticBezierTo(131, 51, 144, 74)
      ..lineTo(132, 80)
      ..lineTo(122, 69)
      ..lineTo(120, 95)
      ..lineTo(80, 95)
      ..lineTo(78, 69)
      ..lineTo(68, 80)
      ..lineTo(56, 74)
      ..quadraticBezierTo(69, 51, 87, 47)
      ..close();

    _drawCastShadow(canvas, body, dy: 2.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(56, 47, 88, 48),
          blouseColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(blouseColor, darken: 0.20));

    // Rounded Peter Pan collar & pearl buttons
    final Paint collarFill = Paint()..color = const Color(0xFFFAF8F4);
    final Paint collarStroke = _seamPaint(
      blouseColor,
      darken: 0.20,
      width: 1.0,
    );
    final Path leftCollar = Path()
      ..moveTo(88, 47)
      ..quadraticBezierTo(82, 57, 99, 58)
      ..lineTo(100, 52)
      ..close();
    final Path rightCollar = Path()
      ..moveTo(112, 47)
      ..quadraticBezierTo(118, 57, 101, 58)
      ..lineTo(100, 52)
      ..close();
    canvas.drawPath(leftCollar, collarFill);
    canvas.drawPath(rightCollar, collarFill);
    canvas.drawPath(leftCollar, collarStroke);
    canvas.drawPath(rightCollar, collarStroke);

    canvas.drawLine(
      const Offset(100, 58),
      const Offset(100, 95),
      _seamPaint(blouseColor, darken: 0.16, width: 1.0),
    );
    final Paint pearl = Paint()..color = detailColor.withValues(alpha: 0.72);
    for (final double y in [65, 75, 85]) {
      canvas.drawCircle(Offset(100, y), 1.5, pearl);
    }
  }

  void _drawFemaleCroppedCardigan(
    Canvas canvas,
    Color cardiColor,
    Color innerColor,
  ) {
    final Path body = Path()
      ..moveTo(86, 47)
      ..lineTo(114, 47)
      ..lineTo(130, 54)
      ..lineTo(143, 100)
      ..lineTo(132, 102)
      ..lineTo(122, 70)
      ..lineTo(120, 95)
      ..lineTo(80, 95)
      ..lineTo(78, 70)
      ..lineTo(68, 102)
      ..lineTo(57, 100)
      ..lineTo(70, 54)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.0);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(57, 47, 86, 55),
          cardiColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(cardiColor, darken: 0.20));

    final Path innerV = Path()
      ..moveTo(88, 47)
      ..lineTo(100, 68)
      ..lineTo(112, 47)
      ..close();
    canvas.drawPath(innerV, Paint()..color = innerColor);

    final Paint rib = _seamPaint(cardiColor, darken: 0.18, width: 1.7);
    canvas.drawLine(const Offset(88, 48), const Offset(100, 69), rib);
    canvas.drawLine(const Offset(112, 48), const Offset(100, 69), rib);
    canvas.drawLine(const Offset(100, 69), const Offset(100, 95), rib);

    // Gold/pearl buttons
    final Paint goldBtn = Paint()..color = const Color(0xFFD4AF37);
    for (final double y in [74, 83, 91]) {
      canvas.drawCircle(Offset(100, y), 1.8, goldBtn);
    }
  }

  void _drawFemaleSweatshirt(
    Canvas canvas,
    Color sweatColor,
    Color collarColor,
  ) {
    final Path body = Path()
      ..moveTo(86, 48)
      ..quadraticBezierTo(100, 56, 114, 48)
      ..quadraticBezierTo(131, 52, 144, 98)
      ..lineTo(132, 100)
      ..lineTo(122, 70)
      ..lineTo(120, 95)
      ..lineTo(80, 95)
      ..lineTo(78, 70)
      ..lineTo(68, 100)
      ..lineTo(56, 98)
      ..quadraticBezierTo(69, 52, 86, 48)
      ..close();

    _drawCastShadow(canvas, body, dy: 2.5);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(56, 48, 88, 52),
          sweatColor,
        ),
    );
    canvas.drawPath(body, _seamPaint(sweatColor, darken: 0.22));

    // Pointed white blouse collar layered over crewneck
    final Paint collarFill = Paint()..color = collarColor;
    final Paint collarStroke = _seamPaint(
      collarColor,
      darken: 0.22,
      width: 0.9,
    );
    final Path leftCollar = Path()
      ..moveTo(88, 48)
      ..lineTo(81, 60)
      ..lineTo(99, 58)
      ..close();
    final Path rightCollar = Path()
      ..moveTo(112, 48)
      ..lineTo(119, 60)
      ..lineTo(101, 58)
      ..close();
    canvas.drawPath(leftCollar, collarFill);
    canvas.drawPath(rightCollar, collarFill);
    canvas.drawPath(leftCollar, collarStroke);
    canvas.drawPath(rightCollar, collarStroke);

    canvas.drawLine(
      const Offset(80, 90),
      const Offset(120, 90),
      _seamPaint(sweatColor, darken: 0.16, width: 1.1),
    );
  }

  void _drawFemaleTweedJacket(
    Canvas canvas,
    Color jacketColor,
    Color innerColor,
  ) {
    final Path body = Path()
      ..moveTo(86, 47)
      ..lineTo(114, 47)
      ..lineTo(130, 54)
      ..lineTo(143, 100)
      ..lineTo(132, 102)
      ..lineTo(122, 69)
      ..lineTo(121, 96)
      ..lineTo(79, 96)
      ..lineTo(78, 69)
      ..lineTo(68, 102)
      ..lineTo(57, 100)
      ..lineTo(70, 54)
      ..close();

    _drawCastShadow(canvas, body, dy: 3.0);
    canvas.drawPath(
      body,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(57, 47, 86, 55),
          jacketColor,
        ),
    );

    // Contrasting braided tweed trim along collar, center & pockets
    final Paint braid = Paint()
      ..color = innerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(body, braid);
    canvas.drawLine(const Offset(100, 53), const Offset(100, 96), braid);

    // Patch pockets & gold buttons
    canvas.drawRect(const Rect.fromLTWH(82, 77, 11, 10), braid);
    canvas.drawRect(const Rect.fromLTWH(107, 77, 11, 10), braid);

    final Paint goldBtn = Paint()..color = const Color(0xFFE0B84C);
    for (final double y in [61, 72, 83, 91]) {
      canvas.drawCircle(Offset(100, y), 1.8, goldBtn);
    }
  }

  void _drawFemaleBeltedTrench(
    Canvas canvas,
    Color coatColor,
    Color innerColor,
  ) {
    // Cinched waist at y=88, flaring into A-line skirt hem
    final Path coat = Path()
      ..moveTo(85, 44)
      ..lineTo(115, 44)
      ..lineTo(131, 52)
      ..lineTo(144, 104)
      ..lineTo(133, 106)
      ..lineTo(123, 71)
      ..lineTo(122, 89)
      ..quadraticBezierTo(132, 116, 139, 144)
      ..lineTo(61, 144)
      ..quadraticBezierTo(68, 116, 78, 89)
      ..lineTo(77, 71)
      ..lineTo(67, 106)
      ..lineTo(56, 104)
      ..lineTo(69, 52)
      ..close();

    _drawCastShadow(canvas, coat, dy: 3.5);
    canvas.drawPath(
      coat,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(56, 44, 88, 100),
          coatColor,
        ),
    );
    canvas.drawPath(coat, _seamPaint(coatColor, darken: 0.22));

    final Path turtleneck = Path()
      ..moveTo(90, 44)
      ..lineTo(110, 44)
      ..lineTo(100, 74)
      ..close();
    canvas.drawPath(turtleneck, Paint()..color = innerColor);

    final Paint lapelFill = Paint()..color = _lighten(coatColor, 0.08);
    final Paint lapelStroke = _seamPaint(coatColor, darken: 0.20, width: 1.0);
    final Path leftLapel = Path()
      ..moveTo(87, 44)
      ..lineTo(78, 65)
      ..lineTo(98, 74)
      ..close();
    final Path rightLapel = Path()
      ..moveTo(113, 44)
      ..lineTo(122, 65)
      ..lineTo(102, 74)
      ..close();
    canvas.drawPath(leftLapel, lapelFill);
    canvas.drawPath(rightLapel, lapelFill);
    canvas.drawPath(leftLapel, lapelStroke);
    canvas.drawPath(rightLapel, lapelStroke);

    // Tied waist belt + ribbon sash
    final Paint beltFill = Paint()..color = _darken(coatColor, 0.14);
    final Paint beltStroke = _seamPaint(coatColor, darken: 0.24, width: 1.0);
    final RRect belt = RRect.fromRectAndRadius(
      const Rect.fromLTWH(77, 86, 46, 6),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(belt, beltFill);
    canvas.drawRRect(belt, beltStroke);

    final Path beltTie = Path()
      ..moveTo(92, 91)
      ..lineTo(85, 114)
      ..lineTo(92, 115)
      ..lineTo(97, 92)
      ..close();
    canvas.drawPath(beltTie, beltFill);
    canvas.drawPath(beltTie, beltStroke);
  }

  void _drawFemaleBeltedWoolCoat(
    Canvas canvas,
    Color coatColor,
    Color innerColor,
  ) {
    final Path coat = Path()
      ..moveTo(85, 44)
      ..lineTo(115, 44)
      ..lineTo(131, 52)
      ..lineTo(144, 104)
      ..lineTo(133, 106)
      ..lineTo(123, 71)
      ..lineTo(122, 88)
      ..quadraticBezierTo(131, 114, 137, 141)
      ..lineTo(63, 141)
      ..quadraticBezierTo(69, 114, 78, 88)
      ..lineTo(77, 71)
      ..lineTo(67, 106)
      ..lineTo(56, 104)
      ..lineTo(69, 52)
      ..close();

    _drawCastShadow(canvas, coat, dy: 3.5);
    canvas.drawPath(
      coat,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(56, 44, 88, 97),
          coatColor,
        ),
    );
    canvas.drawPath(coat, _seamPaint(coatColor, darken: 0.24));

    final Path innerKnit = Path()
      ..moveTo(89, 44)
      ..lineTo(111, 44)
      ..lineTo(100, 78)
      ..close();
    canvas.drawPath(innerKnit, Paint()..color = innerColor);

    // Soft shawl/notched lapel
    final Paint lapelFill = Paint()..color = _lighten(coatColor, 0.08);
    final Paint lapelStroke = _seamPaint(coatColor, darken: 0.22, width: 1.0);
    final Path leftLapel = Path()
      ..moveTo(87, 44)
      ..quadraticBezierTo(78, 60, 82, 68)
      ..lineTo(99, 78)
      ..close();
    final Path rightLapel = Path()
      ..moveTo(113, 44)
      ..quadraticBezierTo(122, 60, 118, 68)
      ..lineTo(101, 78)
      ..close();
    canvas.drawPath(leftLapel, lapelFill);
    canvas.drawPath(rightLapel, lapelFill);
    canvas.drawPath(leftLapel, lapelStroke);
    canvas.drawPath(rightLapel, lapelStroke);

    // Waist sash belt
    final Paint sashFill = Paint()..color = _darken(coatColor, 0.14);
    final Paint sashStroke = _seamPaint(coatColor, darken: 0.26, width: 1.0);
    final RRect sash = RRect.fromRectAndRadius(
      const Rect.fromLTWH(77, 85, 46, 6),
      const Radius.circular(3),
    );
    canvas.drawRRect(sash, sashFill);
    canvas.drawRRect(sash, sashStroke);

    final Path tie = Path()
      ..moveTo(103, 90)
      ..lineTo(109, 113)
      ..lineTo(115, 111)
      ..lineTo(108, 90)
      ..close();
    canvas.drawPath(tie, sashFill);
    canvas.drawPath(tie, sashStroke);
  }

  void _drawFemaleCroppedPuffer(
    Canvas canvas,
    Color pufferColor,
    Color scarfColor, {
    required bool showSnow,
  }) {
    final Path puffer = Path()
      ..moveTo(85, 46)
      ..lineTo(115, 46)
      ..quadraticBezierTo(132, 50, 136, 62)
      ..lineTo(145, 100)
      ..lineTo(133, 102)
      ..lineTo(124, 72)
      ..lineTo(123, 101)
      ..quadraticBezierTo(100, 105, 77, 101)
      ..lineTo(76, 72)
      ..lineTo(67, 102)
      ..lineTo(55, 100)
      ..lineTo(64, 62)
      ..quadraticBezierTo(68, 50, 85, 46)
      ..close();

    _drawCastShadow(canvas, puffer, dy: 3.5);
    canvas.drawPath(
      puffer,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(55, 46, 90, 59),
          pufferColor,
        ),
    );
    canvas.drawPath(puffer, _seamPaint(pufferColor, darken: 0.22));

    final Paint quiltSeam = _seamPaint(pufferColor, darken: 0.18, width: 1.2);
    canvas.drawLine(const Offset(76, 69), const Offset(124, 69), quiltSeam);
    canvas.drawLine(const Offset(77, 85), const Offset(123, 85), quiltSeam);
    canvas.drawLine(const Offset(100, 56), const Offset(100, 102), quiltSeam);

    _drawScarf(canvas, scarfColor);
    if (showSnow) _drawSnowflakes(canvas);
  }

  void _drawFemaleRainCoat(Canvas canvas, Color parkaColor) {
    final RRect hood = RRect.fromRectAndRadius(
      const Rect.fromLTWH(82, 37, 36, 15),
      const Radius.circular(8),
    );
    canvas.drawRRect(hood, Paint()..color = _darken(parkaColor, 0.12));
    canvas.drawRRect(hood, _seamPaint(parkaColor, darken: 0.24, width: 1.0));

    // A-line flared rain coat silhouette
    final Path coat = Path()
      ..moveTo(85, 46)
      ..lineTo(115, 46)
      ..lineTo(131, 53)
      ..lineTo(143, 101)
      ..lineTo(132, 103)
      ..lineTo(123, 71)
      ..lineTo(135, 124)
      ..lineTo(65, 124)
      ..lineTo(77, 71)
      ..lineTo(68, 103)
      ..lineTo(57, 101)
      ..lineTo(69, 53)
      ..close();

    _drawCastShadow(canvas, coat, dy: 3.5);
    canvas.drawPath(
      coat,
      Paint()
        ..shader = _fabricShader(
          const Rect.fromLTWH(57, 46, 86, 78),
          parkaColor,
        ),
    );
    canvas.drawPath(coat, _seamPaint(parkaColor, darken: 0.22));

    final Paint seam = _seamPaint(parkaColor, darken: 0.18, width: 1.15);
    canvas.drawLine(const Offset(100, 46), const Offset(100, 124), seam);
    canvas.drawLine(const Offset(76, 84), const Offset(124, 84), seam);
  }

  // ---------------------------------------------------------------------------
  // Shared Accessories & Weather Effects
  // ---------------------------------------------------------------------------

  void _drawScarf(Canvas canvas, Color scarfColor) {
    final Paint scarfFill = Paint()..color = scarfColor;
    final Paint scarfStroke = _seamPaint(scarfColor, darken: 0.18, width: 1.0);

    final Path scarfTail = Path()
      ..moveTo(103, 53)
      ..lineTo(115, 53)
      ..lineTo(117, 92)
      ..lineTo(104, 92)
      ..close();
    _drawCastShadow(canvas, scarfTail, dy: 2.0);
    canvas.drawPath(scarfTail, scarfFill);
    canvas.drawPath(scarfTail, scarfStroke);

    final RRect scarfNeck = RRect.fromRectAndRadius(
      const Rect.fromLTWH(80, 43, 40, 13),
      const Radius.circular(6),
    );
    canvas.drawRRect(scarfNeck, scarfFill);
    canvas.drawRRect(scarfNeck, scarfStroke);
  }

  void _drawKnitBeanie(Canvas canvas, Color color) {
    final Paint fill = Paint()..color = color;
    final Paint stroke = _seamPaint(color, darken: 0.22, width: 1.0);

    // Pom-pom
    canvas.drawCircle(const Offset(100, 21), 4.2, fill);
    canvas.drawCircle(const Offset(100, 21), 4.2, stroke);

    // Beanie dome & folded cuff
    final Path dome = Path()
      ..addArc(
        Rect.fromCenter(center: const Offset(100, 35), width: 28, height: 22),
        math.pi,
        math.pi,
      )
      ..close();
    canvas.drawPath(dome, fill);
    canvas.drawPath(dome, stroke);

    final RRect cuff = RRect.fromRectAndRadius(
      const Rect.fromLTWH(85, 33, 30, 6),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(cuff, Paint()..color = _lighten(color, 0.08));
    canvas.drawRRect(cuff, stroke);
  }

  void _drawSnowflakes(Canvas canvas) {
    final Paint snow = Paint()
      ..color = const Color(0xFF7CA7D9).withValues(alpha: 0.78);
    for (final (Offset pos, double r) in const [
      (Offset(42, 48), 3.0),
      (Offset(156, 56), 3.4),
      (Offset(38, 92), 2.4),
      (Offset(160, 98), 2.6),
    ]) {
      canvas.drawCircle(pos, r, snow);
    }
  }

  void _drawSunglasses(Canvas canvas, Offset center, Color color) {
    final Paint frame = Paint()..color = color;
    final Paint lensHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final RRect leftLens = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx - 9, center.dy),
        width: 14,
        height: 9,
      ),
      const Radius.circular(3),
    );
    final RRect rightLens = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx + 9, center.dy),
        width: 14,
        height: 9,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(leftLens, frame);
    canvas.drawRRect(rightLens, frame);
    canvas.drawLine(
      Offset(center.dx - 2, center.dy - 1.5),
      Offset(center.dx + 2, center.dy - 1.5),
      Paint()
        ..color = color
        ..strokeWidth = 2.0,
    );
    canvas.drawLine(
      Offset(center.dx - 13, center.dy - 2),
      Offset(center.dx - 9, center.dy + 2),
      lensHighlight,
    );
    canvas.drawLine(
      Offset(center.dx + 5, center.dy - 2),
      Offset(center.dx + 9, center.dy + 2),
      lensHighlight,
    );
  }

  void _drawUmbrella(Canvas canvas, Offset center, Color color) {
    final Path canopy = Path()
      ..addArc(
        Rect.fromCenter(center: center, width: 38, height: 26),
        math.pi,
        math.pi,
      )
      ..close();
    canvas.drawPath(canopy, Paint()..color = color.withValues(alpha: 0.88));
    canvas.drawPath(canopy, _seamPaint(color, darken: 0.22, width: 1.0));

    final Paint shaft = Paint()
      ..color = _darken(color, 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - 15),
      Offset(center.dx, center.dy + 16),
      shaft,
    );
    canvas.drawArc(
      Rect.fromLTWH(center.dx - 6, center.dy + 13, 6, 6),
      0,
      math.pi,
      false,
      shaft,
    );
  }

  void _drawRaindrops(Canvas canvas, Color color) {
    final Paint drop = Paint()
      ..color = color.withValues(alpha: 0.62)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    for (final Offset p in const [
      Offset(36, 36),
      Offset(46, 54),
      Offset(158, 108),
      Offset(166, 132),
    ]) {
      canvas.drawLine(p, Offset(p.dx - 3.5, p.dy + 9), drop);
    }
  }

  bool _samePalette(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool shouldRepaint(covariant _OutfitIllustrationPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.gender != gender ||
        oldDelegate.accentColor != accentColor ||
        !_samePalette(oldDelegate.palette, palette);
  }
}
