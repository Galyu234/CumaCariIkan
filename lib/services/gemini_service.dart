import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:google_generative_ai/google_generative_ai.dart' as gai;
import 'package:http/http.dart' as http;
import 'package:project_cumacariikan/core/constants/app_constants.dart';
import 'package:project_cumacariikan/models/scan_model.dart';

class GeminiService {
  GenerativeModel? _model;
  bool _isInitialized = false;

  // # bagian konfigurasi daftar model dan sistem prompt Gemini AI
  /// Menyimpan model terakhir yang berhasil agar pemindaian berikutnya langsung cepat
  static String? _lastWorkingModel;
  static String? get lastWorkingModel => _lastWorkingModel;

  /// Daftar kandidat model multimodal aktif, diurutkan dari yang paling stabil & cepat
  static const List<String> _fallbackModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.6-flash',
    'gemini-3.1-flash-lite',
    'gemini-flash-lite-latest',
    'gemini-flash-latest',
    'gemini-3.8-flash',
    'gemini-3.7-flash',
    'gemini-3.5-flash',
    'gemini-4-hydrogen',
  ];

  void initModel({String? modelName}) {
    final targetModel = modelName ?? _lastWorkingModel ?? _fallbackModels.first;
    try {
      _model = FirebaseAI.googleAI().generativeModel(
        model: targetModel,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.2,
        ),
      );
      _isInitialized = true;
    } catch (e) {
      debugPrint('Firebase AI initialization notice: $e');
      _isInitialized = false;
    }
  }

  static const String _systemPrompt = '''
Anda adalah ahli biologi perikanan (ikhtiologis) dan sistem pengenal citra biota air untuk aplikasi CumaCariIkan.
Tugas Anda adalah menganalisis gambar dan mengidentifikasi apakah objek utama pada gambar adalah ikan atau bukan.

ATURAN UTAMA:
1. Tentukan apakah objek utama merupakan ikan.
2. Jika objek BUKAN ikan (misalnya orang, batu, perahu, tumbuhan darat, sampah, hewan non-ikan), set status ke "NOT_FISH".
3. Jika objek KEMUNGKINAN ikan tetapi gambar terlalu kabur, buram, tertutup, atau tidak cukup detail untuk mengenali spesiesnya dengan pasti, set status ke "UNCERTAIN".
4. Jika objek merupakan ikan dan spesiesnya dapat diidentifikasi, set status ke "FISH_IDENTIFIED".
5. Gunakan Bahasa Indonesia untuk deskripsi dan karakteristik fisik.
6. Jangan mengarang data ilmiah atau taksonomi. Jika informasi tertentu tidak diketahui, kembalikan nilai null.
7. Bedakan ukuran umum spesies (typical size) dengan ukuran aktual ikan pada foto (jangan klaim berat atau panjang dapat diukur pasti dari foto 2D biasa).
8. Habitat hanya bernilai salah satu dari: "Freshwater", "Saltwater", "Brackish", atau null jika bukan ikan / tidak diketahui.
9. ConfidenceLevel hanya bernilai salah satu dari: "high", "medium", "low".
10. confidencePercentage adalah angka desimal (0.0 - 100.0) yang merepresentasikan tingkat keyakinan AI terhadap identifikasi. Contoh: 94.5

Wajib mengembalikan format JSON murni dengan struktur berikut:
{
  "status": "FISH_IDENTIFIED" | "UNCERTAIN" | "NOT_FISH",
  "commonName": "Nama umum ikan dalam Bahasa Indonesia atau null",
  "scientificName": "Nama latin / ilmiah ikan atau null",
  "family": "Nama famili ikan atau null",
  "habitat": "Freshwater" | "Saltwater" | "Brackish" | null,
  "confidenceLevel": "high" | "medium" | "low",
  "confidencePercentage": 85.5,
  "description": "Deskripsi informatif ikan dalam Bahasa Indonesia atau penjelasan mengapa bukan ikan",
  "physicalTraits": ["Ciri fisik 1", "Ciri fisik 2"],
  "distribution": "Persebaran geografis atau null",
  "typicalSize": "Rentang ukuran umum spesies dewasa atau null",
  "conservationStatus": "Status konservasi (misal IUCN: Least Concern, Endangered) atau null",
  "interestingFacts": ["Fakta menarik 1", "Fakta menarik 2"]
}
''';

  // # bagian mekanisme auto-fallback REST API dan discovery model aktif
  /// Menyusun urutan model dengan menempatkan model terakhir yang sukses di urutan pertama
  List<String> _buildOrderedModelList() {
    if (_lastWorkingModel == null) {
      return List<String>.from(_fallbackModels);
    }
    return [
      _lastWorkingModel!,
      ..._fallbackModels.where((m) => m != _lastWorkingModel),
    ];
  }

  /// Mencoba mengirim permintaan analisis gambar ke satu model via REST API
  Future<ScanModel?> _tryRestModel({
    required String modelName,
    required String base64Image,
    required String scanId,
    required String imageUrl,
  }) async {
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=${AppConstants.geminiApiKey}',
      );

      final requestBody = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': _systemPrompt},
              {
                'inline_data': {
                  'mime_type': 'image/jpeg',
                  'data': base64Image,
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'temperature': 0.2,
        }
      });

      final httpResponse = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: requestBody,
          )
          .timeout(const Duration(seconds: 8));

      if (httpResponse.statusCode == 200) {
        final Map<String, dynamic> responseJson = jsonDecode(httpResponse.body);
        final candidates = responseJson['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content?['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final text = parts[0]['text'] as String?;
            if (text != null && text.isNotEmpty) {
              final result = _parseJsonResponse(text, scanId, imageUrl);
              _lastWorkingModel = modelName;
              debugPrint('Berhasil identifikasi dengan model: $modelName');
              return result;
            }
          }
        }
      } else {
        debugPrint(
          'REST API ($modelName) status ${httpResponse.statusCode}: beralih ke model berikutnya...',
        );
      }
    } catch (e) {
      debugPrint('REST API ($modelName) gagal/timeout: $e. Beralih ke model berikutnya...');
    }
    return null;
  }

  /// Menemukan model aktif secara dinamis dari endpoint daftar model jika daftar statis gagal semua
  Future<List<String>> _discoverActiveModels(Set<String> alreadyTried) async {
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models?key=${AppConstants.geminiApiKey}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return [];

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final models = data['models'] as List? ?? [];
      final discovered = <String>[];

      for (final item in models) {
        final rawName = item['name'] as String? ?? '';
        final methods = List<String>.from(item['supportedGenerationMethods'] ?? []);
        if (!methods.contains('generateContent')) continue;

        final shortName = rawName.replaceFirst('models/', '');
        final lower = shortName.toLowerCase();

        // Filter khusus model multimodal teks+gambar umum (hindari TTS, image-gen, embedding, dll)
        if (!lower.startsWith('gemini-')) continue;
        if (lower.contains('tts') ||
            lower.contains('image') ||
            lower.contains('nano-banana') ||
            lower.contains('embedding') ||
            lower.contains('transcribe') ||
            lower.contains('robotics') ||
            lower.contains('computer-use') ||
            lower.contains('deep-research')) {
          continue;
        }
        if (!alreadyTried.contains(shortName)) {
          discovered.add(shortName);
        }
      }
      return discovered;
    } catch (e) {
      debugPrint('Dynamic model discovery failed: $e');
      return [];
    }
  }

  // # bagian alur utama analisis gambar ikan dengan auto-fallback
  // Analyze Image Bytes (Cross-platform: Web, Android, iOS)
  Future<ScanModel> analyzeImage({
    required Uint8List imageBytes,
    required String scanId,
    required String imageUrl,
  }) async {
    final modelCandidates = _buildOrderedModelList();
    final triedModels = <String>{};

    // JALUR 1: Direct Google AI REST API dengan cascade cepat (timeout 8s per model)
    if (AppConstants.geminiApiKey.isNotEmpty) {
      final base64Image = base64Encode(imageBytes);

      for (final modelName in modelCandidates) {
        triedModels.add(modelName);
        final result = await _tryRestModel(
          modelName: modelName,
          base64Image: base64Image,
          scanId: scanId,
          imageUrl: imageUrl,
        );
        if (result != null) return result;
      }

      // JALUR 1B: Jika seluruh daftar utama gagal, cari model aktif lain secara otomatis
      final extraModels = await _discoverActiveModels(triedModels);
      for (final modelName in extraModels.take(4)) {
        final result = await _tryRestModel(
          modelName: modelName,
          base64Image: base64Image,
          scanId: scanId,
          imageUrl: imageUrl,
        );
        if (result != null) return result;
      }
    }

    // JALUR 2: Fallback ke Firebase AI Logic
    if (!_isInitialized || _model == null) {
      initModel();
    }
    if (_isInitialized && _model != null) {
      try {
        final content = [
          Content.multi([
            TextPart(_systemPrompt),
            InlineDataPart('image/jpeg', imageBytes),
          ])
        ];

        final response = await _model!
            .generateContent(content)
            .timeout(const Duration(seconds: 6));
        final responseText = response.text;
        if (responseText != null && responseText.isNotEmpty) {
          return _parseJsonResponse(responseText, scanId, imageUrl);
        }
      } catch (firebaseAiErr) {
        debugPrint('Firebase AI Logic skip: $firebaseAiErr');
      }
    }

    // JALUR 3: Fallback terakhir via Google Generative AI SDK
    if (AppConstants.geminiApiKey.isNotEmpty) {
      for (final modelName in modelCandidates.take(2)) {
        try {
          final gaiModel = gai.GenerativeModel(
            model: modelName,
            apiKey: AppConstants.geminiApiKey,
            generationConfig: gai.GenerationConfig(
              responseMimeType: 'application/json',
              temperature: 0.2,
            ),
          );

          final gaiContent = [
            gai.Content.multi([
              gai.TextPart(_systemPrompt),
              gai.DataPart('image/jpeg', imageBytes),
            ])
          ];

          final response = await gaiModel
              .generateContent(gaiContent)
              .timeout(const Duration(seconds: 8));
          final responseText = response.text;
          if (responseText != null && responseText.isNotEmpty) {
            final parsed = _parseJsonResponse(responseText, scanId, imageUrl);
            _lastWorkingModel = modelName;
            return parsed;
          }
        } catch (gaiErr) {
          debugPrint('Google Generative AI SDK ($modelName) notice: $gaiErr');
        }
      }
    }

    // Jika seluruh model dan jalur gagal
    throw 'AI_SERVICE_ERROR: Semua model Gemini AI sedang tidak tersedia atau sibuk. Pastikan koneksi internet aktif lalu coba beberapa saat lagi.';
  }

  // # bagian parsing dan sanitasi respons JSON dari Gemini
  ScanModel _parseJsonResponse(String responseText, String scanId, String imageUrl) {
    final Map<String, dynamic> jsonMap = jsonDecode(_sanitizeJson(responseText));

    return ScanModel(
      id: scanId,
      imageUrl: imageUrl,
      status: jsonMap['status'] ?? 'UNCERTAIN',
      commonName: jsonMap['commonName'],
      scientificName: jsonMap['scientificName'],
      family: jsonMap['family'],
      habitat: jsonMap['habitat'],
      confidenceLevel: jsonMap['confidenceLevel'] ?? 'medium',
      confidencePercentage: (jsonMap['confidencePercentage'] as num?)?.toDouble(),
      description: jsonMap['description'],
      physicalTraits: List<String>.from(jsonMap['physicalTraits'] ?? []),
      distribution: jsonMap['distribution'],
      typicalSize: jsonMap['typicalSize'],
      conservationStatus: jsonMap['conservationStatus'],
      interestingFacts: List<String>.from(jsonMap['interestingFacts'] ?? []),
      createdAt: DateTime.now(),
    );
  }

  String _sanitizeJson(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }
}
