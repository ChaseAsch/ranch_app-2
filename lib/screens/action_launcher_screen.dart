import 'package:flutter/material.dart';
import 'package:ranch_app/database/database_helper.dart';
import 'package:ranch_app/models/animal.dart';
import 'package:ranch_app/models/group.dart';

import 'vaccination_entry_page.dart';
import 'treatment_entry_page.dart';
import 'weaning_entry_page.dart';

class ActionLauncherScreen extends StatefulWidget {
  const ActionLauncherScreen({super.key});

  @override
  State<ActionLauncherScreen> createState() => _ActionLauncherScreenState();
}

class _ActionLauncherScreenState extends State<ActionLauncherScreen> {
  final db = DatabaseHelper.instance;

  List<Animal> _allAnimals = [];
  Map<int, Set<String>> _membership = {};
  List<Group> _allGroups = [];

  List<Animal> _filteredAnimals = [];
  final List<Animal> _selected = [];

  bool _loading = true;

  String _activeFilter = "Active";

  // Special group names (normalized to lowercase)
  static const String deadGroup = "dead";
  static const String soldGroup = "sold";
  static const String breedingGroup = "breeding group";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final animals = await db.getAnimals();
    final groups = await db.getAllGroups();
    final membership = await db.getAnimalGroupMembershipMap();

    // Normalize membership to lowercase for consistency
    final normalizedMembership = <int, Set<String>>{};
    membership.forEach((id, groupSet) {
      normalizedMembership[id] =
          groupSet.map((g) => g.toLowerCase().trim()).toSet();
    });

    if (mounted) {
      setState(() {
        _allAnimals = animals;
        _allGroups = groups;
        _membership = normalizedMembership;
      });

      _applyFilter("Active");
      setState(() => _loading = false);
    }
  }

  bool _isInGroup(Animal a, String groupName) {
    return _membership[a.id]?.contains(groupName.toLowerCase()) ?? false;
  }

  bool _isActive(Animal a) {
    final groups = _membership[a.id] ?? {};
    return !groups.contains(deadGroup) && !groups.contains(soldGroup);
  }

  void _applyFilter(String filter) {
    _activeFilter = filter;
    _selected.clear();

    List<Animal> result;

    if (filter == "Active") {
      result = _allAnimals.where(_isActive).toList();
    } else if (filter == "Breeding") {
      result = _allAnimals.where((a) => _isInGroup(a, breedingGroup)).toList();
    } else {
      // User-created group
      result = _allAnimals.where((a) => _isInGroup(a, filter)).toList();
    }

    _filteredAnimals = result;
    _selected.addAll(result);

    setState(() {});
  }

  void _toggleSelect(Animal a) {
    setState(() {
      if (_selected.any((x) => x.id == a.id)) {
        _selected.removeWhere((x) => x.id == a.id);
      } else {
        _selected.add(a);
      }
    });
  }

  void _launchVaccination() {
    if (_selected.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VaccinationEntryPage(animals: List.from(_selected)),
      ),
    );
  }

  void _launchTreatment() {
    if (_selected.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TreatmentEntryPage(animals: List.from(_selected)),
      ),
    );
  }

  void _launchWeaning() {
    if (_selected.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WeaningEntryPage(animals: List.from(_selected)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Actions")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Build filter list (normalize names)
    final filterNames = <String>[
      "Active",
      "Breeding",
      ..._allGroups
          .map((g) => g.name.toLowerCase().trim())
          .where((name) =>
              name != deadGroup &&
              name != soldGroup &&
              name != breedingGroup),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Select Animals")),
      body: Column(
        children: [
          // FILTER CHIPS
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: filterNames.map((filter) {
                final selected = _activeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    onSelected: (_) => _applyFilter(filter),
                  ),
                );
              }).toList(),
            ),
          ),

          const Divider(height: 1),

          // ANIMAL LIST
          Expanded(
            child: ListView.builder(
              itemCount: _filteredAnimals.length,
              itemBuilder: (context, index) {
                final a = _filteredAnimals[index];
                final selected = _selected.any((x) => x.id == a.id);

                final groups = _membership[a.id]?.join(", ") ?? "No groups";

                return ListTile(
                  title: Text("${a.tag} • ${a.species} • ${a.sex}"),
                  subtitle: Text(groups),
                  trailing: Checkbox(
                    value: selected,
                    onChanged: (_) => _toggleSelect(a),
                  ),
                  onTap: () => _toggleSelect(a),
                );
              },
            ),
          ),

          // ACTION BUTTONS
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _launchVaccination,
                    child: const Text("Vaccinate Selected"),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _launchTreatment,
                    child: const Text("Treat Selected"),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _launchWeaning,
                    child: const Text("Wean Selected"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


