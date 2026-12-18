import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/app_localizations.dart';
import '../../core/widgets.dart';
import '../maintenance/domain/maintenance_record.dart';

/// بيانات تجريبية (Mock) بتتغير كل ثانية.
/// لما تربط جهاز OBD-II حقيقي (flutter_blue_plus) بدّل الـ Timer بـ Stream من الجهاز.
class ObdScreen extends StatefulWidget {
  const ObdScreen({super.key});
  @override
  State<ObdScreen> createState() => _ObdScreenState();
}

class _ObdScreenState extends State<ObdScreen> {
  final _rnd = Random();
  Timer? _t;
  int rpm = 2150, speed = 62;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        rpm = 2150 + _rnd.nextInt(121) - 60;
        speed = 62 + _rnd.nextInt(7) - 3;
      });
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Widget _tile(String label, String value, String unit) => Expanded(
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: C.muted)),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.navy)),
                  const SizedBox(width: 4),
                  Text(unit, style: const TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(context.tr('Live OBD'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.navy)),
            ),
            StatusChip(context.tr('Connected'), fg: DueStatus.ok.fg, bg: DueStatus.ok.bg),
          ],
        ),
        const SizedBox(height: 14),
        Row(children: [_tile(context.tr('RPM'), fmtNum(rpm), ''), const SizedBox(width: 10), _tile(context.tr('Speed'), '$speed', 'km/h')]),
        const SizedBox(height: 10),
        Row(children: [_tile(context.tr('Coolant'), '88', '°C'), const SizedBox(width: 10), _tile(context.tr('Battery'), '13.8', 'V')]),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusChip('P0301', fg: DueStatus.overdue.fg, bg: DueStatus.overdue.bg),
              const SizedBox(height: 8),
              Text(context.tr('Cylinder 1 misfire detected'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.navy)),
              const SizedBox(height: 2),
              Text(context.tr('Have the spark plug and ignition coil inspected'),
                  style: TextStyle(fontSize: 12, color: C.muted)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD9F5EF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFA7E6DA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('AI insight'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: C.btn)),
              SizedBox(height: 4),
              Text(context.tr('This misfire pattern appeared 3 times this week. Book an inspection soon.'),
                  style: TextStyle(fontSize: 13, color: C.navy)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(context.tr('Demo data — connect an OBD-II adapter to see real readings.'),
            style: TextStyle(fontSize: 11, color: C.muted)),
      ],
    );
  }
}
