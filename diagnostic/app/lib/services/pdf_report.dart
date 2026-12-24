import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/diagnostic.dart';

class PdfReport {
  static String _gravite(String g) {
    switch (g) {
      case 'urgent':
        return 'Critique';
      case 'a_surveiller':
        return 'A surveiller';
      default:
        return 'Information';
    }
  }

  static pw.Widget _ligne(String label, String valeur) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey700)),
            pw.Text(valeur, style: const pw.TextStyle(fontSize: 13)),
          ],
        ),
      );

  static Future<void> partager(Diagnostic d) async {
    pw.Widget? photo;
    if (d.photoPath != null && File(d.photoPath!).existsSync()) {
      final bytes = await File(d.photoPath!).readAsBytes();
      photo = pw.Image(pw.MemoryImage(bytes),
          height: 220, fit: pw.BoxFit.contain);
    }

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Rapport de diagnostic',
                style: pw.TextStyle(
                    fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.Text('Car Care'),
            pw.Divider(),
            pw.SizedBox(height: 8),
            ?photo,
            if (photo != null) pw.SizedBox(height: 16),
            _ligne('Voyant', d.voyant),
            _ligne('Gravite', _gravite(d.gravite)),
            _ligne('Etat', d.etat),
            _ligne('Date', d.date.substring(0, 10)),
            _ligne('Kilometrage', '${d.kilometrage} km'),
            _ligne('Cause probable', d.causeProbable),
            _ligne('Conseil', d.conseil),
            if (d.description.isNotEmpty) _ligne('Note', d.description),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'diagnostic_${d.id ?? 0}.pdf'));
    await file.writeAsBytes(await doc.save());

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Diagnostic ${d.voyant}'),
    );
  }
}