import 'package:flutter/material.dart';

class BirthSection extends StatelessWidget {
  final TextEditingController birthDateController;
  final TextEditingController birthWeightController;
  final VoidCallback onPickBirthDate;

  const BirthSection({
    super.key,
    required this.birthDateController,
    required this.birthWeightController,
    required this.onPickBirthDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Birth Info", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),

        // Birth Date
        TextFormField(
          controller: birthDateController,
          readOnly: true,
          decoration: InputDecoration(
            labelText: "Birth Date",
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: onPickBirthDate,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Birth Weight
        TextFormField(
          controller: birthWeightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Birth Weight (lbs)"),
        ),
      ],
    );
  }
}
