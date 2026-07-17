import 'package:flutter/material.dart';
import 'dart:io';
import '../theme.dart';

class PhotoPickerWidget extends StatelessWidget {
  final String? photoPath;
  final VoidCallback onPick;

  const PhotoPickerWidget({
    super.key,
    required this.photoPath,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: 140,
        width: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RanchTheme.saddleBrownLight),
          color: RanchTheme.surface,
        ),
        child: photoPath == null
            ? Icon(
                Icons.camera_alt,
                size: 48,
                color: RanchTheme.saddleBrownLight,
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image(
                  image: ResizeImage(
                    FileImage(File(photoPath!)),
                    width: 600,   // safe thumbnail size
                    height: 600,  // safe thumbnail size
                  ),
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }
}