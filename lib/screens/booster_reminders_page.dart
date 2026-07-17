import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/booster_reminder.dart';
import '../models/animal.dart';

class BoosterRemindersPage extends StatefulWidget {
  const BoosterRemindersPage({super.key});

  @override
  State<BoosterRemindersPage> createState() => _BoosterRemindersPageState();
}

class _BoosterRemindersPageState extends State<BoosterRemindersPage>
    with SingleTickerProviderStateMixin {
  final db = DatabaseHelper.instance;

  late TabController _tabController;

  List<BoosterReminder> _overdue = [];
  List<BoosterReminder> _week = [];
  List<BoosterReminder> _month = [];
  List<BoosterReminder> _all = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final overdueMaps = await db.getOverdueBoosters();
    final weekMaps = await db.getBoostersDueThisWeek();
    final monthMaps = await db.getBoostersDueThisMonth();
    final allMaps = await db.getUpcomingBoosters();

    setState(() {
      _overdue = overdueMaps.map((m) => BoosterReminder.fromMap(m)).toList();
      _week = weekMaps.map((m) => BoosterReminder.fromMap(m)).toList();
      _month = monthMaps.map((m) => BoosterReminder.fromMap(m)).toList();
      _all = allMaps.map((m) => BoosterReminder.fromMap(m)).toList();
      _loading = false;
    });
  }

  // FIX #2 — db.getAnimalById returns an Animal, not a Map
  Future<Animal?> _getAnimal(int id) async {
    return await db.getAnimalById(id);
  }

  Widget _buildList(List<BoosterReminder> reminders) {
    if (reminders.isEmpty) {
      return const Center(
        child: Text(
          "No boosters in this category",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final r = reminders[index];
        final due = DateTime.parse(r.dueDate);

        return FutureBuilder<Animal?>(
          future: _getAnimal(r.animalId),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const ListTile(
                title: Text("Loading..."),
              );
            }

            final animal = snapshot.data!;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(
                  "${animal.tag} • ${animal.species}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Booster due: ${due.month}/${due.day}/${due.year}",
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () async {
                    await db.completeBoosterReminder(r.id!);
                    setState(() {
                      _overdue.removeWhere((x) => x.id == r.id);
                      _week.removeWhere((x) => x.id == r.id);
                      _month.removeWhere((x) => x.id == r.id);
                      _all.removeWhere((x) => x.id == r.id);
                    });
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booster Reminders"),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: "Overdue"),
            Tab(text: "This Week"),
            Tab(text: "This Month"),
            Tab(text: "All"),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(_overdue),
                _buildList(_week),
                _buildList(_month),
                _buildList(_all),
              ],
            ),
    );
  }
}
