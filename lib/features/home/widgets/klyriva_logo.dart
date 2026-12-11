import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Premium, distinctive incognito-inspired logo for Klyriva.
///
/// Concept:
/// - A mysterious, intelligent incognito silhouette beneath a stylish hat.
/// - An elegant deep shadow concealing subtle, glowing spectacles of discovery.
/// - Integrated seamlessly with clean document/page geometry.
/// - Communicates privacy, discovery, intelligence, and document exploration.
class KlyrivaLogo extends StatelessWidget {
  final double size;
  final bool isBadged;

  const KlyrivaLogo({
    super.key,
    this.size = 38.0,
    this.isBadged = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget icon = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _IncognitoDocumentLogoPainter(),
      ),
    );

    if (!isBadged) return icon;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.logoBadgeGradient,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(
          color: const Color(0x33818CF8),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F1E1B4B),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: icon,
    );
  }
}

class _IncognitoDocumentLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Stylized Document Silhouette (Folded sheet in the background)
    final docPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x33818CF8), Color(0x116366F1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final docBorderPaint = Paint()
      ..color = const Color(0x44A5B4FC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035;

    final docPath = Path();
    final docL = w * 0.22;
    final docR = w * 0.78;
    final docT = h * 0.20;
    final docB = h * 0.88;
    final fold = w * 0.16;

    docPath.moveTo(docL, docT);
    docPath.lineTo(docR - fold, docT);
    docPath.lineTo(docR, docT + fold);
    docPath.lineTo(docR, docB - w * 0.08);
    docPath.quadraticBezierTo(docR, docB, docR - w * 0.08, docB);
    docPath.lineTo(docL + w * 0.08, docB);
    docPath.quadraticBezierTo(docL, docB, docL, docB - w * 0.08);
    docPath.close();

    canvas.drawPath(docPath, docPaint);
    canvas.drawPath(docPath, docBorderPaint);

    // Document Fold Corner Accent
    final foldPath = Path();
    foldPath.moveTo(docR - fold, docT);
    foldPath.lineTo(docR - fold, docT + fold);
    foldPath.lineTo(docR, docT + fold);
    foldPath.close();
    canvas.drawPath(
      foldPath,
      Paint()..color = const Color(0x55C7D2FE),
    );

    // 2. Incognito Character Shadow (Behind hat brim)
    final shadowPaint = Paint()
      ..color = const Color(0xFF0F0E26)
      ..style = PaintingStyle.fill;

    final faceCenter = Offset(w * 0.50, h * 0.58);
    final faceRect = Rect.fromCenter(
      center: faceCenter,
      width: w * 0.52,
      height: h * 0.38,
    );
    canvas.drawOval(faceRect, shadowPaint);

    // 3. Glowing Intelligent Glasses / Spectacles in the shadow
    final glassesGlowPaint = Paint()
      ..color = const Color(0x55818CF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06;

    final glassesPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;

    final lensY = h * 0.61;
    final lensWidth = w * 0.13;
    final lensHeight = h * 0.075;

    // Left lens
    final leftRect = Rect.fromCenter(
      center: Offset(w * 0.38, lensY),
      width: lensWidth,
      height: lensHeight,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(leftRect, Radius.circular(w * 0.02)), glassesGlowPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(leftRect, Radius.circular(w * 0.02)), glassesPaint);

    // Right lens
    final rightRect = Rect.fromCenter(
      center: Offset(w * 0.62, lensY),
      width: lensWidth,
      height: lensHeight,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(rightRect, Radius.circular(w * 0.02)), glassesGlowPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(rightRect, Radius.circular(w * 0.02)), glassesPaint);

    // Spectacle bridge
    canvas.drawLine(
      Offset(w * 0.445, lensY),
      Offset(w * 0.555, lensY),
      glassesPaint,
    );

    // Luminous lens glint (intelligence / discovery indicator)
    final glintPaint = Paint()
      ..color = const Color(0xFFC7D2FE)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.36, lensY - h * 0.012), w * 0.02, glintPaint);
    canvas.drawCircle(Offset(w * 0.60, lensY - h * 0.012), w * 0.02, glintPaint);

    // 4. Stylish Fedora Hat (Crown, Brim, and Ribbon)
    final hatCrownPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF2E2A68), Color(0xFF1E1B4B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Crown Path with center crease
    final crownPath = Path();
    final crownWBottom = w * 0.44;
    final crownWTop = w * 0.36;
    final crownBottomY = h * 0.49;
    final crownTopY = h * 0.28;

    crownPath.moveTo(w * 0.50 - crownWBottom / 2, crownBottomY);
    crownPath.lineTo(w * 0.50 - crownWTop / 2, crownTopY);
    // Crease dip on crown
    crownPath.quadraticBezierTo(
      w * 0.50,
      crownTopY + (h * 0.04),
      w * 0.50 + crownWTop / 2,
      crownTopY,
    );
    crownPath.lineTo(w * 0.50 + crownWBottom / 2, crownBottomY);
    crownPath.close();
    canvas.drawPath(crownPath, hatCrownPaint);

    // Hat Ribbon (Violet accent)
    final ribbonPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF818CF8), Color(0xFFC084FC)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final ribbonPath = Path();
    final ribbonH = h * 0.055;
    ribbonPath.moveTo(w * 0.50 - crownWBottom / 2, crownBottomY);
    ribbonPath.lineTo(w * 0.50 - (crownWBottom * 0.94) / 2, crownBottomY - ribbonH);
    ribbonPath.lineTo(w * 0.50 + (crownWBottom * 0.94) / 2, crownBottomY - ribbonH);
    ribbonPath.lineTo(w * 0.50 + crownWBottom / 2, crownBottomY);
    ribbonPath.close();
    canvas.drawPath(ribbonPath, ribbonPaint);

    // Hat Brim (Sleek angled curve with depth)
    final brimY = crownBottomY;
    final brimW = w * 0.68;
    final brimH = h * 0.085;

    canvas.save();
    canvas.translate(w * 0.50, brimY);
    canvas.rotate(-0.04); // subtle confident tilt

    final brimRect = Rect.fromCenter(
      center: Offset.zero,
      width: brimW,
      height: brimH,
    );
    final brimPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF4338CA), Color(0xFF1E1B4B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(brimRect)
      ..style = PaintingStyle.fill;

    canvas.drawOval(brimRect, brimPaint);

    // Subtle edge highlight on top rim of brim
    final brimEdgePaint = Paint()
      ..color = const Color(0x66C7D2FE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025;
    canvas.drawArc(brimRect, 3.14, 3.14, false, brimEdgePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
