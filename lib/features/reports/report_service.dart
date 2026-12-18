import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/format.dart';
import '../cars/domain/car.dart';
import '../maintenance/domain/maintenance_record.dart';
import '../maintenance/domain/prediction.dart';

/// تقرير حالة العربية PDF (مفيد عند البيع). النصوص ASCII عشان الخط الافتراضي.
class ReportService {
  static Future<Uint8List> build({
    required Car car,
    required List<MaintenanceRecord> records,
    required List<Prediction> predictions,
  }) async {
    final df = DateFormat('dd/MM/yyyy');
    final doc = pw.Document();

    pw.Widget cell(String t, {bool bold = false}) => pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(t,
              style: pw.TextStyle(fontSize: 10, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        );

    pw.Widget table(List<String> head, List<List<String>> rows) => pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [for (final h in head) cell(h, bold: true)],
            ),
            for (final r in rows) pw.TableRow(children: [for (final c in r) cell(c)]),
          ],
        );

    pw.Widget h2(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
          child: pw.Text(t, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        );

    final total = records.fold<double>(0, (a, r) => a + r.cost);
    final sorted = [...records]..sort((a, b) => b.date.compareTo(a.date));
    String riskLabel(Risk r) => switch (r) { Risk.high => 'High', Risk.medium => 'Medium', Risk.low => 'Low' };

    doc.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text('AutoCare AI - Vehicle report', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text('Generated on ${df.format(DateTime.now())}'),
          h2('Vehicle'),
          pw.Text('${car.title} (${car.year})'),
          pw.Text('Odometer: ${fmtNum(car.odometerKm)} km'),
          pw.Text('Total maintenance cost: EGP ${fmtNum(total)}'),
          h2('Maintenance history'),
          if (sorted.isEmpty)
            pw.Text('No records.')
          else
            table(
              ['Date', 'Service', 'Odometer (km)', 'Cost (EGP)'],
              [for (final r in sorted) [df.format(r.date), r.type.label, fmtNum(r.odometerKm), fmtNum(r.cost)]],
            ),
          h2('Predicted risks (rule-based estimate)'),
          table(
            ['Service', 'Risk', 'Probability', 'Est. cost (EGP)'],
            [
              for (final p in predictions)
                [p.type.label, riskLabel(p.risk), '${(p.probability * 100).round()}%', fmtNum(p.estCost)]
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }
}
