import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../domain/entities/chat_message.dart';
import '../../data/datasources/vector_store_local.dart';
import '../../data/datasources/document_processor.dart';
import '../../data/datasources/rag_service.dart';
import '../../../../services/local_model_service.dart'; // Added LocalModelService import

/// State management for Life Robot feature
class RobotProvider with ChangeNotifier {
  late final RagService _ragService;
  
  // State variables
  bool _isInitialized = false;
  bool _isProcessingDocument = false;
  bool _isThinking = false;
  String _processingStatus = '';
  double _processingProgress = 0.0;
  String? _error;
  File? _currentDocument;

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isProcessingDocument => _isProcessingDocument;
  bool get isThinking => _isThinking;
  String get processingStatus => _processingStatus;
  double get processingProgress => _processingProgress;
  String? get error => _error;
  bool get hasDocument => _currentDocument != null;
  List<ChatMessage> get chatHistory => _ragService.getChatHistory();

  /// Initialize the RAG service with API key
  Future<void> initialize(String geminiApiKey) async {
    try {
      // final geminiService = GeminiService(apiKey: geminiApiKey); // Removed
      final localModelService = LocalModelService(); // Initialize LocalModelService
      final vectorStore = VectorStoreLocal();
      final documentProcessor = DocumentProcessor(
        chunkSize: 1000,
        chunkOverlap: 200,
      );

      _ragService = RagService(
        localModelService: localModelService, // Pass to RagService
        vectorStore: vectorStore,
        documentProcessor: documentProcessor,
      );

      await _ragService.initialize();

      // Restore state if we have a document loaded
      if (!_ragService.vectorStore.isEmpty) {
        final chunks = _ragService.vectorStore.getAllChunks();
        if (chunks.isNotEmpty) {
          final sourcePath = chunks.first.metadata['source'];
          if (sourcePath != null) {
            _currentDocument = File(sourcePath);
          }
        }
      }

      _isInitialized = true;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to initialize: $e';
      _isInitialized = false;
      notifyListeners();
    }
  }

  /// Upload and process a new PDF document
  Future<void> updateDocument(File pdfFile) async {
    if (!_isInitialized) {
      _error = 'Service not initialized';
      notifyListeners();
      return;
    }

    _isProcessingDocument = true;
    _processingProgress = 0.0;
    _processingStatus = 'Starting...';
    _error = null;
    notifyListeners();

    try {
      await _ragService.updateDocument(
        pdfFile,
        onProgress: (progress, status) {
          _processingProgress = progress;
          _processingStatus = status;
          notifyListeners();
        },
      );

      _currentDocument = pdfFile;
      _processingStatus = 'Document ready!';
      _error = null;
    } catch (e) {
      _error = 'Failed to process document: $e';
      _processingStatus = 'Error';
      _currentDocument = null;
    } finally {
      _isProcessingDocument = false;
      notifyListeners();
    }
  }

  /// Send a query to the robot
  Future<String> query(String userQuestion, {String? languageCode}) async {
    if (!_isInitialized) {
      throw Exception('Service not initialized');
    }

    _isThinking = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _ragService.query(userQuestion, languageCode: languageCode);
      return response;
    } catch (e) {
      _error = 'Failed to get response: $e';
      rethrow;
    } finally {
      _isThinking = false;
      notifyListeners();
    }
  }

  /// Stream query response for real-time display
  Stream<String> queryStream(String userQuestion, {String? languageCode}) async* {
    if (!_isInitialized) {
      yield 'Error: Service not initialized';
      return;
    }

    _isThinking = true;
    notifyListeners();

    try {
      yield* _ragService.queryStream(userQuestion, languageCode: languageCode);
    } finally {
      _isThinking = false;
      notifyListeners();
    }
  }

  /// Clear current document and knowledge base
  void clearDocument() {
    if (_isInitialized) {
      _ragService.vectorStore.clear();
      _currentDocument = null;
      notifyListeners();
    }
  }

  /// Clear chat history
  void clearChatHistory() {
    if (_isInitialized) {
      _ragService.clearChatHistory();
      notifyListeners();
    }
  }

  /// Get statistics
  Map<String, dynamic> getStats() {
    if (!_isInitialized) return {};
    return _ragService.getStats();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    // Clean up resources if needed
    super.dispose();
  }
}
