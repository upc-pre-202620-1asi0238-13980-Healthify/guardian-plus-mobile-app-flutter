import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter/services.dart' show rootBundle;
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_filter.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_signs_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/health_report_labels.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

const _margin = 40.0;

// Widths of "Signo vital · Promedio · Mín · Máx · Lecturas · Fuera de rango · Estabilidad", adding up to the
// content width of an A4 page (595 − 2 × 40 points)
const _columnWidths = [118.0, 100.0, 55.0, 62.0, 52.0, 68.0, 60.0];

const _columnTitles = ['Signo vital', 'Promedio', 'Mín', 'Máx', 'Lecturas', 'Fuera de rango', 'Estabilidad'];

PdfColor _pdfColor(Color color) => PdfColor.fromInt(color.toARGB32());

final _primary = _pdfColor(GuardianColors.primary);
final _foreground = _pdfColor(GuardianColors.neutralForeground);
final _muted = _pdfColor(GuardianColors.mutedForeground);
final _border = _pdfColor(GuardianColors.border);
final _neutralMuted = _pdfColor(GuardianColors.neutralMuted);
final _warning = _pdfColor(GuardianColors.onNoticeContainer);
final _destructive = _pdfColor(GuardianColors.destructive);

/// The file name the record is shared with: "expediente-2026-11-01-2026-11-30.pdf".
String healthReportFileName(HealthReport report) {
  String date(DateTime day) => day.toIso8601String().substring(0, 10);
  return 'expediente-${date(report.periodStart)}-${date(report.periodEnd)}.pdf';
}

/// Draws the vital sign record of a report on one A4 page, in the app's palette and typefaces, with only the
/// [metrics] chosen.
Future<Uint8List> buildHealthReportPdf({
  required HealthReport report,
  required String careRecipientName,
  Set<VitalSignType>? metrics,
}) async {
  final included = metrics ?? displayedVitalTypes.toSet();
  final rows = report.summaryRows.where((row) => included.contains(row.type)).toList();
  final fonts = await _PdfFonts.load();
  final document = pw.Document(title: 'Expediente de signos vitales', author: 'Guardian+');
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      theme: pw.ThemeData.withFont(base: fonts.body, bold: fonts.bodyBold),
      build: (context) => _page(report, careRecipientName, rows, fonts),
    ),
  );
  return document.save();
}

typedef ShareHealthReport = Future<void> Function({
  required HealthReport report,
  required String careRecipientName,
  Set<VitalSignType>? metrics,
});

/// Builds the PDF and opens the share sheet with it, so it can be sent, saved to Drive or opened in a viewer.
Future<void> shareHealthReportPdf({
  required HealthReport report,
  required String careRecipientName,
  Set<VitalSignType>? metrics,
}) async {
  final bytes = await buildHealthReportPdf(report: report, careRecipientName: careRecipientName, metrics: metrics);
  final name = healthReportFileName(report);
  await SharePlus.instance.share(
    ShareParams(
      title: 'Compartir reporte de salud',
      subject: name.replaceAll('.pdf', ''),
      files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
      fileNameOverrides: [name],
    ),
  );
}

class _PdfFonts {
  final pw.Font body;
  final pw.Font bodyBold;
  final pw.Font data;

  const new({required this.body, required this.bodyBold, required this.data});

  // The app's own typefaces, so accents, "O₂" and "°C" print as they read on screen
  static Future<_PdfFonts> load() async {
    Future<pw.Font> font(String asset) async => pw.Font.ttf(await rootBundle.load('assets/fonts/$asset.ttf'));
    return _PdfFonts(
      body: await font('inter_400'),
      bodyBold: await font('inter_700'),
      data: await font('jetbrains_mono_400'),
    );
  }
}

