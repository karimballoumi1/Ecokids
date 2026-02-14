/// Domain entity representing a chunk of document text with its embedding
class DocumentChunk {
  final String id;
  final String text;
  final List<double> embedding;
  final Map<String, dynamic> metadata;

  DocumentChunk({
    required this.id,
    required this.text,
    required this.embedding,
    Map<String, dynamic>? metadata,
  }) : metadata = metadata ?? {};

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'embedding': embedding,
      'metadata': metadata,
    };
  }

  factory DocumentChunk.fromJson(Map<String, dynamic> json) {
    return DocumentChunk(
      id: json['id'] as String,
      text: json['text'] as String,
      embedding: (json['embedding'] as List).cast<double>(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  double cosineSimilarity(List<double> otherEmbedding) {
    if (embedding.length != otherEmbedding.length) {
      throw ArgumentError('Embedding dimensions must match');
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < embedding.length; i++) {
      dotProduct += embedding[i] * otherEmbedding[i];
      normA += embedding[i] * embedding[i];
      normB += otherEmbedding[i] * otherEmbedding[i];
    }

    if (normA == 0.0 || normB == 0.0) return 0.0;
    return dotProduct / (sqrt(normA) * sqrt(normB));
  }
}

double sqrt(double value) => value < 0 ? 0 : _sqrt(value);
double _sqrt(double x) {
  if (x == 0) return 0;
  double guess = x / 2;
  for (int i = 0; i < 10; i++) {
    guess = (guess + x / guess) / 2;
  }
  return guess;
}
