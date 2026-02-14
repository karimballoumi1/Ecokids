import 'dart:io';
import '../../domain/entities/document_chunk.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_message.dart';
import '../../../../services/local_model_service.dart';
import 'vector_store_local.dart';
import 'document_processor.dart';

/// Main RAG (Retrieval-Augmented Generation) service
/// Orchestrates document processing, vector search, and chat generation
class RagService {
  final LocalModelService localModelService; // Added LocalModelService
  final VectorStoreLocal vectorStore;
  final DocumentProcessor documentProcessor;
  
  final List<ChatMessage> _chatHistory = [];
  
  RagService({
    required this.localModelService, // Required in constructor
    required this.vectorStore,
    required this.documentProcessor,
  });

  Future<void> initialize() async {
    await vectorStore.initialize();
  }

  /// Process and index a new PDF document
  /// This will clear the existing vector store and replace it with new data
  Future<void> updateDocument(
    File pdfFile, {
    void Function(double progress, String status)? onProgress,
  }) async {
    try {
      onProgress?.call(0.0, 'Starting document processing...');
      
      // Clear existing data
      await vectorStore.clear();
      _chatHistory.clear();
      
      onProgress?.call(0.1, 'Extracting text from PDF...');
      
      // Process the PDF and generate embeddings
      final chunks = await documentProcessor.processPdfDocument(
        pdfFile,
        onProgress: (progress) {
          final status = progress < 0.3
              ? 'Extracting text...'
              : progress < 0.5
                  ? 'Creating chunks...'
                  : 'Generating embeddings...';
          onProgress?.call(0.1 + (progress * 0.8), status);
        },
      );
      
      onProgress?.call(0.9, 'Storing embeddings...');
      
      // Add all chunks to vector store
      await vectorStore.addChunks(chunks);
      
      onProgress?.call(1.0, 'Document ready! ${chunks.length} chunks indexed.');
      
      print('Document processed: ${documentProcessor.getDocumentStats(chunks)}');
    } catch (e) {
      onProgress?.call(0.0, 'Error: $e');
      rethrow;
    }
  }

  /// Query the robot with RAG capabilities
  /// Returns the AI's response based on the user's query and relevant context
  Future<String> query(String userQuery, {int topK = 3, String? languageCode}) async {
    try {
      String? context;
      List<String>? relevantChunkIds;

      // If we have documents indexed, perform retrieval
      if (!vectorStore.isEmpty) {
        // Search for relevant chunks using keyword search
        final relevantChunks = vectorStore.searchByKeyword(
          query: userQuery,
          k: topK,
        );

        // Build context from relevant chunks
        if (relevantChunks.isNotEmpty) {
          context = relevantChunks
              .map((chunk) => chunk.text)
              .join('\n\n---\n\n');
          
          relevantChunkIds = relevantChunks
              .map((chunk) => chunk.id)
              .toList();
        }
      }

      // Build the prompt with context if available
      String prompt = userQuery;
      
      if (context != null && context.isNotEmpty) {
        prompt = '''
Based on the following information from the user's document:

$context

User's question: $userQuery

Please answer the question based primarily on the provided context. If the context doesn't contain relevant information, politely indicate that and provide a helpful general response.
''';
      }

      // Append language instruction
      if (languageCode != null) {
        String languageName = 'English';
        if (languageCode == 'fr') languageName = 'French';
        if (languageCode == 'ar') languageName = 'Arabic';
        
        prompt += '\n\nIMPORTANT: Please answer in $languageName.';
      }

      // Generate response using Local Model
      final response = await localModelService.sendMessage(prompt);

      // Store in chat history
      final userMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: userQuery,
        isUser: true,
        timestamp: DateTime.now(),
      );

      final assistantMessage = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        content: response,
        isUser: false,
        timestamp: DateTime.now(),
        relevantChunks: relevantChunkIds,
      );

      _chatHistory.add(userMessage);
      _chatHistory.add(assistantMessage);

      return response;
    } catch (e) {
      throw Exception('Failed to query: $e');
    }
  }

  /// Stream the query response for real-time display
  Stream<String> queryStream(String userQuery, {int topK = 3, String? languageCode}) async* {
    try {
      String? context;

      // Retrieve relevant context if documents are indexed
      if (!vectorStore.isEmpty) {
        final relevantChunks = vectorStore.searchByKeyword(
          query: userQuery,
          k: topK,
        );

        if (relevantChunks.isNotEmpty) {
          context = relevantChunks
              .map((chunk) => chunk.text)
              .join('\n\n---\n\n');
        }
      }

      // Build the prompt with context if available
      String prompt = userQuery;
      
      if (context != null && context.isNotEmpty) {
        prompt = '''
Based on the following information from the user's document:

$context

User's question: $userQuery

Please answer the question based primarily on the provided context.
''';
      }

      // Append language instruction
      if (languageCode != null) {
        String languageName = 'English';
        if (languageCode == 'fr') languageName = 'French';
        if (languageCode == 'ar') languageName = 'Arabic';
        
        prompt += '\n\nIMPORTANT: Please answer in $languageName.';
      }

      // Stream response from Local Model
      yield* localModelService.sendMessageStream(prompt);
    } catch (e) {
      yield 'Error: Failed to process query - $e';
    }
  }

  /// Get chat history
  List<ChatMessage> getChatHistory() {
    return List.unmodifiable(_chatHistory);
  }

  /// Clear chat history
  void clearChatHistory() {
    _chatHistory.clear();
  }

  /// Get vector store statistics
  Map<String, dynamic> getStats() {
    return {
      'total_chunks': vectorStore.size,
      'chat_messages': _chatHistory.length,
      'has_document': !vectorStore.isEmpty,
    };
  }

  /// Search for specific information in the knowledge base
  Future<List<({String text, double score})>> searchKnowledge(
    String query, {
    int topK = 5,
  }) async {
    if (vectorStore.isEmpty) {
      return [];
    }

    final results = vectorStore.searchByKeyword(
      query: query,
      k: topK,
    );

    return results.map((chunk) => (text: chunk.text, score: 1.0)).toList();
  }
}
