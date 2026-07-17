import 'package:flutter/material.dart';
import 'package:ranch_app/models/animal.dart';

class MassPrintScreen extends StatefulWidget {
  final Animal animal;

  final Future<void> Function({
    required bool includePhoto,
    required bool includeNotes,
    required bool includeWeaning,
    required bool includeTreatments,
    required bool includeVaccinations,
    required bool includeSales,
  }) onPrint;

  const MassPrintScreen({
    super.key,
    required this.animal,
    required this.onPrint,
  });

  @override
  State<MassPrintScreen> createState() => _MassPrintScreenState();
}

class _MassPrintScreenState extends State<MassPrintScreen> {
  bool includePhoto = true;
  bool includeNotes = true;
  bool includeWeaning = true;
  bool includeTreatments = true;
  bool includeVaccinations = true;
  bool includeSales = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Print Animal Records"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _toggleCard(
            title: "Include Photo",
            value: includePhoto,
            onChanged: (v) => setState(() => includePhoto = v),
          ),
          _toggleCard(
            title: "Include Notes",
            value: includeNotes,
            onChanged: (v) => setState(() => includeNotes = v),
          ),
          _toggleCard(
            title: "Include Weaning Records",
            value: includeWeaning,
            onChanged: (v) => setState(() => includeWeaning = v),
          ),
          _toggleCard(
            title: "Include Treatment Records",
            value: includeTreatments,
            onChanged: (v) => setState(() => includeTreatments = v),
          ),
          _toggleCard(
            title: "Include Vaccination Records",
            value: includeVaccinations,
            onChanged: (v) => setState(() => includeVaccinations = v),
          ),
          _toggleCard(
            title: "Include Sales Records",
            value: includeSales,
            onChanged: (v) => setState(() => includeSales = v),
          ),
        ],
      ),

      // ⭐ SAFEAREA + PADDING FIX FOR PRINT BUTTON
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (!mounted) return;

                await widget.onPrint(
                  includePhoto: includePhoto,
                  includeNotes: includeNotes,
                  includeWeaning: includeWeaning,
                  includeTreatments: includeTreatments,
                  includeVaccinations: includeVaccinations,
                  includeSales: includeSales,
                );

                if (!mounted) return;

                // ignore: use_build_context_synchronously
                Navigator.pop(context);
              },
              child: const Text("Print All Records"),
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggleCard({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        title: Text(title),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}




