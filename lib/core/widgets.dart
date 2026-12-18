import 'package:flutter/material.dart';
import '../features/maintenance/domain/maintenance_record.dart';
import 'theme.dart';

extension DueColors on DueStatus {
  Color get fg => switch (this) {
        DueStatus.ok => const Color(0xFF15803D),
        DueStatus.soon => const Color(0xFFB45309),
        DueStatus.overdue => const Color(0xFFB91C1C),
      };
  Color get bg => switch (this) {
        DueStatus.ok => const Color(0xFFDCFCE7),
        DueStatus.soon => const Color(0xFFFDE8C8),
        DueStatus.overdue => const Color(0xFFFEE2E2),
      };
  Color get bar => switch (this) {
        DueStatus.ok => const Color(0xFF0F8A6D),
        DueStatus.soon => const Color(0xFFD98E04),
        DueStatus.overdue => const Color(0xFFDC2626),
      };
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.line),
        ),
        child: child,
      );
}

class StatusChip extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  const StatusChip(this.text, {super.key, required this.fg, required this.bg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

/// رسمة العربية (بدل صورة) - بتترسم بالكود عشان ما نحتاجش assets.
class CarArt extends StatelessWidget {
  final double width;
  const CarArt({super.key, this.width = 120});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 70 / 192,
        child: CustomPaint(painter: _CarPainter()),
      );
}

class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 192);
    final dash = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    for (double x = 0; x < 192; x += 8) {
      c.drawLine(Offset(x, 68), Offset(x + 4, 68), dash);
    }
    c.drawPath(
      Path()
        ..moveTo(168, 38)
        ..lineTo(190, 28)
        ..lineTo(190, 54)
        ..close(),
      Paint()..color = const Color(0x40FFE9A8),
    );
    final teal = Paint()..color = C.teal;
    c.drawPath(
      Path()
        ..moveTo(34, 32)
        ..lineTo(54, 12)
        ..lineTo(108, 12)
        ..lineTo(134, 32)
        ..close(),
      teal,
    );
    c.drawRRect(RRect.fromLTRBR(0, 30, 168, 58, const Radius.circular(10)), teal);
    c.drawRRect(
        RRect.fromLTRBR(164, 38, 172, 44, const Radius.circular(2)), Paint()..color = const Color(0xFFFFD166));
    for (final x in [38.0, 128.0]) {
      c.drawCircle(Offset(x, 58), 11, Paint()..color = Colors.white);
      c.drawCircle(Offset(x, 58), 7, Paint()..color = C.navy);
      c.drawCircle(Offset(x, 58), 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
