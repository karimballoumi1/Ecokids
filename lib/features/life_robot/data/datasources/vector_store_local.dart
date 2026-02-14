import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/document_chunk.dart';

/// Local in-memory vector store for similarity search
/// This implementation stores embeddings in memory and persists them using SharedPreferences
class VectorStoreLocal {
  final List<DocumentChunk> _chunks = [];
  static const String _storageKey = 'life_robot_vector_store';
  
  /// Initialize and load persisted chunks
  Future<void> initialize() async {
    await _loadFromDisk();
  }

  /// Add a single chunk to the vector store
  Future<void> addChunk(DocumentChunk chunk) async {
    _chunks.add(chunk);
    await _saveToDisk();
  }

  /// Add multiple chunks to the vector store
  Future<void> addChunks(List<DocumentChunk> chunks) async {
    _chunks.addAll(chunks);
    await _saveToDisk();
  }
  
  Future<void> _saveToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _chunks.map((chunk) => chunk.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(jsonList));
  }
  
  Future<void> _loadFromDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        _chunks.clear();
        _chunks.addAll(jsonList.map((json) => DocumentChunk.fromJson(json)).toList());
        print('Loaded ${_chunks.length} chunks from disk');
      } catch (e) {
        print('Error loading chunks from disk: $e');
      }
    }
  }

  /// Search for the most similar chunks to a query embedding
  /// Returns top [k] most similar chunks
  List<DocumentChunk> searchSimilar({
    required List<double> queryEmbedding,
    int k = 3,
    double minSimilarity = 0.0,
  }) {
    if (_chunks.isEmpty) {
      return [];
    }

    // Calculate similarity scores for all chunks
    final List<({DocumentChunk chunk, double score})> scores = [];
    
    for (final chunk in _chunks) {
      if (chunk.embedding.isEmpty) continue;
      
      final similarity = chunk.cosineSimilarity(queryEmbedding);
      if (similarity >= minSimilarity) {
        scores.add((chunk: chunk, score: similarity));
      }
    }

    // Sort by similarity score (descending)
    scores.sort((a, b) => b.score.compareTo(a.score));

    // Return top k chunks
    return scores
        .take(k)
        .map((record) => record.chunk)
        .toList();
  }

  /// Get all stored chunks
  List<DocumentChunk> getAllChunks() {
    return List.unmodifiable(_chunks);
  }

  /// Get total number of chunks
  int get size => _chunks.length;

  /// Clear all chunks from the store
  Future<void> clear() async {
    _chunks.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Check if the store is empty
  bool get isEmpty => _chunks.isEmpty;

  /// Search and return chunks with their similarity scores
  List<({DocumentChunk chunk, double score})> searchWithScores({
    required List<double> queryEmbedding,
    int k = 3,
    double minSimilarity = 0.0,
  }) {
    if (_chunks.isEmpty) {
      return [];
    }

    final List<({DocumentChunk chunk, double score})> scores = [];
    
    for (final chunk in _chunks) {
      if (chunk.embedding.isEmpty) continue;
      
      final similarity = chunk.cosineSimilarity(queryEmbedding);
      if (similarity >= minSimilarity) {
        scores.add((chunk: chunk, score: similarity));
      }
    }

    scores.sort((a, b) => b.score.compareTo(a.score));

    return scores.take(k).toList();
  }

  /// Get chunks by IDs
  List<DocumentChunk> getChunksByIds(List<String> ids) {
    return _chunks.where((chunk) => ids.contains(chunk.id)).toList();
  }

  /// Remove a chunk by ID
  bool removeChunk(String id) {
    final initialLength = _chunks.length;
    _chunks.removeWhere((chunk) => chunk.id == id);
    return _chunks.length < initialLength;
  }

  /// Update a chunk by ID
  bool updateChunk(String id, DocumentChunk newChunk) {
    final index = _chunks.indexWhere((chunk) => chunk.id == id);
    if (index != -1) {
      _chunks[index] = newChunk;
      return true;
    }
    return false;
  }
  /// Search for chunks containing keywords from the query
  List<DocumentChunk> searchByKeyword({
    required String query,
    int k = 3,
  }) {
    if (_chunks.isEmpty) return [];

    final queryWords = query.toLowerCase().split(' ').where((w) => w.length > 2).toList();
    if (queryWords.isEmpty) return _chunks.take(k).toList(); // Basic check
    
    final List<({DocumentChunk chunk, int score})> scores = [];
    
    for (final chunk in _chunks) {
        int matches = 0;
        final chunkLower = chunk.text.toLowerCase();
        for (final word in queryWords) {
            if (chunkLower.contains(word)) matches++;
        }
        
        // Bonus for exact phrase match
        if (chunkLower.contains(query.toLowerCase())) matches += 5;

        // Try to verify word boundaries roughly? No, keep it simple for now.
        
        if (matches > 0) {
            scores.add((chunk: chunk, score: matches));
        }
    }
    
    // Sort by matches desc
    scores.sort((a, b) => b.score.compareTo(a.score));
    
    return scores.take(k).map((e) => e.chunk).toList();
  }
}
