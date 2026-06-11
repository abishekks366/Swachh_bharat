// Generates a multi-page A4 PDF report and shares it via the device share sheet.
// Report contains: header, overview summary, bin status table, collection history.
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'package:printing/printing.dart';
import '../models/bin_model.dart';
import 'package:intl/intl.dart';

class PdfService {
  // Build the complete PDF document and open the OS share/print dialog.
  Future<void> generateAndShareReport(
    List<BinModel> bins,
    List<Map<String, dynamic>> history,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(),
          pw.SizedBox(height: 20),
          _buildSummarySection(bins),   // total / full / filling / empty counts
          pw.SizedBox(height: 20),
          _buildBinStatusTable(bins),   // per-bin fill % table
          pw.SizedBox(height: 20),
          _buildCollectionHistory(history), // last 20 collection events
          pw.SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );

    final bytes = await pdf.save();
    final fileName =
        'swachh_bharat_report_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.pdf';

    // Save to temp directory first, then share from there
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsBytes(bytes);

    // Opens native share sheet on Android/iOS, print dialog on desktop
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  // ── PDF Section Builders ─────────────────────────────────

  // Dark header banner with app name on the left and report date on the right
  pw.Widget _buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#0F0F1A'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Swachh Bharat',
                style: pw.TextStyle(
                  color: PdfColor.fromHex('#FF9933'),
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Smart Bin Monitoring System',
                style: pw.TextStyle(
                  color: PdfColor.fromHex('#4FC3F7'),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Report Generated',
                  style: pw.TextStyle(color: PdfColors.white, fontSize: 10)),
              pw.Text(
                DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
                style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Four coloured summary boxes: Total / Full / Filling / Empty
  pw.Widget _buildSummarySection(List<BinModel> bins) {
    final full    = bins.where((b) => b.fillLevel >= 80).length;
    final filling = bins.where((b) => b.fillLevel >= 50 && b.fillLevel < 80).length;
    final empty   = bins.where((b) => b.fillLevel < 50).length;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Overview',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          children: [
            _summaryBox('Total',   '${bins.length}', '#4FC3F7'),
            _summaryBox('Full',    '$full',    '#E74C3C'),
            _summaryBox('Filling', '$filling', '#F39C12'),
            _summaryBox('Empty',   '$empty',   '#27AE60'),
          ],
        ),
      ],
    );
  }

  // A single bordered box used in the summary row
  pw.Widget _summaryBox(String label, String value, String color) {
    return pw.Container(
      width: 100,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromHex(color)),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(value,
              style: pw.TextStyle(
                  color: PdfColor.fromHex(color),
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold)),
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  // Table listing every bin with its location, zone, fill %, and colour-coded status
  pw.Widget _buildBinStatusTable(List<BinModel> bins) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Bin Status',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          columnWidths: {
            0: const pw.FlexColumnWidth(1),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(1),
            4: const pw.FlexColumnWidth(2),
          },
          children: [
            // Header row with dark background
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFF1A1A2E)),
              children: [
                _tableHeader('Bin ID'),
                _tableHeader('Location'),
                _tableHeader('Zone'),
                _tableHeader('Fill %'),
                _tableHeader('Status'),
              ],
            ),
            // One data row per bin
            ...bins.map((bin) => pw.TableRow(
              children: [
                _tableCell(bin.id),
                _tableCell(bin.location),
                _tableCell(bin.zone),
                _tableCell('${bin.fillLevel.toInt()}%'),
                // Status text is coloured red / amber / green
                _tableCellColored(
                  bin.status,
                  bin.fillLevel >= 80
                      ? '#E74C3C'
                      : bin.fillLevel >= 50
                          ? '#F39C12'
                          : '#27AE60',
                ),
              ],
            )),
          ],
        ),
      ],
    );
  }

  pw.Widget _tableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10)),
    );
  }

  pw.Widget _tableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
    );
  }

  pw.Widget _tableCellColored(String text, String color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: pw.TextStyle(
              color: PdfColor.fromHex(color),
              fontSize: 10,
              fontWeight: pw.FontWeight.bold)),
    );
  }

  // Table of the most recent 20 collection events from Firestore history
  pw.Widget _buildCollectionHistory(List<Map<String, dynamic>> history) {
    if (history.isEmpty) return pw.SizedBox();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Collection History',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          columnWidths: {
            0: const pw.FlexColumnWidth(1),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFF1A1A2E)),
              children: [
                _tableHeader('Bin ID'),
                _tableHeader('Location'),
                _tableHeader('Zone'),
                _tableHeader('Collected At'),
              ],
            ),
            // Only include the first 20 items to keep the report concise
            ...history.take(20).map((item) {
              DateTime dt;
              try {
                dt = DateTime.parse(item['collectedAt']);
              } catch (_) {
                dt = DateTime.now();
              }
              return pw.TableRow(children: [
                _tableCell(item['binId'] ?? ''),
                _tableCell(item['location'] ?? ''),
                _tableCell(item['zone'] ?? ''),
                _tableCell(DateFormat('dd MMM, hh:mm a').format(dt)),
              ]);
            }),
          ],
        ),
      ],
    );
  }

  // Small footer with the app name and the Hindi tagline
  pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Swachh Bharat — Smart Bin Monitoring',
              style: const pw.TextStyle(color: PdfColors.grey, fontSize: 9)),
          pw.Text(
            'एक कदम स्वच्छता की ओर',
            style: const pw.TextStyle(color: PdfColors.grey, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
