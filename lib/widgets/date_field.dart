import 'package:flutter/material.dart';

class DateField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onPick;

  const DateField({
    super.key,
    required this.controller,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: "Date",
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: onPick,
        ),
      ),
    );
  }
}

Future<void> pickDate(
  BuildContext context,
  TextEditingController controller,
) async {
  final now = DateTime.now();

  final picked = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(1990),
    lastDate: now,
  );

  if (picked != null) {
    controller.text =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
  }
}