// Totals and the overall state follow the included signs only, so the page never speaks of what it leaves out
pw.Widget _page(HealthReport report, String careRecipientName, List<SummaryRow> rows, _PdfFonts fonts) {
  final stable = rows.every((row) => row.stability == StabilityIndex.stable);
  pw.TextStyle style(PdfColor color, double size, {bool bold = false, pw.Font? font}) =>
      pw.TextStyle(color: color, fontSize: size, font: font ?? (bold ? fonts.bodyBold : fonts.body));

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      // Header band
      pw.Container(
        width: double.infinity,
        height: 118,
        color: _primary,
        padding: const pw.EdgeInsets.fromLTRB(_margin, 28, _margin, 0),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('GUARDIAN+', style: style(PdfColor(1, 1, 1, 0.8), 10, bold: true)),
            pw.SizedBox(height: 10),
            pw.Text('Expediente de signos vitales', style: style(PdfColors.white, 24, bold: true)),
            pw.SizedBox(height: 6),
            pw.Text('$careRecipientName · ${report.periodLabel}', style: style(PdfColor(1, 1, 1, 0.85), 12)),
          ],
        ),
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(_margin, 30, _margin, 0),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Kind, date and overall state
            pw.Row(
              children: [
                for (final (index, (label, value)) in [
                  ('TIPO', report.reportType.label),
                  ('GENERADO', report.generatedAtLabel),
                  ('ESTADO GENERAL', stable ? 'Estable' : 'En observación'),
                ].indexed)
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(label, style: style(_muted, 8.5, bold: true)),
                        pw.SizedBox(height: 6),
                        pw.Text(value, style: style(index == 2 && !stable ? _warning : _foreground, 12, bold: true)),
                      ],
                    ),
                  ),
              ],
            ),
            pw.SizedBox(height: 22),
            // Totals of the period
            pw.Row(
              children: [
                for (final (index, (value, label)) in [
                  (rows.fold(0, (total, row) => total + row.readingsCount), 'Lecturas'),
                  (rows.fold(0, (total, row) => total + row.outOfRangeCount), 'Fuera de rango'),
                  (rows.where((row) => row.stability == StabilityIndex.recurrent).length, 'Anomalías recurrentes'),
                ].indexed) ...[
                  if (index > 0) pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      height: 64,
                      padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 0),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: _border),
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('$value', style: style(_foreground, 20, font: fonts.data)),
                          pw.SizedBox(height: 4),
                          pw.Text(label, style: style(_muted, 9.5)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            pw.SizedBox(height: 28),
            // One row per vital sign
            pw.Text('Signos vitales', style: style(_foreground, 14, bold: true)),
            pw.SizedBox(height: 10),
            pw.Container(
              height: 26,
              decoration: pw.BoxDecoration(color: _neutralMuted, borderRadius: pw.BorderRadius.circular(6)),
              child: _row([for (final title in _columnTitles) (title, style(_muted, 8.5, bold: true))]),
            ),
            for (final row in rows)
              pw.Container(
                height: 32,
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: _border, width: 0.75)),
                ),
                child: _row([
                  (row.type.title, style(_foreground, 10.5)),
                  ('${row.averageText} ${row.type.displayUnit}', style(_foreground, 10.5, font: fonts.data)),
                  (row.minText, style(_foreground, 10.5, font: fonts.data)),
                  (row.maxText, style(_foreground, 10.5, font: fonts.data)),
                  ('${row.readingsCount}', style(_foreground, 10.5, font: fonts.data)),
                  ('${row.outOfRangeCount}', style(_foreground, 10.5, font: fonts.data)),
                  (row.stability.label, style(_stabilityColor(row.stability), 10.5, bold: true)),
                ]),
              ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Estable: ninguna lectura fuera de rango · Inestable: de 1 a 3 · Recurrente: más de 3.',
              style: style(_muted, 8.5),
            ),
          ],
        ),
      ),
      pw.Spacer(),
      // Legend and disclaimer
      pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(_margin, 0, _margin, 30),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Reporte compilado por Guardian+ a partir de las lecturas de la pulsera.',
              style: style(_muted, 8.5),
            ),
            pw.SizedBox(height: 4),
            pw.Text('No reemplaza la evaluación de un profesional de la salud.', style: style(_muted, 8.5)),
          ],
        ),
      ),
    ],
  );
}

// Long texts shrink to their column instead of running into the next one
pw.Widget _row(List<(String, pw.TextStyle)> cells) {
  return pw.Row(
    children: [
      for (final (column, (text, style)) in cells.indexed)
        pw.Container(
          width: _columnWidths[column],
          padding: const pw.EdgeInsets.only(left: 8, right: 4),
          alignment: pw.Alignment.centerLeft,
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            child: pw.Text(text, style: style),
          ),
        ),
    ],
  );
}

PdfColor _stabilityColor(StabilityIndex stability) => switch (stability) {
  StabilityIndex.stable => _primary,
  StabilityIndex.unstable => _warning,
  StabilityIndex.recurrent => _destructive,
};
