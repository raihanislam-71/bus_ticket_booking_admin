// ignore_for_file: deprecated_member_use
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusImagePicker extends StatelessWidget {
  const AddBusImagePicker({
    super.key,
    required this.imageBytes,
    this.imageUrl = '',
    required this.fileName,
    required this.isUploading,
    required this.onPick,
    required this.onClear,
  });

  final Uint8List? imageBytes;
  final String imageUrl;
  final String fileName;
  final bool isUploading;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageBytes != null || imageUrl.isNotEmpty;
    final kb = imageBytes == null
        ? ''
        : '${(imageBytes!.lengthInBytes / 1024).toStringAsFixed(0)} KB';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bus Photo (User App Cover)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Compressed before saving to Cloudinary; displayed in original aspect in the User App.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        if (!hasImage)
          InkWell(
            onTap: isUploading ? null : onPick,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 28,
                    color: AppColors.blue,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Click to select bus photo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Auto-compressed to JPEG before Cloudinary upload',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 84,
                    height: 60,
                    color: AppColors.card,
                    child: imageBytes != null
                        ? Image.memory(imageBytes!, fit: BoxFit.contain)
                        : Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.muted,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        imageBytes == null
                            ? 'Existing Bus Photo'
                            : (fileName.isEmpty ? 'bus_photo.jpg' : fileName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUploading
                            ? 'Uploading compressed image ($kb)...'
                            : (imageBytes == null
                                  ? 'Saved in Cloudinary · Kept unless changed'
                                  : 'Compressed ($kb) · Ready for Cloudinary'),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: isUploading ? null : onPick,
                  child: const Text('Change'),
                ),
                IconButton(
                  onPressed: isUploading ? null : onClear,
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  tooltip: 'Remove photo',
                ),
              ],
            ),
          ),
      ],
    );
  }
}
