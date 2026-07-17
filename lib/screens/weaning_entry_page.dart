import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/animal.dart';
import '../models/weaning.dart';
import '../theme.dart';
import '../widgets/date_field.dart';   // ⭐ ADD THIS

class WeaningEntryPage extends StatefulWidget {
  final List<Animal> animals;

  const WeaningEntryPage({super.key, required this.animals});

  @override
  State<WeaningEntryPage> createState() => _WeaningEntryPageState();
}

class _WeaningEntryPageState extends State<WeaningEntryPage> {
  final db = DatabaseHelper.instance;

  late List<Animal> _selectedAnimals;

  final _dateController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedAnimals = List.from(widget.animals);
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
    setState(() => _saving = true);

    final date = _dateController.text.trim();
    final weightText = _weightController.text.trim();
    final notesText = _notesController.text.trim();

    final weight = weightText.isEmpty ? null : weightText;
    final notes = notesText.isEmpty ? null : notesText;

    for (final a in _selectedAnimals) {
      final w = Weaning(
        id: null,
        animalId: a.id!,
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
    final count = _selectedAnimals.length;
    final canSave = !_saving && count > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text("Wean $count Animal${count == 1 ? '' : 's'}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  "Applying Weaning to $count Animal${count == 1 ? '' : 's'}:",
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

                // ⭐ REPLACED DATE FIELD
                DateField(
                  controller: _dateController,
                  onPick: () => pickDate(context, _dateController),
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
                  decoration: const InputDecoration(
                    labelText: "Notes",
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
                    : Text("Save Weaning for $count Animal${count == 1 ? '' : 's'}"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
