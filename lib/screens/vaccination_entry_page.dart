import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/animal.dart';
import '../models/vaccination.dart';
import '../services/booster_notification_scheduler.dart';
import '../theme.dart';
import '../widgets/date_field.dart';

class VaccinationEntryPage extends StatefulWidget {
  final List<Animal> animals;

  const VaccinationEntryPage({super.key, required this.animals});

  @override
  State<VaccinationEntryPage> createState() => _VaccinationEntryPageState();
}

class _VaccinationEntryPageState extends State<VaccinationEntryPage> {
  final db = DatabaseHelper.instance;

  late List<Animal> _selectedAnimals;

  final _dateController = TextEditingController();
  final _vaccineController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  bool _saving = false;

  List<String> _recentVaccines = [];
  List<String> _recentDosages = [];
  List<String> _recentNotes = [];

  final List<String> _intervalOptions = [
    "30 days",
    "45 days",
    "60 days",
    "90 days",
    "6 months",
    "1 year",
  ];

  String? _selectedInterval;

  @override
  void initState() {
    super.initState();
    _selectedAnimals = List.from(widget.animals);

    final now = DateTime.now();
    _dateController.text =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    _loadQuickActions();
  }

  Future<void> _loadQuickActions() async {
    final vaccines = await db.getQuickActions("vaccine");
    final doses = await db.getQuickActions("dose");
    final notes = await db.getQuickActions("vaccination_notes");

    if (mounted) {
      setState(() {
        _recentVaccines = vaccines;
        _recentDosages = doses;
        _recentNotes = notes;
      });
    }
  }

  Duration _intervalToDuration(String interval) {
    switch (interval) {
      case "30 days":
        return const Duration(days: 30);
      case "45 days":
        return const Duration(days: 45);
      case "60 days":
        return const Duration(days: 60);
      case "90 days":
        return const Duration(days: 90);
      case "6 months":
        return const Duration(days: 182);
      case "1 year":
        return const Duration(days: 365);
      default:
        return const Duration(days: 0);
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
            child: const Text("Remove", style: TextStyle(color: Colors.red)),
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
    final vaccine = _vaccineController.text.trim();

    final doseText = _doseController.text.trim();
    final dose = doseText.isEmpty ? null : doseText;

    final notesText = _notesController.text.trim();
    final notes = notesText.isEmpty ? null : notesText;

    if (vaccine.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vaccine name is required")),
      );
      return;
    }

    DateTime? boosterDueDate;
    if (_selectedInterval != null) {
      final vaccDate = DateTime.parse(date);
      boosterDueDate = vaccDate.add(_intervalToDuration(_selectedInterval!));
    }

    setState(() => _saving = true);

    try {
      await db.insertQuickAction("vaccine", vaccine);
      if (dose != null) await db.insertQuickAction("dose", dose);
      if (notes != null) await db.insertQuickAction("vaccination_notes", notes);

      for (final a in _selectedAnimals) {
        final v = Vaccination(
          id: null,
          animalId: a.id!,
          date: date,
          vaccine: vaccine,
          dose: dose,
          boosterDue: boosterDueDate?.toIso8601String(),
          notes: notes,
        );

        final vaccinationId = await db.insertVaccination(v);

        if (boosterDueDate != null) {
          final reminderId = await db.insertBoosterReminder(
            a.id!,
            vaccinationId,
            boosterDueDate,
          );

          await BoosterNotificationScheduler.scheduleBoosterNotification(
            id: reminderId,
            dueDate: boosterDueDate,
            title: "Booster Due",
            body: "${a.tag} needs a $vaccine booster",
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving vaccination: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        Navigator.pop(context); // ⭐ ALWAYS CLOSES NOW
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _selectedAnimals.length;
    final canSave = !_saving && count > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text("Vaccinate $count Animal${count == 1 ? '' : 's'}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  "Applying Vaccination to $count Animal${count == 1 ? '' : 's'}:",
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
                        child: const Text("Remove",
                            style: TextStyle(color: Colors.red)),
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

                if (_recentVaccines.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Vaccines",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentVaccines
                        .map((v) =>
                            DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _vaccineController.text = v;
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _vaccineController,
                  decoration: const InputDecoration(
                    labelText: "Vaccine",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                if (_recentDosages.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Dosages",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentDosages
                        .map((d) =>
                            DropdownMenuItem(value: d, child: Text(d)))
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

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Booster Interval (optional)",
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selectedInterval,
                  items: _intervalOptions
                      .map((i) =>
                          DropdownMenuItem(value: i, child: Text(i)))
                      .toList(),
                  onChanged: (i) {
                    setState(() => _selectedInterval = i);
                  },
                ),

                const SizedBox(height: 12),

                if (_recentNotes.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Recent Notes",
                      border: OutlineInputBorder(),
                    ),
                    items: _recentNotes
                        .map((n) =>
                            DropdownMenuItem(value: n, child: Text(n)))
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
                    : Text(
                        "Save Vaccination for $count Animal${count == 1 ? '' : 's'}",
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


