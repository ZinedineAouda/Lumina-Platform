import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:shared_core/shared_core.dart';
import '../localization/parent_strings.dart';

class PdfGenerator {
  static Future<Uint8List> generateAnalyticsReportBytes({
    required String childName,
    required List<ActionItem> actions,
    required AnalysisResult analysis,
    required AppLanguage lang,
    DateTimeRange? range,
  }) async {
    final pdf = pw.Document();

    // Use a font that supports Arabic if necessary
    final isArabic = lang == AppLanguage.arabic;
    final font = isArabic
        ? await PdfGoogleFonts.amiriRegular()
        : await PdfGoogleFonts.lexendRegular();
    final boldFont = isArabic
        ? await PdfGoogleFonts.amiriBold()
        : await PdfGoogleFonts.lexendBold();

    final textDirection = isArabic
        ? pw.TextDirection.rtl
        : pw.TextDirection.ltr;

    final sortedActions = List<ActionItem>.from(actions)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final now = DateTime.now();
    final effectiveStart =
        range?.start ?? analysis.firstActionAt ?? (sortedActions.isNotEmpty ? sortedActions.first.createdAt : now);
    final effectiveEnd =
        range?.end ?? analysis.lastActionAt ?? (sortedActions.isNotEmpty ? sortedActions.last.createdAt : now);

    final predictions = analysis.threeDayForecast.isNotEmpty
        ? analysis.threeDayForecast
        : analysis.learnedSchedule;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        footer: (pw.Context context) => pw.Center(
          child: pw.Text(
            ParentStrings.generatedBy(lang),
            style: pw.TextStyle(
              font: font,
              fontSize: 8,
              color: PdfColors.grey500,
            ),
          ),
        ),
        build: (pw.Context context) {
          return [
            pw.Directionality(
              textDirection: textDirection,
              child: pw.Column(
                crossAxisAlignment: isArabic
                    ? pw.CrossAxisAlignment.end
                    : pw.CrossAxisAlignment.start,
                children: [
                  pw.Header(
                    level: 0,
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          ParentStrings.reportHeader(lang),
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 24,
                            color: PdfColors.teal,
                          ),
                        ),
                        pw.Text(
                          DateFormat('MMM dd, yyyy').format(now),
                          style: pw.TextStyle(font: font, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    ParentStrings.reportFor(lang, childName),
                    style: pw.TextStyle(font: boldFont, fontSize: 18),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    '${ParentStrings.reportRange(lang)}: ${DateFormat('MMM dd, yyyy HH:mm').format(effectiveStart.toLocal())}  \u2192  ${DateFormat('MMM dd, yyyy HH:mm').format(effectiveEnd.toLocal())}',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Divider(thickness: 1, color: PdfColors.grey300),
                  pw.SizedBox(height: 20),

                  pw.Text(
                    ParentStrings.analyticsSummary(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 16),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey50,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: isArabic
                          ? pw.CrossAxisAlignment.end
                          : pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              ParentStrings.totalInteractions(lang),
                              style: pw.TextStyle(font: boldFont, fontSize: 11),
                            ),
                            pw.Text(
                              '${analysis.totalActions}',
                              style: pw.TextStyle(font: boldFont, fontSize: 11),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              ParentStrings.coreTrend(lang),
                              style: pw.TextStyle(font: boldFont, fontSize: 11),
                            ),
                            pw.Text(
                              ParentStrings.translateTrend(lang, analysis.trend),
                              style: pw.TextStyle(font: font, fontSize: 11),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              ParentStrings.engagement(lang),
                              style: pw.TextStyle(font: boldFont, fontSize: 11),
                            ),
                            pw.Text(
                              '${analysis.engagementChange.toStringAsFixed(0)}%',
                              style: pw.TextStyle(font: font, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 12),

                  pw.Text(
                    ParentStrings.interactionMix(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey300),
                    columnWidths: const {
                      0: pw.FlexColumnWidth(2),
                      1: pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              ParentStrings.typeHeader(lang),
                              style: pw.TextStyle(font: boldFont, fontSize: 10),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              'Share',
                              style: pw.TextStyle(font: boldFont, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                      ...ActionCategory.values.map((cat) {
                        final share =
                            (analysis.categoryDistribution[cat] ?? 0.0) * 100.0;
                        return pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                ParentStrings.translateCategory(lang, cat),
                                style:
                                    pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                '${share.toStringAsFixed(0)}%',
                                style:
                                    pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                  pw.SizedBox(height: 12),

                  pw.Text(
                    ParentStrings.needs(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  if (analysis.needFrequency.isEmpty)
                    pw.Text(
                      ParentStrings.awaitingData(lang),
                      style: pw.TextStyle(font: font, fontSize: 10),
                    ),
                  if (analysis.needFrequency.isNotEmpty)
                    pw.Column(
                      children: (analysis.needFrequency.entries.toList()
                            ..sort((a, b) => b.value.compareTo(a.value)))
                          .take(10)
                          .map((e) {
                        final label =
                            ParentStrings.translateTileLabel(lang, e.key);
                        return pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 2),
                          child: pw.Text(
                            '• $label (${e.value})',
                            style: pw.TextStyle(font: font, fontSize: 10),
                          ),
                        );
                      }).toList(),
                    ),
                  pw.SizedBox(height: 10),

                  pw.Text(
                    ParentStrings.feelings(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  if (analysis.feelingFrequency.isEmpty)
                    pw.Text(
                      ParentStrings.awaitingData(lang),
                      style: pw.TextStyle(font: font, fontSize: 10),
                    ),
                  if (analysis.feelingFrequency.isNotEmpty)
                    pw.Column(
                      children: (analysis.feelingFrequency.entries.toList()
                            ..sort((a, b) => b.value.compareTo(a.value)))
                          .take(10)
                          .map((e) {
                        final label =
                            ParentStrings.translateTileLabel(lang, e.key);
                        return pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 2),
                          child: pw.Text(
                            '• $label (${e.value})',
                            style: pw.TextStyle(font: font, fontSize: 10),
                          ),
                        );
                      }).toList(),
                    ),
                  pw.SizedBox(height: 12),

                  pw.Text(
                    ParentStrings.patternInsight(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  pw.Text(
                    ParentStrings.translateAnalysisKey(
                      lang,
                      analysis.insightKey,
                      analysis.insightParam,
                    ),
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    ParentStrings.recommendedIntervention(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  pw.Text(
                    ParentStrings.translateAnalysisKey(lang, analysis.suggestionKey),
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    ParentStrings.learnedSchedule(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 12),
                  ),
                  if (predictions.isEmpty)
                    pw.Text(
                      ParentStrings.awaitingData(lang),
                      style: pw.TextStyle(font: font, fontSize: 10),
                    ),
                  if (predictions.isNotEmpty)
                    pw.Column(
                      children: predictions.take(10).map((p) {
                        final label = ParentStrings.translateTileLabel(
                          lang,
                          p.actionLabel,
                        );
                        final when = DateFormat('MMM dd, HH:mm')
                            .format(p.predictedTime.toLocal());
                        final reason = ParentStrings.translateAnalysisKey(
                          lang,
                          p.reasonKey,
                          p.reasonParam,
                        );
                        return pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 3),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('• ', style: pw.TextStyle(font: font, fontSize: 10)),
                              pw.Expanded(
                                child: pw.Text(
                                  '$label \u2014 $when ($reason)',
                                  style: pw.TextStyle(font: font, fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                  pw.SizedBox(height: 30),
                  pw.Text(
                    ParentStrings.activityLog(lang),
                    style: pw.TextStyle(font: boldFont, fontSize: 16),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey300),
                    columnWidths: const {
                      0: pw.FlexColumnWidth(2),
                      1: pw.FlexColumnWidth(1),
                      2: pw.FlexColumnWidth(3),
                      3: pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.grey100,
                        ),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              ParentStrings.timeHeader(lang),
                              style: pw.TextStyle(font: boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              ParentStrings.typeHeader(lang),
                              style: pw.TextStyle(font: boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              ParentStrings.valueHeader(lang),
                              style: pw.TextStyle(font: boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              ParentStrings.intensityHeader(lang),
                              style: pw.TextStyle(font: boldFont),
                            ),
                          ),
                        ],
                      ),
                      ...sortedActions.map(
                        (a) => pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                DateFormat('MM/dd HH:mm')
                                    .format(a.createdAt.toLocal()),
                                style: pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                ParentStrings.translateCategory(lang, a.category),
                                style: pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                ParentStrings.translateTileLabel(lang, a.labelKey),
                                style: pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text(
                                a.intensity.name.toUpperCase(),
                                style: pw.TextStyle(font: font, fontSize: 9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> shareAnalyticsReport({
    required String childName,
    required List<ActionItem> actions,
    required AnalysisResult analysis,
    required AppLanguage lang,
    DateTimeRange? range,
  }) async {
    final now = DateTime.now();
    final filename =
        'DailySpark_Report_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf';
    final bytes = await generateAnalyticsReportBytes(
      childName: childName,
      actions: actions,
      analysis: analysis,
      lang: lang,
      range: range,
    );

    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  static Future<String?> saveAnalyticsReportPdf({
    required String childName,
    required List<ActionItem> actions,
    required AnalysisResult analysis,
    required AppLanguage lang,
    DateTimeRange? range,
  }) async {
    final now = DateTime.now();
    final filename =
        'DailySpark_Report_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf';
    final bytes = await generateAnalyticsReportBytes(
      childName: childName,
      actions: actions,
      analysis: analysis,
      lang: lang,
      range: range,
    );

    // Prefer native save dialogs/flows (works on mobile/desktop/web).
    try {
      final pickedPath = await FilePicker.saveFile(
        dialogTitle: ParentStrings.savePdfDialogTitle(lang),
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: bytes,
      );
      if (pickedPath != null) return pickedPath;
    } catch (_) {
      // Fall back below.
    }

    // Fallback: save into app documents.
    try {
      final dir = await getApplicationDocumentsDirectory();
      final reportsDir = Directory('${dir.path}/dailyspark_reports');
      if (!await reportsDir.exists()) {
        await reportsDir.create(recursive: true);
      }
      final out = File('${reportsDir.path}/$filename');
      await out.writeAsBytes(bytes, flush: true);
      return out.path;
    } catch (_) {
      return null;
    }
  }
}
