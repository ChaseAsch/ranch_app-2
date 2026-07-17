import 'dart:io';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/group.dart';
import '../models/animal.dart';
import '../theme.dart';
import 'animal_detail_screen.dart';
import 'animal_multi_select_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final int groupId;
  final String groupName;

  const GroupDetailScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final db = DatabaseHelper.instance;

  bool _loading = true;

  Group? _group;
  List<Animal> _members = [];

  bool get _isSpecialGroup =>
      widget.groupName == "Sold" || widget.groupName == "Dead";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ------------------------------------------------------------
  // LOAD GROUP + MEMBERS
  // ------------------------------------------------------------
  Future<void> _loadData() async {
    setState(() => _loading = true);

    final dbConn = await db.database;

    // Load group
    final groupRows = await dbConn.query(
      'groups',
      where: 'id = ?',
      whereArgs: [widget.groupId],
    );

    Group? group;
    if (groupRows.isNotEmpty) {
      group = Group.fromMap(groupRows.first);
    }

    // Load members
    final memberRows = await dbConn.rawQuery(
      '''
      SELECT a.*
      FROM animals a
      JOIN animal_groups ag ON ag.animal_id = a.id
      WHERE ag.group_id = ?
      ORDER BY a.tag ASC
      ''',
      [widget.groupId],
    );

    final members = memberRows.map((e) => Animal.fromMap(e)).toList();

    if (!mounted) return;

    setState(() {
      _group = group;
      _members = members;
      _loading = false;
    });
  }

  // ------------------------------------------------------------
  // REMOVE ANIMAL FROM GROUP
  // ------------------------------------------------------------
  Future<void> _removeAnimalFromGroup(Animal a) async {
    await db.removeAnimalFromGroup(a.id!, widget.groupId);
    await _loadData();
  }

  // ------------------------------------------------------------
  // DELETE GROUP
  // ------------------------------------------------------------
  Future<void> _deleteGroup() async {
    if (_isSpecialGroup) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Group"),
        content: const Text(
          "This will remove the group and all memberships. This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await db.deleteGroup(widget.groupId);

    if (mounted) Navigator.pop(context);
  }

  // ------------------------------------------------------------
  // MEMBER TILE
  // ------------------------------------------------------------
  Widget _memberTile(Animal a) {
    final isDead = (a.notes ?? "").toUpperCase().contains("[DEAD]");

    final hasPhoto =
        a.photoPath != null && File(a.photoPath!).existsSync();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: RanchTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RanchTheme.borderColor),
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AnimalDetailScreen(
                animalId: a.id!,
                groupId: widget.groupId,
              ),
            ),
          );
        },
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: RanchTheme.saddleBrownDark,
          backgroundImage: hasPhoto ? FileImage(File(a.photoPath!)) : null,
          child: !hasPhoto
              ? const Icon(Icons.camera_alt, color: RanchTheme.textPrimary)
              : null,
        ),
        title: Text(
          a.tag,
          style: const TextStyle(color: RanchTheme.textPrimary),
        ),
        subtitle: Text(
          "${a.species} • ${a.sex}${isDead ? " • DECEASED" : ""}",
          style: TextStyle(
            color: isDead ? Colors.redAccent : RanchTheme.textSecondary,
          ),
        ),
        trailing: !_isSpecialGroup
            ? IconButton(
                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                onPressed: () => _removeAnimalFromGroup(a),
              )
            : null,
      ),
    );
  }

  // ------------------------------------------------------------
  // ADD ANIMALS VIA MULTI-SELECT
  // ------------------------------------------------------------
  Future<void> _showAddAnimalDialog() async {
    if (_isSpecialGroup) return;

    final existingIds = _members.map((a) => a.id!).toList();

    final selectedIds = await Navigator.push<List<int>>(
      context,
      MaterialPageRoute(
        builder: (_) => AnimalMultiSelectScreen(
          initialSelectedIds: const [],
          excludeIds: existingIds,
          hideSoldAndDead: true,
        ),
      ),
    );

    if (!mounted) return;

    if (selectedIds == null || selectedIds.isEmpty) return;

    for (final id in selectedIds) {
      await db.addAnimalToGroup(id, widget.groupId);
    }

    await _loadData();
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading || _group == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: RanchTheme.saddleBrownLight,
          ),
        ),
      );
    }

    final group = _group!;

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          if (!_isSpecialGroup)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: _deleteGroup,
            ),
        ],
      ),
      floatingActionButton: !_isSpecialGroup
          ? FloatingActionButton.extended(
              onPressed: _showAddAnimalDialog,
              backgroundColor: RanchTheme.saddleBrownDark,
              label: const Text("Add Animal"),
              icon: const Icon(Icons.add),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (group.description != null && group.description!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: RanchTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: RanchTheme.borderColor),
                ),
                child: Text(
                  group.description!,
                  style: const TextStyle(color: RanchTheme.textSecondary),
                ),
              ),
            Expanded(
              child: _members.isEmpty
                  ? const Center(
                      child: Text(
                        "No animals in this group",
                        style: TextStyle(color: RanchTheme.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _members.length,
                      itemBuilder: (_, i) => _memberTile(_members[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}