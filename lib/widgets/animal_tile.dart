import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/animal.dart';

class AnimalTile extends StatelessWidget {
  final Animal animal;
  final bool isSelected;
  final VoidCallback onTap;

  const AnimalTile({
    super.key,
    required this.animal,
    required this.isSelected,
    required this.onTap,
  });

  // ------------------------------------------------------------
  // TAG COLOR RESOLUTION (kept as-is, real-world ear tag colors)
  // ------------------------------------------------------------
  Color _resolveTagColor() {
    final tagColorName = (animal.tagColor ?? '').toLowerCase();

    switch (tagColorName) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'pink':
        return Colors.pinkAccent;
      case 'white':
        return Colors.white;
      case 'black':
        return Colors.black87;
      case 'none':
        return const Color(0xFFEFEFEF);
      case 'other':
        return const Color(0xFFD0D0D0);
      default:
        return const Color(0xFFEFEFEF);
    }
  }

  // ------------------------------------------------------------
  // BADGE WIDGET (theme-aware)
  // ------------------------------------------------------------
  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SOLD / DEAD CHECKS (notes-based)
  // ------------------------------------------------------------
  bool _isAnimalSold(Animal a) =>
      (a.notes ?? '').toUpperCase().contains('[SOLD]');

  bool _isAnimalDead(Animal a) =>
      (a.notes ?? '').toUpperCase().contains('[DEAD]');

  @override
  Widget build(BuildContext context) {
    final tagColor = _resolveTagColor();

    final brightness = ThemeData.estimateBrightnessForColor(tagColor);
    final bool isDark = brightness == Brightness.dark;

    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color borderColor =
        isSelected ? RanchTheme.saddleBrownLight : RanchTheme.saddleBrownDark;

    final Color backgroundColor = isSelected
        ? Color.alphaBlend(
            RanchTheme.saddleBrownLight.withValues(alpha: 0.4),
            tagColor,
          )
        : tagColor;

    final String tagNumber = animal.tag;
    final String species = animal.species;
    final String sex = animal.sex;
    final String breed = animal.breed ?? '';

    final String line2 = [
      if (breed.isNotEmpty) breed,
      if (sex.isNotEmpty) sex,
    ].join(' • ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(6),
        child: DefaultTextStyle(
          style: TextStyle(color: textColor, fontSize: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------------------
              // TAG NUMBER + BADGES
              // ------------------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tagNumber,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // SOLD / DEAD BADGES
                  if (_isAnimalSold(animal)) _badge("SOLD", Colors.red),
                  if (_isAnimalDead(animal)) _badge("DEAD", Colors.grey),
                ],
              ),

              const SizedBox(height: 2),

              if (line2.isNotEmpty)
                Text(
                  line2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

              const Spacer(),

              // ------------------------------------------------------------
              // SPECIES CHIP
              // ------------------------------------------------------------
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    species,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}