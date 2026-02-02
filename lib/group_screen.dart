import 'package:flutter/material.dart';
import 'database_helper.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Map<String, dynamic>> _allCalves = [];
  List<Map<String, dynamic>> _filteredCalves = [];

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _startTagController = TextEditingController();
  final TextEditingController _endTagController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();

  String _sortOrder = 'asc';
  Set<int> _selectedCalfIds = {};

  @override
  void initState() {
    super.initState();
    _loadCalves();
  }

  Future<void> _loadCalves() async {
    final calves = await _db.getAllCalves();
    if (!mounted) return;
    setState(() {
      _allCalves = calves;
      _applyFilters();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> result = List.from(_allCalves);

    // Search by tag
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      result = result.where((calf) {
        return calf['tag'].toString().contains(query);
      }).toList();
    }

    // Sort by tag
    result.sort((a, b) =>
        _sortOrder == 'asc' ? a['tag'].compareTo(b['tag']) : b['tag'].compareTo(a['tag']));

    // Range filter
    final startTag = int.tryParse(_startTagController.text);
    final endTag = int.tryParse(_endTagController.text);

    if (startTag != null && endTag != null) {
      result = result.where((calf) {
        final tag = int.tryParse(calf['tag'].toString()) ?? 0;
        return tag >= startTag && tag <= endTag;
      }).toList();
    }

    setState(() {
      _filteredCalves = result;
    });
  }

  void _toggleSelectAllVisible() {
    setState(() {
      if (_selectedCalfIds.length == _filteredCalves.length &&
          _filteredCalves.isNotEmpty) {
        _selectedCalfIds.clear();
      } else {
        _selectedCalfIds =
            _filteredCalves.map<int>((calf) => calf['id'] as int).toSet();
      }
    });
  }

  Future<void> _saveGroup() async {
    final name = _groupNameController.text.trim();

    if (name.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group name is required.')),
      );
      return;
    }

    if (_selectedCalfIds.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one calf.')),
      );
      return;
    }

    // Insert group
    final groupId = await _db.insertGroup({'name': name});

    // Insert members
    for (final calfId in _selectedCalfIds) {
      await _db.insertGroupMember({
        'group_id': groupId,
        'calf_id': calfId,
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Group "$name" created with ${_selectedCalfIds.length} calves.',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _startTagController.dispose();
    _endTagController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Group'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group name
            TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),

            const SizedBox(height: 16),

            // Search
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(labelText: 'Search by Tag'),
              onChanged: (_) => _applyFilters(),
            ),

            const SizedBox(height: 16),

            // Sort
            Row(
              children: [
                const Text('Sort by Tag:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _sortOrder,
                  items: const [
                    DropdownMenuItem(value: 'asc', child: Text('Ascending')),
                    DropdownMenuItem(value: 'desc', child: Text('Descending')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sortOrder = value!;
                      _applyFilters();
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Range selection
            ExpansionTile(
              title: const Text('Select by Range'),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _startTagController,
                        decoration:
                            const InputDecoration(labelText: 'Start Tag'),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _applyFilters(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _endTagController,
                        decoration: const InputDecoration(labelText: 'End Tag'),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _applyFilters(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _toggleSelectAllVisible,
                  child: const Text('Select All in Range'),
                ),
                const SizedBox(height: 12),
              ],
            ),

            const SizedBox(height: 16),

            // Select All / Clear
            Row(
              children: [
                ElevatedButton(
                  onPressed: _toggleSelectAllVisible,
                  child: Text(
                    _selectedCalfIds.length == _filteredCalves.length &&
                            _filteredCalves.isNotEmpty
                        ? 'Clear All'
                        : 'Select All',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Calf list with checkboxes
            Text(
              'Calves (${_filteredCalves.length}):',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Container(
              height: 350,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                itemCount: _filteredCalves.length,
                itemBuilder: (context, index) {
                  final calf = _filteredCalves[index];
                  final id = calf['id'] as int;

                  return CheckboxListTile(
                    title: Text('Tag: ${calf['tag']}'),
                    subtitle: Text('Sex: ${calf['sex']}'),
                    value: _selectedCalfIds.contains(id),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedCalfIds.add(id);
                        } else {
                          _selectedCalfIds.remove(id);
                        }
                      });
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            Center(
              child: ElevatedButton(
                onPressed: _saveGroup,
                child: const Text('Save Group'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}