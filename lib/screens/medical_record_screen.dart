import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/animal.dart';
import '../models/vaccination.dart';
import '../models/treatment.dart';
import '../models/weaning.dart';
import '../models/booster_reminder.dart';
import '../theme.dart';
import 'vaccinations_screen.dart';
import 'treatments_screen.dart';
import 'weaning_screen.dart';

class MedicalRecordScreen extends StatefulWidget {
  final Animal animal;

  const MedicalRecordScreen({
    super.key,
    required this.animal,
  });

  @override
  State<MedicalRecordScreen> createState() => _MedicalRecordScreenState();
}

class _MedicalRecordScreenState extends State<MedicalRecordScreen> {
  final db = DatabaseHelper.instance;

  List<Vaccination> _vaccinations = [];
  List<Treatment> _treatments = [];
  List<Weaning> _weaning = [];
  List<BoosterReminder> _boosters = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _loading = true);

    final vaccs = await db.getVaccinationsForAnimal(widget.animal.id!);
    final treats = await db.getTreatmentsForAnimal(widget.animal.id!);
    final wean = await db.getWeaningForAnimal(widget.animal.id!);

    final boosterMaps = await db.getUpcomingBoosters();
    final boosters = boosterMaps
        .map((m) => BoosterReminder.fromMap(m))
        .where((b) => b.animalId == widget.animal.id)
        .toList();

    setState(() {
      _vaccinations = vaccs;
      _treatments = treats;
      _weaning = wean;
      _boosters = boosters;
      _loading = false;
    });
  }

  void _openRecordDetail(dynamic record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RanchTheme.surface,
      builder: (_) => _RecordDetailSheet(
        record: record,
        animal: widget.animal,
        onUpdated: _loadRecords,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Medical History — ${widget.animal.tag}"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildRecordList(),
    );
  }

  Widget _buildRecordList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_vaccinations.isNotEmpty)
          _buildSection(
            "Vaccination Records",
            _vaccinations.map((v) => _buildTile(
              title: "Vaccine — ${v.vaccine}",
              subtitle: v.date,
              onTap: () => _openRecordDetail(v),
            )).toList(),
          ),

        if (_treatments.isNotEmpty)
          _buildSection(
            "Treatment Records",
            _treatments.map((t) => _buildTile(
              title: "Treatment — ${t.treatment}",
              subtitle: "${t.date} • Dosage: ${t.dosage ?? 'N/A'}",
              onTap: () => _openRecordDetail(t),
            )).toList(),
          ),

        if (_weaning.isNotEmpty)
          _buildSection(
            "Weaning Records",
            _weaning.map((w) => _buildTile(
              title: "Weaning — ${w.weight ?? 'N/A'} lbs",
              subtitle: w.date,
              onTap: () => _openRecordDetail(w),
            )).toList(),
          ),

        if (_boosters.isNotEmpty)
          _buildSection(
            "Booster Reminders",
            _boosters.map((b) {
              final due = DateTime.parse(b.dueDate);
              return _buildTile(
                title: "Booster — ${b.vaccineName ?? 'Unknown'}",
                subtitle: "${due.month}/${due.day}/${due.year}",
                onTap: () => _openRecordDetail(b),
              );
            }).toList(),
          ),

        if (_vaccinations.isEmpty &&
            _treatments.isEmpty &&
            _weaning.isEmpty &&
            _boosters.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 40),
              child: Text(
                "No medical history found",
                style: TextStyle(color: RanchTheme.textSecondary),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: RanchTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...tiles,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: RanchTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: RanchTheme.borderColor),
      ),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            color: RanchTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: RanchTheme.textSecondary,
            fontSize: 14,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: RanchTheme.saddleBrownLight,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ------------------------------------------------------------
// DETAIL SHEET WITH BOOSTER SUPPORT
// ------------------------------------------------------------
class _RecordDetailSheet extends StatelessWidget {
  final dynamic record;
  final Animal animal;
  final VoidCallback onUpdated;

  const _RecordDetailSheet({
    required this.record,
    required this.animal,
    required this.onUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RanchTheme.surface,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: RanchTheme.textPrimary,
          fontSize: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titleFor(record),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: RanchTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            ..._detailsFor(record),

            const SizedBox(height: 24),

            // BOOSTER ACTIONS
            if (record is BoosterReminder) ...[
              SafeArea(
                minimum: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await DatabaseHelper.instance
                          .markBoosterComplete(record.id!);

                      if (!context.mounted) return;

                      Navigator.pop(context);
                      onUpdated();
                    },
                    child: const Text("Mark Booster Complete"),
                  ),
                ),
              ),

