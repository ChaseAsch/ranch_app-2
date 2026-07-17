import 'package:flutter/material.dart';
import 'package:ranch_app/database/database_helper.dart';
import 'package:ranch_app/models/treatment.dart';
import 'package:ranch_app/models/animal.dart';
import 'package:ranch_app/theme.dart';

class TreatmentsScreen extends StatefulWidget {
  final Animal animal;
  final Treatment? existing; // ⭐ EDIT MODE SUPPORT

  const TreatmentsScreen({
    super.key,
    required this.animal,
    this.existing,
  });

  @override
  State<TreatmentsScreen> createState() => _TreatmentsScreenState();
}

class _TreatmentsScreenState extends State<TreatmentsScreen> {
  final db = DatabaseHelper.instance;

  final _dateController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  bool _saving = false;
  bool _editing = false;

  @override
  void initState() {
    super.initState();

    // ⭐ Detect edit mode
    _editing = widget.existing != null;

    if (_editing) {
      _dateController.text = widget.existing!.date;
      _treatmentController.text = widget.existing!.treatment;
      _doseController.text = widget.existing!.dosage ?? "";
      _notesController.text = widget.existing!.notes ?? "";
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final date = _dateController.text.trim();
    final treatment = _treatmentController.text.trim();
    final dose = _doseController.text.trim().isEmpty
        ? null
        : _doseController.text.trim();
    final notes = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    if (date.isEmpty || treatment.isEmpty) return;

    setState(() => _saving = true);

    if (_editing) {
      // ⭐ UPDATE EXISTING RECORD
      final updated = widget.existing!.copyWith(
        date: date,
        treatment: treatment,
        dosage: dose,  
        notes: notes,
      );
      await db.updateTreatment(updated);
    } else {
      // ⭐ INSERT NEW RECORD
      final t = Treatment(
        id: null,
        animalId: widget.animal.id!,
        date: date,
        treatment: treatment,
        dosage: dose,
        notes: notes,
      );
      await db.insertTreatment(t);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final title = _editing ? "Edit Treatment" : "Add Treatment";

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: "Date (YYYY-MM-DD)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _treatmentController,
              decoration: const InputDecoration(
                labelText: "Treatment",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _doseController,
              decoration: const InputDecoration(
                labelText: "Dose (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Notes",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RanchTheme.saddleBrownDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_editing ? "Save Changes" : "Add Treatment"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
