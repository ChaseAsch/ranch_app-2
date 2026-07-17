import 'dart:io';
import 'package:flutter/material.dart';

class PhotoSection extends StatelessWidget {
  final File? photoFile;
  final VoidCallback onPickPhoto;

  const PhotoSection({
    super.key,
    required this.photoFile,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Photo", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onPickPhoto,
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400),
              color: Colors.grey.shade200,
            ),
            child: photoFile == null
                ? const Center(child: Icon(Icons.camera_alt, size: 40))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image(
                      image: ResizeImage(
                        FileImage(photoFile!),
                        width: 600,   // safe thumbnail size
                        height: 600,  // safe thumbnail size
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
