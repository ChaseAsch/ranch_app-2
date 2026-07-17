import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:ranch_app/database/database_helper.dart';

import 'package:ranch_app/models/animal.dart';
import 'package:ranch_app/models/animal_photo.dart';
import 'package:ranch_app/models/group.dart';
import 'package:ranch_app/models/vaccination.dart';
import 'package:ranch_app/models/treatment.dart';
import 'package:ranch_app/models/weaning.dart';
import 'package:ranch_app/models/sale.dart';

// ⭐ Booster System
import 'package:ranch_app/models/booster_reminder.dart';
import 'package:ranch_app/services/booster_notification_scheduler.dart';
import 'package:ranch_app/screens/booster_reminders_page.dart';

import 'package:ranch_app/theme.dart';

// PRINTING
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

// SCREENS
import 'package:ranch_app/screens/add_animal_screen.dart';
import 'package:ranch_app/screens/group_detail_screen.dart';
import 'package:ranch_app/widgets/mass_print_screen.dart';
import 'medical_record_screen.dart';

// SERVICES
import 'package:ranch_app/services/print_service.dart';

// ------------------------------------------------------------
// TIMELINE EVENT MODEL
// ------------------------------------------------------------
class _TimelineEvent {
  final String date;
  final String label;
  final String detail;
  final IconData icon;
  final Color color;

  _TimelineEvent({
    required this.date,
    required this.label,
    required this.detail,
    required this.icon,
    required this.color,
  });
}

// ------------------------------------------------------------
// MAIN SCREEN
// ------------------------------------------------------------
class AnimalDetailScreen extends StatefulWidget {
  final int animalId;
  final int groupId;

  const AnimalDetailScreen({
    super.key,
    required this.animalId,
    required this.groupId,
  });

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

// ------------------------------------------------------------
// STATE
// ------------------------------------------------------------
class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  final db = DatabaseHelper.instance;

  Animal? _animal;
  List<AnimalPhoto> _photos = [];
  List<Group> _groups = [];

  List<Vaccination> _vaccinations = [];
  List<Treatment> _treatments = [];
  List<Weaning> _weaning = [];
  List<Sale> _sales = [];

  bool _loading = true;
  bool _loadingAll = false;

  bool _editing = false;
  bool _includePhotoInPrint = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  // ------------------------------------------------------------
  // LOAD EVERYTHING
  // ------------------------------------------------------------
  Future<void> _loadAll() async {
    if (_loadingAll) return;
    _loadingAll = true;

    try {
      setState(() => _loading = true);

      final animal = await db.getAnimalById(widget.animalId);
      if (animal == null) {
        if (mounted) Navigator.pop(context);
        return;
      }

      final photos = await db.getPhotosForAnimal(widget.animalId);
      final groups = await db.getGroupsForAnimal(widget.animalId);

      final vaccinations = await db.getVaccinationsForAnimal(widget.animalId);
      final treatments = await db.getTreatmentsForAnimal(widget.animalId);
      final weaning = await db.getWeaningForAnimal(widget.animalId);
      final sales = await db.getSalesForAnimal(widget.animalId);

      if (!mounted) return;

      setState(() {
        _animal = animal;
        _photos = photos;
        _groups = groups;

        _vaccinations = vaccinations;
        _treatments = treatments;
        _weaning = weaning;
        _sales = sales;

        _loading = false;
      });
    } finally {
      _loadingAll = false;
    }
  }

