import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

class BillOfSalePdf {
  static Future<pw.Document> generate(String text) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Text(
            text,
            style: pw.TextStyle(
              fontSize: 12,
              font: pw.Font.courier(), // matches your monospace preview
            ),
          );
        },
      ),
    );

    return pdf;
  }
}