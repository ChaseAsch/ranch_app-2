import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/animal.dart';
import '../models/treatment.dart';
import '../theme.dart';
import '../widgets/date_field.dart';

class TreatmentEntryPage extends StatefulWidget {
  final List<Animal> animals;

  const TreatmentEntryPage({super.key, required this.animals});

  @override
  State<TreatmentEntryPage> createState() => _TreatmentEntryPageState();
}

class _TreatmentEntryPageState extends State<TreatmentEntryPage> {
  final db = DatabaseHelper.instance;

  late List<Animal> _selectedAnimals;

  final _dateController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  bool _saving = false;

  List<String> _recentTreatments = [];
  List<String> _recentDosages = [];
  List<String> _recentNotes = [];

  @override
  void initState() {
    super.initState();
    _selectedAnimals = List.from(widget.animals);

    // Auto-fill today's date
    final now = DateTime.now();
    _dateController.text =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    _loadQuickActions();
  }

  Future<void> _loadQuickActions() async {
    final treatments = await db.getQuickActions("treatment");
    final doses = await db.getQuickActions("treatment_dose");
    final notes = await db.getQuickActions("treatment_notes");

    if (mounted) {
      setState(() {
        _recentTreatments = treatments;
        _recentDosages = doses;
        _recentNotes = notes;
      });
    }
  }

  Future<void> _removeAnimal(Animal animal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Remove Animal?"),
        content: Text("Remove ${animal.tag} from this list?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Remove",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _selectedAnimals.removeWhere((a) => a.id == animal.id);
      });
    }
  }

  Future<void> _save() async {
    if (_selectedAnimals.isEmpty) return;

    final date = _dateController.text.trim();
    final treatment = _treatmentController.text.trim();

    final doseText = _doseController.text.trim();
    final dose = doseText.isEmpty ? null : doseText;

    final notesText = _notesController.text.trim();
    final notes = notesText.isEmpty ? null : notesText;

    if (treatment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Treatment name is required")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      // Save quick actions
      await db.insertQuickAction("treatment", treatment);
      if (dose != null) await db.insertQuickAction("treatment_dose", dose);
      if (notes != null) await db.insertQuickAction("treatment_notes", notes);

      for (final a in _selectedAnimals) {
        final t = Treatment(
          id: null,
          animalId: a.id!,
          date: date,
          treatment: treatment,
          dosage: dose,
          notes: notes,
        );

        await db.insertTreatment(t);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving treatment: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _selectedAnimals.length;
    final canSave = !_saving && count > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text("Treat $count Animal${count == 1 ? '' : 's'}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  "Applying Treatment to $count Animal${count == 1 ? '' : 's'}:",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                ..._selectedAnimals.map(
                  (a) => Row(
                    children: [
                      TextButton(
                        onPressed: () => _removeAnimal(a),
                        child: const Text(
                          "Remove",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text("${a.tag} • ${a.species} • ${a.sex}"),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 24),

                DateField(
                  controller: _dateController,
                  onPick: () => pickDate(context, _dateController),
                ),

                const SizedBox(height: 12),

                // Recent Treatments
                if (_recentTreatments.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Treatments",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentTreatments
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t),
                            ))
                        .toList(),
                    onChanged: (t) {
                      if (t != null) _treatmentController.text = t;
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _treatmentController,
                  decoration: const InputDecoration(
                    labelText: "Treatment",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                // Recent Dosages
                if (_recentDosages.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Dosages",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentDosages
                        .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d),
                            ))
                        .toList(),
                    onChanged: (d) {
                      if (d != null) _doseController.text = d;
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _doseController,
                  decoration: const InputDecoration(
                    labelText: "Dosage (optional)",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                // Recent Notes
                if (_recentNotes.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Notes",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentNotes
                        .map((n) => DropdownMenuItem(
                              value: n,
                              child: Text(n),
                            ))
                        .toList(),
                    onChanged: (n) {
                      if (n != null) _notesController.text = n;
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: "Notes (optional)",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: RanchTheme.saddleBrownDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14),
                ),
                onPressed: canSave ? _save : null,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text("Save Treatment for $count Animal${count == 1 ? '' : 's'}"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}




