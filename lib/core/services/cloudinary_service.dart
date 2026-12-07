import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../constants/cloudinary_config.dart';

class CloudinaryService {
  /// Compresses [rawBytes] (resizes to max 1600px wide, JPEG quality 80).
  static Uint8List compressImageBytes(
    Uint8List rawBytes, {
    int maxWidth = 1600,
    int quality = 80,
  }) {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) return rawBytes;
    final resized = decoded.width > maxWidth
        ? img.copyResize(decoded, width: maxWidth)
        : decoded;
    return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }

  /// Uploads compressed image bytes to Cloudinary and returns `secure_url`.
  Future<String> uploadBusImage(
    Uint8List compressedBytes, {
    String fileName = 'bus_coach.jpg',
  }) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const FormatException(
        'Cloudinary is not configured. Set cloudName and uploadPreset in CloudinaryConfig.',
      );
    }

    final request = http.MultipartRequest('POST', CloudinaryConfig.uploadUri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = CloudinaryConfig.busImagesFolder
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          compressedBytes,
          filename: fileName.endsWith('.jpg') ? fileName : '$fileName.jpg',
        ),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FormatException(
        'Cloudinary upload failed (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final url = body['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw const FormatException('Cloudinary response missing secure_url.');
    }
    return url;
  }
}
