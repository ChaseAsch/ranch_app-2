import 'package:flutter/material.dart';
import '../models/animal.dart';
import '../database/database_helper.dart';

class ParentSelectorScreen extends StatefulWidget {
  final String species;
  final String sex;     // "Male" or "Female"
  final bool isDam;     // true = selecting dam, false = selecting sire

  const ParentSelectorScreen({
    super.key,
    required this.species,
    required this.sex,
    required this.isDam,
  });

  @override
  State<ParentSelectorScreen> createState() => _ParentSelectorScreenState();
}

class _ParentSelectorScreenState extends State<ParentSelectorScreen> {
  bool showBreedingGroupOnly = false;
  List<Animal> animals = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAnimals();
  }

  Future<void> _loadAnimals() async {
    setState(() => loading = true);

    final db = DatabaseHelper.instance;

    // ------------------------------------------------------------
    // Load possible parents using the new DatabaseHelper methods
    // ------------------------------------------------------------
    List<Animal> list = widget.isDam
        ? await db.getPossibleDams(widget.species)
        : await db.getPossibleSires(widget.species);

   // ------------------------------------------------------------
// Optional: filter by Breeding Group
// ------------------------------------------------------------
if (showBreedingGroupOnly) {
  final groupId = await db.getGroupIdByName("Breeding Group");

  // Only proceed if the group actually exists
  if (groupId != null) {
    final groupAnimals = await db.getAnimalsInGroup(groupId);

    list = list.where((a) {
      return groupAnimals.any((g) => g.tag == a.tag);
    }).toList();
  }
}

setState(() {
  animals = list;
  loading = false;
});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isDam ? "Select Existing Dam" : "Select Existing Sire"),
      ),
      body: Column(
        children: [
          CheckboxListTile(
            value: showBreedingGroupOnly,
            onChanged: (v) {
              setState(() => showBreedingGroupOnly = v ?? false);
              _loadAnimals();
            },
            title: const Text("Show only Breeding Group animals"),
          ),

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : animals.isEmpty
                    ? const Center(
                        child: Text(
                          "No matching animals found",
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: animals.length,
                        itemBuilder: (_, i) {
                          final a = animals[i];
                          return ListTile(
                            title: Text(a.tag),
                            subtitle: Text(
                              "${a.tagColor ?? 'No Color'} • ${a.breed ?? 'No Breed'}",
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pop(context, a),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}