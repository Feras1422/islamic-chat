import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'gemini_embedding_service.dart';

// تخزين embeddings محلياً للبحث السريع
class VectorStore {
  static final VectorStore _instance = VectorStore._internal();
  factory VectorStore() => _instance;
  VectorStore._internal();

  final Logger _logger = Logger();
  static const String _embeddingKey = 'faq_embeddings_v1';
  static const String _metadataKey = 'faq_metadata_v1';

  Future<void> saveEmbeddings(Map<int, EmbeddingVector> embeddings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final embeddingsJson = <String, dynamic>{};
      for (final entry in embeddings.entries) {
        embeddingsJson[entry.key.toString()] = entry.value.toJson();
      }
      
      await prefs.setString(_embeddingKey, json.encode(embeddingsJson));
      _logger.d('Saved ${embeddings.length} embeddings to cache');
    } catch (e) {
      _logger.e('Error saving embeddings: $e');
    }
  }

  Future<Map<int, EmbeddingVector>> loadEmbeddings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final embeddingsJson = prefs.getString(_embeddingKey);
      
      if (embeddingsJson == null) {
        return {};
      }
      
      final decoded = json.decode(embeddingsJson) as Map<String, dynamic>;
      final embeddings = <int, EmbeddingVector>{};
      
      for (final entry in decoded.entries) {
        final id = int.parse(entry.key);
        final data = entry.value as Map<String, dynamic>;
        embeddings[id] = EmbeddingVector.fromJson(data);
      }
      
      _logger.d('Loaded ${embeddings.length} embeddings from cache');
      return embeddings;
    } catch (e) {
      _logger.e('Error loading embeddings: $e');
      return {};
    }
  }

  Future<void> saveMetadata(Map<int, Map<String, dynamic>> metadata) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_metadataKey, json.encode(metadata));
      _logger.d('Saved metadata for ${metadata.length} FAQs');
    } catch (e) {
      _logger.e('Error saving metadata: $e');
    }
  }

  Future<Map<int, Map<String, dynamic>>> loadMetadata() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final metadataJson = prefs.getString(_metadataKey);
      
      if (metadataJson == null) {
        return {};
      }
      
      final decoded = json.decode(metadataJson) as Map<String, dynamic>;
      final metadata = <int, Map<String, dynamic>>{};
      
      for (final entry in decoded.entries) {
        final id = int.parse(entry.key);
        metadata[id] = entry.value as Map<String, dynamic>;
      }
      
      return metadata;
    } catch (e) {
      _logger.e('Error loading metadata: $e');
      return {};
    }
  }

  // البحث عن نصوص مشابهة باستخدام cosine similarity بين embeddings
  // الخوارزمية: 1. تحسب cosine similarity بين query vector وكل embedding مخزن
  // 2. ترتب النتائج حسب درجة التشابه (من الأعلى إلى الأدنى)
  // 3. ترجع أفضل topK نتائج
  Future<List<VectorSearchResult>> searchSimilar(
    EmbeddingVector queryVector,
    int topK, {
    Map<int, EmbeddingVector>? cachedEmbeddings,
  }) async {
    try {
      final embeddings = cachedEmbeddings ?? await loadEmbeddings();
      
      if (embeddings.isEmpty) {
        _logger.w('No embeddings available for search');
        return [];
      }

      final results = <VectorSearchResult>[];
      
      for (final entry in embeddings.entries) {
        final similarity = GeminiEmbeddingService.cosineSimilarity(
          queryVector.values,
          entry.value.values,
        );
        
        results.add(VectorSearchResult(
          faqId: entry.key,
          similarity: similarity,
          embedding: entry.value,
        ));
      }
      
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      final topResults = results.take(topK).toList();
      
      _logger.d('Found ${topResults.length} similar vectors, top similarity: ${topResults.isNotEmpty ? topResults.first.similarity.toStringAsFixed(3) : 0.0}');
      
      return topResults;
    } catch (e) {
      _logger.e('Error searching vectors: $e');
      return [];
    }
  }

  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_embeddingKey);
      await prefs.remove(_metadataKey);
      _logger.d('Cleared vector cache');
    } catch (e) {
      _logger.e('Error clearing cache: $e');
    }
  }

  Future<bool> hasEmbeddings() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_embeddingKey);
  }

  Future<int> getEmbeddingCount() async {
    final embeddings = await loadEmbeddings();
    return embeddings.length;
  }
}

class VectorSearchResult {
  final int faqId;
  final double similarity;
  final EmbeddingVector embedding;

  VectorSearchResult({
    required this.faqId,
    required this.similarity,
    required this.embedding,
  });

  double get confidence => (similarity + 1.0) / 2.0;

  @override
  String toString() {
    return 'VectorSearchResult(faqId: $faqId, similarity: ${similarity.toStringAsFixed(3)}, confidence: ${confidence.toStringAsFixed(3)})';
  }
}










