import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:project_cumacariikan/core/constants/app_constants.dart';

class ImageService {
  // # bagian kompresi dan resize gambar utama
  // Compress and resize image bytes (Cross-platform: Web, Android, iOS)
  static Future<Uint8List> compressAndResizeBytes(Uint8List bytes) async {
    try {
      // If already reasonably small (< 800 KB), return directly to avoid main-thread freeze
      if (bytes.lengthInBytes <= 800 * 1024) {
        return bytes;
      }

      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) {
        return bytes;
      }

      // Resize if exceeds max dimension
      img.Image resizedImage = decodedImage;
      if (decodedImage.width > AppConstants.maxImageWidth ||
          decodedImage.height > AppConstants.maxImageHeight) {
        resizedImage = img.copyResize(
          decodedImage,
          width: decodedImage.width > decodedImage.height
              ? AppConstants.maxImageWidth
              : null,
          height: decodedImage.height >= decodedImage.width
              ? AppConstants.maxImageHeight
              : null,
        );
      }

      // Encode to JPEG
      final compressedBytes = img.encodeJpg(
        resizedImage,
        quality: AppConstants.imageQuality,
      );

      return Uint8List.fromList(compressedBytes);
    } catch (e) {
      debugPrint('Image compression notice: $e');
      return bytes;
    }
  }

  // # bagian konversi thumbnail ringkas ke base64 Data URI untuk Firestore
  /// Mengompres gambar menjadi thumbnail ringkas (`data:image/jpeg;base64,...`)
  /// agar dapat disimpan langsung di Cloud Firestore secara permanen meski Firebase Storage belum aktif.
  static Future<String> compressToDataUri(
    Uint8List bytes, {
    int maxDimension = 420,
    int quality = 65,
  }) async {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        // Fallback jika gagal decode: hanya encode jika ukuran <= 250 KB
        if (bytes.lengthInBytes <= 250 * 1024) {
          return 'data:image/jpeg;base64,${base64Encode(bytes)}';
        }
        return '';
      }

      img.Image resized = decoded;
      if (decoded.width > maxDimension || decoded.height > maxDimension) {
        resized = img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? maxDimension : null,
          height: decoded.height > decoded.width ? maxDimension : null,
        );
      }

      var jpgBytes = img.encodeJpg(resized, quality: quality);

      // Pastikan ukuran tetap aman (< 180 KB) untuk dokumen Firestore
      if (jpgBytes.length > 180 * 1024) {
        final smaller = img.copyResize(
          resized,
          width: resized.width >= resized.height ? 280 : null,
          height: resized.height > resized.width ? 280 : null,
        );
        jpgBytes = img.encodeJpg(smaller, quality: 55);
      }

      return 'data:image/jpeg;base64,${base64Encode(jpgBytes)}';
    } catch (e) {
      debugPrint('Error compressing image to data URI: $e');
      if (bytes.lengthInBytes <= 250 * 1024) {
        return 'data:image/jpeg;base64,${base64Encode(bytes)}';
      }
      return '';
    }
  }

  // # bagian validasi ukuran gambar maksimal
  // Validate image size in bytes
  static bool validateImageBytes(Uint8List bytes) {
    return bytes.lengthInBytes <= AppConstants.maxImageSizeBytes;
  }
}
