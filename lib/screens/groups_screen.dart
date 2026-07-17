import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/group.dart';
import '../theme.dart';
import 'group_detail_screen.dart';
import 'animal_multi_select_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final db = DatabaseHelper.instance;

  bool _loading = true;
  String _filter = "User"; // User | Sold | Dead | All

  List<Group> _groups = [];

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  // ------------------------------------------------------------
  // GET MEMBER COUNT
  // ------------------------------------------------------------
  Future<int> _getMemberCount(int groupId) async {
    final animals = await db.getAnimalsInGroup(groupId);
    return animals.length;
  }

  // ------------------------------------------------------------
  // LOAD GROUPS
  // ------------------------------------------------------------
  Future<void> _loadGroups() async {
    setState(() => _loading = true);

    final groups = await db.getAllGroups();

    List<Group> filtered;
    switch (_filter) {
      case "User":
        filtered = groups
            .where((g) => g.name != "Sold" && g.name != "Dead")
            .toList();
        break;
      case "Sold":
        filtered = groups.where((g) => g.name == "Sold").toList();
        break;
      case "Dead":
        filtered = groups.where((g) => g.name == "Dead").toList();
        break;
      default:
        filtered = groups;
    }

    if (!mounted) return;

    setState(() {
      _groups = filtered;
      _loading = false;
    });
  }

  // ------------------------------------------------------------
  // CREATE GROUP (FIXED BUILD CONTEXT + FIXED ERRORS)
  // ------------------------------------------------------------
  Future<void> _createGroup() async {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    // Step 1: Ask for group name + description
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create Group"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Group Name"),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Next"),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (shouldContinue != true) return;

    final name = nameController.text.trim();
    if (name.isEmpty) return;

    // Step 2: Multi-select animals (Sold/Dead automatically filtered)
    final selectedAnimalIds = await Navigator.push<List<int>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AnimalMultiSelectScreen(
          initialSelectedIds: [],
          hideSoldAndDead: true,
        ),
      ),
    );

    if (!mounted) return;

    if (selectedAnimalIds == null || selectedAnimalIds.isEmpty) return;

    // Step 3: Create group + add animals using ONLY txn (no DB locks)
    final dbConn = await db.database;

    await dbConn.transaction((txn) async {
      final groupId = await txn.insert("groups", {
        "name": name,
        "description": descController.text.trim(),
      });

      for (final animalId in selectedAnimalIds) {
        final rows = await txn.query(
          "animals",
          where: "id = ?",
          whereArgs: [animalId],
        );

        if (rows.isEmpty) continue;

        await txn.insert(
          "animal_groups",
          {
            "animal_id": animalId,
            "group_id": groupId,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });

    if (!mounted) return;

    _loadGroups(); // no await → no async gap
  }

  // ------------------------------------------------------------
  // FILTER BUTTON
  // ------------------------------------------------------------
  Widget _filterButton(String label) {
    final selected = _filter == label;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _filter = label);
          _loadGroups();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? RanchTheme.saddleBrownDark : RanchTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? RanchTheme.saddleBrownDark
                  : RanchTheme.borderColor,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : RanchTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Groups"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Create Group",
            onPressed: _createGroup,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            Row(
              children: [
                _filterButton("User"),
                _filterButton("Sold"),
                _filterButton("Dead"),
                _filterButton("All"),
              ],
            ),

            const SizedBox(height: 16),

            if (_loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    color: RanchTheme.saddleBrownLight,
                  ),
                ),
              )
            else if (_groups.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "No groups found",
                    style: TextStyle(color: RanchTheme.textSecondary),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _groups.length,
                  itemBuilder: (context, index) {
                    final group = _groups[index];

                    return FutureBuilder<int>(
                      future: _getMemberCount(group.id!),
                      builder: (context, snapshot) {
                        final count = snapshot.data ?? 0;

                        return ListTile(
                          title: Text(
                            group.name,
                            style: const TextStyle(
                              color: RanchTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            "${group.description ?? 'No description'}\n$count animals",
                            style: const TextStyle(
                              color: RanchTheme.textSecondary),
                          ),
                          isThreeLine: true,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GroupDetailScreen(
                                  groupId: group.id!,
                                  groupName: group.name,
                                ),
                              ),
                            );

                            if (!mounted) return;

                            _loadGroups();
                          },
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
