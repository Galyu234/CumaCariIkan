import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ImageHelper {
  ImageHelper._();

  // # bagian dekode gambar base64 Data URI
  /// Mengekstrak bytes gambar dari string `data:image/...;base64,...`
  static Uint8List? decodeDataUri(String? source) {
    if (source == null || !source.startsWith('data:image')) {
      return null;
    }
    try {
      final commaIndex = source.indexOf(',');
      if (commaIndex == -1) return null;
      final base64Str = source.substring(commaIndex + 1);
      return base64Decode(base64Str);
    } catch (e) {
      debugPrint('Error decoding data URI image: $e');
      return null;
    }
  }

  // # bagian builder ImageProvider dan Widget gambar
  /// Menghasilkan [ImageProvider] yang aman untuk `DecorationImage` (avatar, dll.)
  static ImageProvider? buildImageProvider(String? url, {Uint8List? memoryBytes}) {
    if (memoryBytes != null) {
      return MemoryImage(memoryBytes);
    }
    if (url == null || url.isEmpty) {
      return null;
    }
    if (url.startsWith('data:image')) {
      final decoded = decodeDataUri(url);
      if (decoded != null) {
        return MemoryImage(decoded);
      }
      return null;
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url);
    }
    return null;
  }

  /// Membangun widget gambar yang mendukung memory bytes, base64 data URI, dan network URL
  static Widget buildImage({
    required String? imageUrl,
    Uint8List? memoryBytes,
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    required Widget fallback,
  }) {
    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('data:image')) {
        final decoded = decodeDataUri(imageUrl);
        if (decoded != null) {
          return Image.memory(
            decoded,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) => fallback,
          );
        }
      }

      if (imageUrl.startsWith('http://') ||
          imageUrl.startsWith('https://') ||
          imageUrl.startsWith('blob:')) {
        return Image.network(
          imageUrl,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) => fallback,
        );
      }
    }

    return fallback;
  }
}
