import 'package:flutter/material.dart';
import '../theme.dart';

class InfoRow extends StatelessWidget {
  final String label;
  final String? value;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: RanchTheme.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              (value != null && value!.trim().isNotEmpty) ? value! : '—',
              style: const TextStyle(
                fontSize: 16,
                color: RanchTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}