import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../../core/constants/app_constants.dart';

// توليد embeddings باستخدام Gemini AI
class GeminiEmbeddingService {
  static final GeminiEmbeddingService _instance = GeminiEmbeddingService._internal();
  factory GeminiEmbeddingService() => _instance;
  GeminiEmbeddingService._internal();

  final Logger _logger = Logger();

  void initialize() {
    try {
      _logger.i('Gemini Embedding Service initialized');
    } catch (e) {
      _logger.e('Failed to initialize Gemini Embedding Service: $e');
      rethrow;
    }
  }

  Future<EmbeddingVector> embedText(String text, {String taskType = 'retrieval_document'}) async {
    try {
      _logger.d('Generating embedding for text: ${text.substring(0, text.length > 50 ? 50 : text.length)}...');
      
      final response = await _callEmbeddingAPI(text, taskType: taskType);
      
      return EmbeddingVector(
        values: List<double>.from(response['values']),
        taskType: taskType,
        text: text,
      );
    } catch (e) {
      _logger.e('Error generating embedding: $e');
      rethrow;
    }
  }

  Future<List<EmbeddingVector>> embedBatch(List<String> texts, {String taskType = 'retrieval_document'}) async {
    try {
      _logger.d('Generating embeddings for batch of ${texts.length} texts');
      
      final results = <EmbeddingVector>[];
      for (int i = 0; i < texts.length; i += 10) {
        final batch = texts.skip(i).take(10).toList();
        
        for (final text in batch) {
          try {
            final embedding = await embedText(text, taskType: taskType);
            results.add(embedding);
          } catch (e) {
            _logger.w('Failed to embed text in batch: $e');
          }
        }
        
        if (i + 10 < texts.length) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
      
      return results;
    } catch (e) {
      _logger.e('Error generating batch embeddings: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _callEmbeddingAPI(String text, {String taskType = 'retrieval_document'}) async {
    try {
      final apiKey = AppConstants.geminiApiKey;
      final url = 'https://generativelanguage.googleapis.com/v1beta/models/embedding-001:embedContent';
      
      final requestBody = {
        'model': 'models/embedding-001',
        'content': {
          'parts': [
            {'text': text}
          ]
        },
        'taskType': taskType,
      };

      final response = await http.post(
        Uri.parse('$url?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final embedding = jsonResponse['embedding'];
        return {
          'values': embedding['values'] as List,
        };
      } else {
        throw Exception('Gemini Embedding API returned status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      _logger.e('Error calling Gemini Embedding API: $e');
      rethrow;
    }
  }

  static double cosineSimilarity(List<double> vectorA, List<double> vectorB) {
    if (vectorA.length != vectorB.length) {
      throw ArgumentError('Vectors must have the same length');
    }

    double dotProduct = 0.0;
    double magnitudeA = 0.0;
    double magnitudeB = 0.0;

    for (int i = 0; i < vectorA.length; i++) {
      dotProduct += vectorA[i] * vectorB[i];
      magnitudeA += vectorA[i] * vectorA[i];
      magnitudeB += vectorB[i] * vectorB[i];
    }

    magnitudeA = sqrt(magnitudeA);
    magnitudeB = sqrt(magnitudeB);

    if (magnitudeA == 0.0 || magnitudeB == 0.0) {
      return 0.0;
    }

    return dotProduct / (magnitudeA * magnitudeB);
  }
}

class EmbeddingVector {
  final List<double> values;
  final String taskType;
  final String text;
  final DateTime? timestamp;

  EmbeddingVector({
    required this.values,
    required this.taskType,
    required this.text,
    this.timestamp,
  });

  factory EmbeddingVector.fromJson(Map<String, dynamic> json) {
    return EmbeddingVector(
      values: List<double>.from(json['values']),
      taskType: json['taskType'] as String,
      text: json['text'] as String,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'values': values,
      'taskType': taskType,
      'text': text,
      'timestamp': timestamp?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'EmbeddingVector(dimensions: ${values.length}, taskType: $taskType, text: ${text.length} chars)';
  }
}


