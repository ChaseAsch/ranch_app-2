import 'package:flutter/material.dart';
import '../theme.dart';

class RoundedTile extends StatelessWidget {
  final String? species;
  final double size;

  const RoundedTile({
    super.key,
    required this.species,
    this.size = 48,
  });

  IconData _getIcon() {
    switch (species?.toLowerCase()) {
      case 'cattle':
        return Icons.agriculture;
      case 'horse':
      case 'horses':
        return Icons.directions_run;
      case 'sheep':
        return Icons.grass;
      case 'goat':
      case 'goats':
        return Icons.pets;
      case 'pig':
      case 'pigs':
        return Icons.set_meal;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Icon(
      _getIcon(),
      size: size,
      color: RanchTheme.saddleBrownLight,
    );
  }
}