import 'package:flutter/material.dart';
import 'database_helper.dart';

class AddCalfScreen extends StatelessWidget {
  const AddCalfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Calf'),
      ),
      body: const AddCalfForm(),
    );
  }
}

class AddCalfForm extends StatefulWidget {
  const AddCalfForm({super.key});

  @override
  State<AddCalfForm> createState() => _AddCalfFormState();
}

class _AddCalfFormState extends State<AddCalfForm> {
  // Text controllers
  final tagController = TextEditingController();
  final birthDateController = TextEditingController();
  final birthWeightController = TextEditingController();
  final colorController = TextEditingController();
  final breedController = TextEditingController();
  final pastureController = TextEditingController();
  final notesController = TextEditingController();
  final sireIdController = TextEditingController();
  final damIdController = TextEditingController();

  // Dropdown values
  String? sex;
  String? aiOrNatural;

  // Checkboxes
  bool isTwin = false;

  @override
  void dispose() {
    tagController.dispose();
    birthDateController.dispose();
    birthWeightController.dispose();
    colorController.dispose();
    breedController.dispose();
    pastureController.dispose();
    notesController.dispose();
    sireIdController.dispose();
    damIdController.dispose();
    super.dispose();
  }

  Future<void> _saveCalf() async {
    if (tagController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tag is required')),
      );
      return;
    }

    final calf = {
      'tag': tagController.text.trim(),
      'birth_date': birthDateController.text.trim(),
      'sex': sex,
      'birth_weight': int.tryParse(birthWeightController.text.trim()),
      'color': colorController.text.trim(),
      'breed': breedController.text.trim(),
      'sire_id': sireIdController.text.trim(),
      'dam_id': damIdController.text.trim(),
      'ai_or_natural': aiOrNatural,
      'twin_flag': isTwin ? 1 : 0,
      'pasture': pastureController.text.trim(),
      'notes': notesController.text.trim(),
    };

    await DatabaseHelper.instance.insertCalf(calf);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Calf Saved'),
          content: const Text('The calf record has been saved successfully.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    // Clear form
    tagController.clear();
    birthDateController.clear();
    birthWeightController.clear();
    colorController.clear();
    breedController.clear();
    sireIdController.clear();
    damIdController.clear();
    pastureController.clear();
    notesController.clear();

    setState(() {
      sex = null;
      aiOrNatural = null;
      isTwin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: tagController,
            decoration: const InputDecoration(
              labelText: 'Tag (required)',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: birthDateController,
            decoration: const InputDecoration(
              labelText: 'Birth Date (MM/DD/YYYY)',
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: sex,
            items: const [
              DropdownMenuItem(value: 'Bull', child: Text('Bull')),
              DropdownMenuItem(value: 'Heifer', child: Text('Heifer')),
            ],
            onChanged: (value) => setState(() => sex = value),
            decoration: const InputDecoration(labelText: 'Sex'),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: birthWeightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Birth Weight',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: colorController,
            decoration: const InputDecoration(
              labelText: 'Color',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: breedController,
            decoration: const InputDecoration(
              labelText: 'Breed',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: sireIdController,
            decoration: const InputDecoration(
              labelText: 'Sire ID',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: damIdController,
            decoration: const InputDecoration(
              labelText: 'Dam ID',
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: aiOrNatural,
            items: const [
              DropdownMenuItem(value: 'AI', child: Text('AI')),
              DropdownMenuItem(value: 'Natural', child: Text('Natural')),
              DropdownMenuItem(value: 'Unknown', child: Text('Unknown')),
            ],
            onChanged: (value) => setState(() => aiOrNatural = value),
            decoration: const InputDecoration(labelText: 'AI or Natural'),
          ),
          const SizedBox(height: 16),

          CheckboxListTile(
            title: const Text('Twin'),
            value: isTwin,
            onChanged: (value) async {
              if (value == true) {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Mark as Twin'),
                    content: const Text('Do you want to mark this calf as a twin?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) setState(() => isTwin = true);
              } else {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Remove Twin Status'),
                    content: const Text('Do you want to remove the twin marking?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) setState(() => isTwin = false);
              }
            },
          ),
          const SizedBox(height: 16),

          TextField(
            controller: pastureController,
            decoration: const InputDecoration(
              labelText: 'Pasture',
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _saveCalf,
            child: const Text('Save Calf'),
          ),
        ],
      ),
    );
  }
}

