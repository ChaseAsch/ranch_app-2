import 'package:flutter/material.dart';
import 'package:ranch_app/database/database_helper.dart';
import 'package:ranch_app/models/weaning.dart';
import 'package:ranch_app/models/animal.dart';
import 'package:ranch_app/theme.dart';

class WeaningScreen extends StatefulWidget {
  final Animal animal;
  final Weaning? existing; // ⭐ EDIT MODE SUPPORT

  const WeaningScreen({
    super.key,
    required this.animal,
    this.existing,
  });

  @override
  State<WeaningScreen> createState() => _WeaningScreenState();
}

class _WeaningScreenState extends State<WeaningScreen> {
  final db = DatabaseHelper.instance;

  final _dateController = TextEditingController();
  final _weightController = TextEditingController();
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
      _weightController.text = widget.existing!.weight ?? "";
      _notesController.text = widget.existing!.notes ?? "";
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final date = _dateController.text.trim();
    final weight = _weightController.text.trim().isEmpty
        ? null
        : _weightController.text.trim();
    final notes = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    if (date.isEmpty) return;

    setState(() => _saving = true);

    if (_editing) {
      // ⭐ UPDATE EXISTING RECORD
      final updated = widget.existing!.copyWith(
        date: date,
        weight: weight,
        notes: notes,
      );
      await db.updateWeaning(updated);
    } else {
      // ⭐ INSERT NEW RECORD
      final w = Weaning(
        id: null,
        animalId: widget.animal.id!,
        date: date,
        weight: weight,
        notes: notes,
      );
      await db.insertWeaning(w);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final title = _editing ? "Edit Weaning" : "Add Weaning";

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
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Weaning Weight (lbs)",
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
                    : Text(_editing ? "Save Changes" : "Add Weaning"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