              SafeArea(
                minimum: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _showEditBoosterInterval(context, record);
                    },
                    child: const Text("Edit Booster Interval"),
                  ),
                ),
              ),
            ],

            // EDIT + CLOSE SIDE BY SIDE
            if (record is! BoosterReminder)
              SafeArea(
                minimum: const EdgeInsets.only(bottom: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _navigateToEdit(context, record);
                        },
                        child: const Text("Edit"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ),
                  ],
                ),
              ),

            if (record is BoosterReminder)
              SafeArea(
                minimum: const EdgeInsets.only(bottom: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _titleFor(dynamic r) {
    if (r is Vaccination) return "Vaccination";
    if (r is Treatment) return "Treatment";
    if (r is Weaning) return "Weaning";
    if (r is BoosterReminder) return "Booster Reminder";
    return "Record";
  }

  List<Widget> _detailsFor(dynamic r) {
    if (r is Vaccination) {
      return [
        Text("Vaccine: ${r.vaccine}"),
        Text("Date: ${r.date}"),
        if (r.dose != null) Text("Dose: ${r.dose}"),
        if (r.notes != null) Text("Notes: ${r.notes}"),
      ];
    }

    if (r is Treatment) {
      return [
        Text("Treatment: ${r.treatment}"),
        Text("Date: ${r.date}"),
        Text("Dosage: ${r.dosage ?? 'N/A'}"),
        if (r.notes != null) Text("Notes: ${r.notes}"),
      ];
    }

    if (r is Weaning) {
      return [
        Text("Weight: ${r.weight ?? 'N/A'} lbs"),
        Text("Date: ${r.date}"),
      ];
    }

    if (r is BoosterReminder) {
      final due = DateTime.parse(r.dueDate);
      return [
        Text("Vaccine: ${r.vaccineName ?? 'Unknown'}"),
        Text("Due Date: ${due.month}/${due.day}/${due.year}"),
      ];
    }

    return [Text(r.toString())];
  }

  void _navigateToEdit(BuildContext context, dynamic record) async {
    Widget screen;

    if (record is Vaccination) {
      screen = VaccinationsScreen(animal: animal, existing: record);
    } else if (record is Treatment) {
      screen = TreatmentsScreen(animal: animal, existing: record);
    } else if (record is Weaning) {
      screen = WeaningScreen(animal: animal, existing: record);
    } else {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    onUpdated();
  }

  // ------------------------------------------------------------
  // NEW: BOOSTER INTERVAL EDITOR
  // ------------------------------------------------------------
  void _showEditBoosterInterval(
    BuildContext context,
    BoosterReminder booster,
  ) async {
    final vacc = await DatabaseHelper.instance
        .getVaccinationById(booster.vaccinationId);

    if (!context.mounted) return;
    if (vacc == null) return;

    final vaccDate = DateTime.parse(vacc.date);
    final currentDue = DateTime.parse(booster.dueDate);
    final currentIntervalDays = currentDue.difference(vaccDate).inDays;

    int selectedInterval = currentIntervalDays > 0 ? currentIntervalDays : 30;
    final intervals = [30, 45, 60, 90];

    showModalBottomSheet(
      context: context,
      backgroundColor: RanchTheme.surface,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Edit Booster Interval",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: RanchTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Select how many days after the vaccination this booster is due.",
                    style: TextStyle(color: RanchTheme.textSecondary),
                  ),
                  const SizedBox(height: 12),

                  DropdownButton<int>(
                    value: selectedInterval,
                    isExpanded: true,
                    items: intervals
                        .map(
                          (d) => DropdownMenuItem<int>(
                            value: d,
                            child: Text("$d days"),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => selectedInterval = val);
                    },
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final newDue =
                            vaccDate.add(Duration(days: selectedInterval));

                        await DatabaseHelper.instance.updateBoosterDueDate(
                          booster.id!,
                          newDue.toIso8601String(),
                        );

                        if (!ctx.mounted) return;

                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        onUpdated();
                      },
                      child: const Text("Save Interval"),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

