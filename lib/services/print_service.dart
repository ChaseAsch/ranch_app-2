import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'package:ranch_app/models/animal.dart';
import 'package:ranch_app/models/animal_photo.dart';
import 'package:ranch_app/models/group.dart';
import 'package:ranch_app/models/vaccination.dart';
import 'package:ranch_app/models/treatment.dart';
import 'package:ranch_app/models/weaning.dart';
import 'package:ranch_app/models/sale.dart';

class PrintService {
  // ------------------------------------------------------------
  // PUBLIC: Print a single animal record
  // ------------------------------------------------------------
  static Future<void> printAnimal({
    required Animal animal,
    required List<AnimalPhoto> photos,
    required List<Group> groups,
    required List<Vaccination> vaccinations,
    required List<Treatment> treatments,
    required List<Weaning> weaning,
    required List<Sale> sales,
    required bool includePhoto,
  }) async {
    final pdf = pw.Document();

    // Load main photo if requested
    pw.MemoryImage? mainPhoto;
    if (includePhoto &&
        animal.photoPath != null &&
        animal.photoPath!.isNotEmpty) {
      final file = File(animal.photoPath!);
      if (await file.exists()) {
        mainPhoto = pw.MemoryImage(await file.readAsBytes());
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageTheme: _ledgerTheme(),
        build: (context) {
          final widgets = <pw.Widget>[];

          // Header
          widgets.add(
            pw.Text(
              "Animal Record — ${animal.tag}",
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 12));

          // Photo
          if (mainPhoto != null) {
            widgets.add(
              pw.Center(
                child: pw.Container(
                  height: 180,
                  width: 180,
                  decoration: pw.BoxDecoration(
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: PdfColors.grey700),
                  ),
                  child: pw.ClipRRect(
                    horizontalRadius: 8,
                    verticalRadius: 8,
                    child: pw.Image(mainPhoto, fit: pw.BoxFit.cover),
                  ),
                ),
              ),
            );
            widgets.add(pw.SizedBox(height: 20));
          }

          // Identity
          widgets.add(_sectionHeader("Identity"));
          widgets.add(_info("Tag", animal.tag));
          widgets.add(_info("Tag Color", animal.tagColor));
          widgets.add(_info("EID", animal.eid));
          widgets.add(_info("Species", animal.species));
          widgets.add(_info("Sex", animal.sex));
          widgets.add(_info("Breed", animal.breed));
          widgets.add(pw.SizedBox(height: 16));

          // Birth
          widgets.add(_sectionHeader("Birth Info"));
          widgets.add(_info("Birth Date", animal.birthDate));
          widgets.add(_info("Birth Weight", animal.birthWeight?.toString()));
          widgets.add(pw.SizedBox(height: 16));

          // Notes
          widgets.add(_sectionHeader("Notes"));
          widgets.add(
            pw.Text(
              animal.notes?.isNotEmpty == true
                  ? animal.notes!
                  : "No notes",
            ),
          );
          widgets.add(pw.SizedBox(height: 16));

          // Vaccinations
          if (vaccinations.isNotEmpty) {
            widgets.add(_sectionHeader("Vaccinations"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: vaccinations.map((v) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Text("${v.date} — ${v.vaccine}"),
                  );
                }).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // Treatments
          if (treatments.isNotEmpty) {
            widgets.add(_sectionHeader("Treatments"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: treatments.map((t) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("${t.date} — ${t.treatment}"),
                        if (t.medication != null)
                          pw.Text("Medication: ${t.medication}"),
                        if (t.dosage != null)
                          pw.Text("Dosage: ${t.dosage}"),
                        if (t.reason != null)
                          pw.Text("Reason: ${t.reason}"),
                        if (t.notes != null)
                          pw.Text("Notes: ${t.notes}"),
                      ],
                    ),
                  );
                }).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // Weaning
          if (weaning.isNotEmpty) {
            widgets.add(_sectionHeader("Weaning"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: weaning.map((w) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Text(
                      "${w.date} — ${w.weight ?? 'N/A'} lbs",
                    ),
                  );
                }).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // Sales
          if (sales.isNotEmpty) {
            widgets.add(_sectionHeader("Sales"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: sales.map((s) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("${s.date} — ${s.buyer ?? 'Unknown Buyer'}"),
                        if (s.price != null)
                          pw.Text("Price: \$${s.price!.toStringAsFixed(2)}"),
                        if (s.weight != null)
                          pw.Text("Weight: ${s.weight} lbs"),
                        if (s.notes != null)
                          pw.Text("Notes: ${s.notes}"),
                      ],
                    ),
                  );
                }).toList(),
              ),
            );
          }

          return widgets;
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // ------------------------------------------------------------
  // PDF THEME + HELPERS
  // ------------------------------------------------------------
  static pw.PageTheme _ledgerTheme() {
    return pw.PageTheme(
      margin: const pw.EdgeInsets.all(32),
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
    );
  }

  static pw.Widget _sectionHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _info(String label, String? value) {
    if (value == null || value.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value),
          ),
        ],
      ),
    );
  }
}