  // ------------------------------------------------------------
  // SAFE NAVIGATION
  // ------------------------------------------------------------
  void _navigate(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => _loadAll());
  }

  // ------------------------------------------------------------
  // BOOSTER LOOKUP
  // ------------------------------------------------------------
  Future<BoosterReminder?> _getNextBooster(int animalId) async {
  final maps = await db.getUpcomingBoosters();
  final reminders = maps
      .map((m) => BoosterReminder.fromMap(m))
      .where((r) => r.animalId == animalId && r.completed == 0)
      .toList();

  if (reminders.isEmpty) return null;

  reminders.sort((a, b) =>
      DateTime.parse(a.dueDate).compareTo(DateTime.parse(b.dueDate)));

  return reminders.first;
}

  // ------------------------------------------------------------
  // BOOSTER SECTION (FIXED)
  // ------------------------------------------------------------
  Widget _buildUpcomingBoosterSection(Animal animal) {
    return _sectionCard(
      title: "Upcoming Booster",
      child: FutureBuilder<BoosterReminder?>(
        future: _getNextBooster(animal.id!),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Text("Loading...");
          }

          final reminder = snapshot.data;

          if (reminder == null) {
            return const Text("No booster scheduled");
          }

          final due = DateTime.parse(reminder.dueDate);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Due: ${due.month}/${due.day}/${due.year}",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 6),

              // FIXED: Vaccination lookup
              FutureBuilder<Vaccination?>(
                future: db.getVaccinationById(reminder.vaccinationId),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  final vacc = snap.data!;
                  return Text(
                    "Vaccine: ${vacc.vaccine}",
                    style: const TextStyle(fontSize: 16),
                  );
                },
              ),

              const SizedBox(height: 12),

              ElevatedButton.icon(
                icon: const Icon(Icons.check_circle),
                label: const Text("Mark Booster Complete"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await db.completeBoosterReminder(reminder.id!);
                  await BoosterNotificationScheduler
                      .cancelBoosterNotifications(reminder.id!);

                  if (!mounted) return;
                  setState(() {});
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // BOOSTER DASHBOARD BUTTON
  // ------------------------------------------------------------
  Widget _buildBoosterDashboardButton() {
    return _sectionCard(
      title: "Booster Dashboard",
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BoosterRemindersPage(),
          ),
        );
      },
      child: const Text(
        "View all booster reminders",
        style: TextStyle(fontSize: 15),
      ),
    );
  }

  // ------------------------------------------------------------
  // STATUS BADGE
  // ------------------------------------------------------------
  Widget _buildStatusBadge() {
    if (_groups.any((g) => g.name == "Dead")) {
      return _statusBadge("DEAD", Colors.red.shade700);
    }

    if (_groups.any((g) => g.name == "Sold")) {
      return _statusBadge("SOLD", Colors.green.shade700);
    }

    return _statusBadge("ACTIVE", Colors.blue.shade700);
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CARD WRAPPER
  // ------------------------------------------------------------
  Widget _sectionCard({
    required String title,
    required Widget child,
    VoidCallback? onTap,
  }) {
    final tappable = onTap != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                if (tappable) const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // INFO ROW
  // ------------------------------------------------------------
  Widget _infoRow(String label, dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.toString(),
              style: const TextStyle(fontSize: 15, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PHOTO ACTIONS
  // ------------------------------------------------------------
  Future<void> _addPhoto() async {
    if (_animal == null) return;

    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (picked == null) return;

    final savedPath = await db.saveImage(File(picked.path));

    final photo = AnimalPhoto(animalId: _animal!.id!, filePath: savedPath);

    await db.insertAnimalPhoto(photo);
    await _loadAll();
  }

  Future<void> _deletePhoto(AnimalPhoto photo) async {
    await db.deleteAnimalPhoto(photo.id!);

    final file = File(photo.filePath);
    if (await file.exists()) {
      await file.delete();
    }

    if (_animal!.photoPath == photo.filePath) {
      final updated = _animal!.copyWith(photoPath: null);
      await db.updateAnimal(updated);
    }

    await _loadAll();
  }

  Future<void> _setMainPhoto(AnimalPhoto photo) async {
    if (_animal == null) return;

    final updated = _animal!.copyWith(photoPath: photo.filePath);
    await db.updateAnimal(updated);

    await _loadAll();
  }

  // ------------------------------------------------------------
  // MAIN PHOTO WIDGET
  // ------------------------------------------------------------
  Widget _buildMainPhoto() {
    final mainPath = _animal?.photoPath;

    if (mainPath != null && mainPath.isNotEmpty) {
      return _photoBox(File(mainPath));
    }

    if (_photos.isNotEmpty) {
      return _photoBox(File(_photos.first.filePath));
    }

    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade500),
      ),
      child: const Center(
        child: Icon(Icons.photo, size: 48, color: Colors.black45),
      ),
    );
  }

  Widget _photoBox(File file) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        file,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  // ------------------------------------------------------------
  // PHOTO STRIP UI
  // ------------------------------------------------------------
  Widget _buildPhotoStrip() {
    if (_photos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text("No photos yet", style: TextStyle(color: Colors.black)),
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          final photo = _photos[index];
          final isMain = _animal?.photoPath == photo.filePath;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () => _setMainPhoto(photo),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isMain
                            ? RanchTheme.saddleBrown
                            : Colors.grey.shade400,
                        width: isMain ? 3 : 1,
                      ),
                      image: DecorationImage(
                        image: FileImage(File(photo.filePath)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => _deletePhoto(photo),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // IDENTITY SECTION
  // ------------------------------------------------------------
  Widget _buildIdentitySection() {
    return _sectionCard(
      title: "Identity",
      onTap: _editing
          ? () => _navigate(AddAnimalScreen(animalId: _animal!.id!))
          : null,
      child: Column(
        children: [
          _infoRow("Tag", _animal!.tag),
          _infoRow("Tag Color", _animal!.tagColor),
          _infoRow("EID", _animal!.eid),
          _infoRow("Species", _animal!.species),
          _infoRow("Sex", _animal!.sex),
          _infoRow("Breed", _animal!.breed),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // BIRTH SECTION
  // ------------------------------------------------------------
  Widget _buildBirthSection() {
    return _sectionCard(
      title: "Birth Info",
      onTap: _editing
          ? () => _navigate(AddAnimalScreen(animalId: _animal!.id!))
          : null,
      child: Column(
        children: [
          _infoRow("Birth Date", _animal!.birthDate),
          _infoRow("Birth Weight", _animal!.birthWeight),
        ],
      ),
    );
  }

// ------------------------------------------------------------
// PARENTAGE SECTION (CLEAN DISPLAY)
// ------------------------------------------------------------
Widget _buildParentageSection() {
  String formatParent(String? tag, String? color) {
    if (tag == null || tag.trim().isEmpty) return "—";

    // Normalize color
    final c = (color == null || color.trim().isEmpty) ? "None" : color.trim();

    return "$tag ($c)";
  }

  return _sectionCard(
    title: "Parentage",
    onTap: _editing
        ? () => _navigate(AddAnimalScreen(animalId: _animal!.id!))
        : null,
    child: Column(
      children: [
        _infoRow("Dam", formatParent(_animal!.dam, _animal!.damColor)),
        _infoRow("Sire", formatParent(_animal!.sire, _animal!.sireColor)),
      ],
    ),
  );
}


  // ------------------------------------------------------------
  // GROUPS SECTION
  // ------------------------------------------------------------
  Widget _buildGroupsSection() {
    return _sectionCard(
      title: "Groups",
      onTap: _editing && _groups.isNotEmpty
          ? () {
              final g = _groups.first;
              _navigate(GroupDetailScreen(groupId: g.id!, groupName: g.name));
            }
          : null,
      child: _groups.isEmpty
          ? const Text("No group memberships")
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _groups
                  .map(
                    (g) => Chip(
                      label: Text(
                        g.name,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: Colors.grey.shade300,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  // ------------------------------------------------------------
  // NOTES SECTION
  // ------------------------------------------------------------
  Widget _buildNotesSection() {
    return _sectionCard(
      title: "Notes",
      onTap: _editing
          ? () => _navigate(AddAnimalScreen(animalId: _animal!.id!))
          : null,
      child: Text(
        _animal!.notes?.isNotEmpty == true ? _animal!.notes! : "No notes",
        style: const TextStyle(fontSize: 15, color: Colors.black),
      ),
    );
  }

// ------------------------------------------------------------
// LOAD ALL HEALTH RECORDS (INCLUDING BOOSTERS)
// ------------------------------------------------------------
Future<List<dynamic>> _loadAllHealthRecords() async {
  final List<dynamic> all = [
    ..._vaccinations,
    ..._treatments,
    ..._weaning,
  ];

  // ⭐ Load booster reminders
  final boosterMaps = await db.getUpcomingBoosters();
  final boosters = boosterMaps
      .map((m) => BoosterReminder.fromMap(m))
      .where((b) => b.animalId == _animal!.id)
      .toList();

  all.addAll(boosters);

  // Sort newest → oldest
  all.sort((a, b) {
    final dateA = a is BoosterReminder ? a.dueDate : a.date;
    final dateB = b is BoosterReminder ? b.dueDate : b.date;
    return dateB.compareTo(dateA);
  });

  return all;
}

// ------------------------------------------------------------
// MEDICAL HISTORY PREVIEW (TAPPABLE CARD, NON-TAPPABLE ITEMS)
// ------------------------------------------------------------
Widget _buildRecordHistorySection() {
  return FutureBuilder<List<dynamic>>(
    future: _loadAllHealthRecords(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return _sectionCard(
          title: "Medical History",
          child: const Text(
            "Loading...",
            style: TextStyle(color: RanchTheme.textSecondary),
          ),
        );
      }

      final all = snapshot.data!;

      if (all.isEmpty) {
        return _sectionCard(
          title: "Medical History",
          child: const Text(
            "No records found",
            style: TextStyle(color: RanchTheme.textSecondary),
          ),
        );
      }

      return InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MedicalRecordScreen(
                animal: _animal!,   // ⭐ FIXED — now passes full Animal object
              ),
            ),
          );
        },
        child: _sectionCard(
          title: "Medical History",
          child: Column(
            children: all.map((r) {
              String title;
              String subtitle;

              if (r is Vaccination) {
                title = "Vaccination — ${r.vaccine}";
                subtitle = r.date;
              } else if (r is Treatment) {
                title = "Treatment — ${r.treatment}";
                subtitle = "${r.date} • Dosage: ${r.dosage ?? 'N/A'}";
              } else if (r is Weaning) {
                title = "Weaning — ${r.weight ?? 'N/A'} lbs";
                subtitle = r.date;
              } else if (r is BoosterReminder) {
                final due = DateTime.parse(r.dueDate);
                title = "Booster Due";
                subtitle = "${due.month}/${due.day}/${due.year}";
              } else {
                title = "Record";
                subtitle = "";
              }

              return ListTile(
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
                // ⭐ NO onTap — preview only
              );
            }).toList(),
          ),
        ),
      );
    },
  );
}
// ------------------------------------------------------------
// TIMELINE (ASYNC + BOOSTERS)
// ------------------------------------------------------------
Widget _buildTimelineSection() {
  return FutureBuilder<List<_TimelineEvent>>(
    future: _buildTimelineEvents(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return _sectionCard(
          title: "Timeline",
          child: const Text("Loading..."),
        );
      }

      final events = snapshot.data!;

      return _sectionCard(
        title: "Timeline",
        child: events.isEmpty
            ? const Text("No activity recorded")
            : Column(
                children: events.map((e) => _timelineEntry(e)).toList(),
              ),
      );
    },
  );
}

// ------------------------------------------------------------
// BUILD TIMELINE EVENTS (ASYNC)
// ------------------------------------------------------------
Future<List<_TimelineEvent>> _buildTimelineEvents() async {
  final List<_TimelineEvent> events = [];

  // Vaccinations
  for (final v in _vaccinations) {
    events.add(
      _TimelineEvent(
        date: v.date,
        label: "Vaccination",
        detail: v.vaccine,
        icon: Icons.vaccines,
        color: Colors.blue.shade700,
      ),
    );
  }

  final boosterMaps = await db.getUpcomingBoosters();
  final boosterReminders = boosterMaps
      .map((m) => BoosterReminder.fromMap(m))
      .where((r) => r.animalId == _animal!.id)
      .toList();

  for (final b in boosterReminders) {
    final due = DateTime.parse(b.dueDate);

    // Get vaccine name
    final vaccination = await db.getVaccinationById(b.vaccinationId);
    final vaccineName = vaccination?.vaccine ?? "Booster";

    events.add(
      _TimelineEvent(
        date: b.dueDate,
        label: "Booster Due",
        detail: "$vaccineName — due ${due.month}/${due.day}/${due.year}",
        icon: Icons.vaccines,
        color: Colors.red.shade700,
      ),
    );
  }

  // Treatments
  for (final t in _treatments) {
    events.add(
      _TimelineEvent(
        date: t.date,
        label: "Treatment",
        detail: t.treatment,
        icon: Icons.medical_services,
        color: Colors.orange.shade700,
      ),
    );
  }

  // Weaning
  for (final w in _weaning) {
    events.add(
      _TimelineEvent(
        date: w.date,
        label: "Weaning",
        detail: w.weight != null ? "${w.weight} lbs" : "Weaned",
        icon: Icons.scale,
        color: Colors.green.shade700,
      ),
    );
  }

  // Sales
  for (final s in _sales) {
    events.add(
      _TimelineEvent(
        date: s.date,
        label: "Sale",
        detail: s.buyer ?? "Sold",
        icon: Icons.sell,
        color: Colors.purple.shade700,
      ),
    );
  }

  // Sort newest → oldest
  events.sort((a, b) => b.date.compareTo(a.date));

  return events;
}

// ------------------------------------------------------------
// TIMELINE ENTRY UI
// ------------------------------------------------------------
Widget _timelineEntry(_TimelineEvent e) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: e.color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(e.icon, color: e.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e.label,
                style: TextStyle(fontWeight: FontWeight.bold, color: e.color),
              ),
              const SizedBox(height: 4),
              Text(
                e.detail,
                style: const TextStyle(fontSize: 15, color: Colors.black),
              ),
              const SizedBox(height: 4),
              Text(
                e.date,
                style: const TextStyle(fontSize: 13, color: Colors.black),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}


  // ------------------------------------------------------------
  // MAIN BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading || _animal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Animal Details")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_animal!.tag),
        actions: [
          // EDIT MODE TOGGLE
          IconButton(
            icon: Icon(_editing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() => _editing = !_editing);
            },
          ),

          // PRINT MENU
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "togglePhoto") {
                setState(() {
                  _includePhotoInPrint = !_includePhotoInPrint;
                });
              } else if (value == "print") {
                _printRecord();
              } else if (value == "printAll") {
                _showMassPrintOptions();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: "togglePhoto",
                child: Text(
                  _includePhotoInPrint
                      ? "Hide Photo in Print"
                      : "Include Photo in Print",
                ),
              ),
              const PopupMenuItem(value: "print", child: Text("Print Record")),
              const PopupMenuItem(
                value: "printAll",
                child: Text("Print All Records"),
              ),
            ],
          ),
        ],
      ),

      // ADD PHOTO BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhoto,
        child: const Icon(Icons.add_a_photo),
      ),

      // MAIN BODY
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBadge(),

            // PHOTOS
            _sectionCard(
              title: "Photos",
              child: Column(
                children: [
                  _buildMainPhoto(),
                  const SizedBox(height: 12),
                  _buildPhotoStrip(),
                ],
              ),
            ),

            // CORE SECTIONS
            _buildIdentitySection(),
            _buildBirthSection(),
            _buildParentageSection(),
            _buildGroupsSection(),
            _buildNotesSection(),
            _buildUpcomingBoosterSection(_animal!),
            _buildBoosterDashboardButton(),


            // RECORD HISTORY
            _buildRecordHistorySection(),

            // TIMELINE
            _buildTimelineSection(),

            const SizedBox(height: 20),

            // MARK AS SOLD
            if (_animal!.notes?.contains("[SOLD]") != true &&
                _animal!.notes?.contains("[DEAD]") != true)
              Center(
                child: ElevatedButton(
                  onPressed: _confirmMarkSold,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Mark as Sold"),
                ),
              ),

            // MARK AS DEAD
            if (_animal!.notes?.contains("[DEAD]") != true &&
                _animal!.notes?.contains("[SOLD]") != true)
              Center(
                child: ElevatedButton(
                  onPressed: _confirmMarkDead,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Mark as Dead"),
                ),
              ),

            const SizedBox(height: 20),

            // DELETE ANIMAL
            Center(
              child: ElevatedButton(
                onPressed: _confirmDeleteAnimal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade800,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  foregroundColor: Colors.white,
                ),
                child: const Text("Delete Animal"),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );


  }

  // ------------------------------------------------------------
  // CONFIRMATION WRAPPERS
  // ------------------------------------------------------------
  Future<void> _confirmMarkSold() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mark Animal as SOLD"),
        content: Text("Are you sure you want to mark ${_animal!.tag} as SOLD?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Mark Sold",
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _markSold();
    }
  }

  Future<void> _confirmMarkDead() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mark Animal as DEAD"),
        content: Text("Are you sure you want to mark ${_animal!.tag} as DEAD?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Mark Dead", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _markDead();
    }
  }

  Future<void> _confirmDeleteAnimal() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Animal"),
        content: const Text(
          "Are you sure you want to delete this animal and all related records?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteAnimal();
    }
  }

  // ------------------------------------------------------------
  // DELETE ANIMAL
  // ------------------------------------------------------------
  Future<void> _deleteAnimal() async {
    if (_animal == null) return;

    await db.deleteAnimal(_animal!.id!);
    if (mounted) Navigator.pop(context, true);
  }

  // ------------------------------------------------------------
  // MARK SOLD
  // ------------------------------------------------------------
  Future<void> _markSold() async {
    if (_animal == null) return;

    final updated = _animal!.copyWith(
      notes: "${_animal!.notes ?? ""} [SOLD]".trim(),
    );
    await db.updateAnimal(updated);

    final sale = Sale(
      id: null,
      animalId: _animal!.id!,
      date: DateTime.now().toIso8601String(),
      buyer: "Unknown Buyer",
      price: null,
      weight: null,
      notes: null,
    );

    await db.markAnimalSold(sale: sale);

    if (mounted) Navigator.pop(context, true);
  }

  // ------------------------------------------------------------
  // MARK DEAD
  // ------------------------------------------------------------
  Future<void> _markDead() async {
    if (_animal == null) return;

    final updated = _animal!.copyWith(
      notes: "${_animal!.notes ?? ""} [DEAD]".trim(),
    );
    await db.updateAnimal(updated);

    await db.markAnimalDead(_animal!.id!);

    if (mounted) Navigator.pop(context, true);
  }

  // ------------------------------------------------------------
  // LOAD ANIMAL (SIMPLE)
  // ------------------------------------------------------------
  Future<void> loadAnimal() async {
    final loaded = await db.getAnimalById(widget.animalId);
    setState(() {
      _animal = loaded;
    });
  }

  // ------------------------------------------------------------
  // PRINT RECORD WRAPPER (Individual Print)
  // ------------------------------------------------------------
  Future<void> _printRecord() async {
    if (_animal == null) return;

    await PrintService.printAnimal(
      animal: _animal!,
      photos: _photos,
      groups: _groups,
      vaccinations: _vaccinations,
      treatments: _treatments,
      weaning: _weaning,
      sales: _sales,
      includePhoto: _includePhotoInPrint,
    );
  }

  // ------------------------------------------------------------
  // MASS PRINT SCREEN LAUNCHER
  // ------------------------------------------------------------
  void _showMassPrintOptions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: MassPrintScreen(animal: _animal!, onPrint: _printAllRecords),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // MASS PRINT HANDLER – FULL PDF BUILDER
  // ------------------------------------------------------------
  Future<void> _printAllRecords({
    required bool includePhoto,
    required bool includeNotes,
    required bool includeWeaning,
    required bool includeTreatments,
    required bool includeVaccinations,
    required bool includeSales,
  }) async {
    if (_animal == null) return;

    final animal = _animal!;
    final pdf = pw.Document();

    // LOCAL PDF HELPERS
    pw.PageTheme pdfLedgerTheme() {
      return pw.PageTheme(
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
        ),
      );
    }

    pw.Widget pdfSectionHeader(String text) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(
          text,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
      );
    }

    pw.Widget pdfInfo(String label, String? value) {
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
            pw.Expanded(child: pw.Text(value)),
          ],
        ),
      );
    }

    // LOAD MAIN PHOTO (if enabled)
    pw.MemoryImage? mainPhoto;
    if (includePhoto &&
        animal.photoPath != null &&
        animal.photoPath!.isNotEmpty) {
      final file = File(animal.photoPath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        mainPhoto = pw.MemoryImage(bytes);
      }
    }

    // RECORD BLOCK BUILDERS
    pw.Widget weaningBlock(Weaning w) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 10),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Weaning — ${w.date}",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            if (w.weight != null) pw.Text("Weight: ${w.weight} lbs"),
            if (w.notes != null && w.notes!.isNotEmpty)
              pw.Text("Notes: ${w.notes}"),
          ],
        ),
      );
    }

    pw.Widget treatmentBlock(Treatment t) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 10),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Treatment — ${t.date}",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            if (t.treatment.isNotEmpty) pw.Text("Treatment: ${t.treatment}"),
            if (t.medication != null && t.medication!.isNotEmpty)
              pw.Text("Medication: ${t.medication}"),
            if (t.dosage != null && t.dosage!.isNotEmpty)
              pw.Text("Dosage: ${t.dosage}"),
            if (t.reason != null && t.reason!.isNotEmpty)
              pw.Text("Reason: ${t.reason}"),
            if (t.notes != null && t.notes!.isNotEmpty)
              pw.Text("Notes: ${t.notes}"),
          ],
        ),
      );
    }

    pw.Widget vaccinationBlock(Vaccination v) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 10),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Vaccination — ${v.date}",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text("Vaccine: ${v.vaccine}"),
            if (v.boosterDue != null && v.boosterDue!.isNotEmpty)
              pw.Text("Booster Due: ${v.boosterDue}"),
            if (v.notes != null && v.notes!.isNotEmpty)
              pw.Text("Notes: ${v.notes}"),
          ],
        ),
      );
    }

    pw.Widget saleBlock(Sale s) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 10),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Sale — ${s.date}",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            if (s.buyer != null && s.buyer!.isNotEmpty)
              pw.Text("Buyer: ${s.buyer}"),
            if (s.price != null)
              pw.Text("Price: \$${s.price!.toStringAsFixed(2)}"),
            if (s.weight != null) pw.Text("Weight: ${s.weight} lbs"),
            if (s.notes != null && s.notes!.isNotEmpty)
              pw.Text("Notes: ${s.notes}"),
          ],
        ),
      );
    }

    // BUILD PDF
    pdf.addPage(
      pw.MultiPage(
        pageTheme: pdfLedgerTheme(),
        build: (context) {
          final widgets = <pw.Widget>[];

          // HEADER
          widgets.add(
            pw.Text(
              "Animal Records — ${animal.tag}",
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
          );
          widgets.add(pw.SizedBox(height: 12));

          // PHOTO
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

          // IDENTITY
          widgets.add(pdfSectionHeader("Identity"));
          widgets.add(pdfInfo("Tag", animal.tag));
          widgets.add(pdfInfo("Tag Color", animal.tagColor));
          widgets.add(pdfInfo("EID", animal.eid));
          widgets.add(pdfInfo("Species", animal.species));
          widgets.add(pdfInfo("Sex", animal.sex));
          widgets.add(pdfInfo("Breed", animal.breed));
          widgets.add(pw.SizedBox(height: 16));

          // BIRTH INFO
          widgets.add(pdfSectionHeader("Birth Info"));
          widgets.add(pdfInfo("Birth Date", animal.birthDate));
          widgets.add(pdfInfo("Birth Weight", animal.birthWeight?.toString()));
          widgets.add(pw.SizedBox(height: 16));

          // NOTES
          if (includeNotes) {
            widgets.add(pdfSectionHeader("Notes"));
            widgets.add(
              pw.Text(
                animal.notes?.isNotEmpty == true ? animal.notes! : "No notes",
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // WEANING
          if (includeWeaning && _weaning.isNotEmpty) {
            widgets.add(pdfSectionHeader("Weaning Records"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: _weaning.map(weaningBlock).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // TREATMENTS
          if (includeTreatments && _treatments.isNotEmpty) {
            widgets.add(pdfSectionHeader("Treatment Records"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: _treatments.map(treatmentBlock).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // VACCINATIONS
          if (includeVaccinations && _vaccinations.isNotEmpty) {
            widgets.add(pdfSectionHeader("Vaccination Records"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: _vaccinations.map(vaccinationBlock).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          // SALES
          if (includeSales && _sales.isNotEmpty) {
            widgets.add(pdfSectionHeader("Sales Records"));
            widgets.add(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: _sales.map(saleBlock).toList(),
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          return widgets;
        },
      ),
    );

    // PRINT
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
