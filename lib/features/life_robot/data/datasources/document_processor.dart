import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/document_chunk.dart';
import 'package:flutter/foundation.dart';

/// Handles PDF document processing, chunking, and embedding generation
class DocumentProcessor {
  final int chunkSize;
  final int chunkOverlap;
  final Uuid _uuid = const Uuid();

  DocumentProcessor({
    this.chunkSize = 1000, // characters per chunk
    this.chunkOverlap = 200, // overlap between chunks
  });

  /// Isolate entry point for text extraction
  static Future<String> _extractTextIsolate(List<int> bytes) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      String extractedText = extractor.extractText();
      document.dispose();
      return extractedText;
    } catch (e) {
      throw Exception('Failed to extract text inside isolate: $e');
    }
  }

  /// Extract text from a PDF file
  Future<String> extractTextFromPdf(File pdfFile) async {
    try {
      final bytes = await pdfFile.readAsBytes();
      
      // Run heavy PDF parsing in a background isolate
      return await compute(_extractTextIsolate, bytes);
    } catch (e) {
      throw Exception('Failed to extract text from PDF: $e');
    }
  }

  /// Split text into chunks with overlap
  List<String> chunkText(String text) {
    if (text.isEmpty) {
      return [];
    }

    final List<String> chunks = [];
    int start = 0;
    int iterations = 0;
    const int maxIterations = 10000; // Safety limit

    while (start < text.length) {
      if (iterations++ > maxIterations) {
        print('Warning: Text chunking exceeded max iterations. Stopping to prevent infinite loop.');
        break;
      }

      int end = start + chunkSize;
      
      // Don't exceed text length
      if (end > text.length) {
        end = text.length;
      } else {
        // Try to break at sentence or word boundary
        int lastPeriod = text.lastIndexOf('.', end);
        int lastSpace = text.lastIndexOf(' ', end);
        
        if (lastPeriod > start && lastPeriod > end - 100) {
          end = lastPeriod + 1;
        } else if (lastSpace > start && lastSpace > end - 100) {
          end = lastSpace + 1;
        }
      }

      String chunk = text.substring(start, end).trim();
      
      if (chunk.isNotEmpty) {
        chunks.add(chunk);
      }

      // Move start position with overlap
      start = end - chunkOverlap;
      
      // Ensure we make progress
      if (start <= (end - chunkSize + chunkOverlap)) {
        start = end;
      }
    }

    return chunks;
  }

  /// Process a PDF file: extract text, chunk it, and generate embeddings
  /// Returns a list of DocumentChunk objects ready to be stored
  Future<List<DocumentChunk>> processPdfDocument(
    File pdfFile, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      // Step 1: Extract text from PDF
      onProgress?.call(0.1);
      final String text = await extractTextFromPdf(pdfFile);
      
      if (text.isEmpty) {
        throw Exception('No text extracted from PDF');
      }

      // Step 2: Split into chunks
      onProgress?.call(0.2);
      final List<String> textChunks = chunkText(text);
      
      if (textChunks.isEmpty) {
        throw Exception('No chunks created from text');
      }

      // Step 3: Generate embeddings for each chunk
      final List<DocumentChunk> documentChunks = [];
      
      for (int i = 0; i < textChunks.length; i++) {
        try {
          // No embeddings (using keyword search later)
          final List<double> embedding = [];
          
          final chunk = DocumentChunk(
            id: _uuid.v4(),
            text: textChunks[i],
            embedding: embedding,
            metadata: {
              'source': pdfFile.path,
              'chunk_index': i,
              'total_chunks': textChunks.length,
              'timestamp': DateTime.now().toIso8601String(),
            },
          );
          
          documentChunks.add(chunk);
          
          // Update progress
          double progress = 0.2 + (0.8 * (i + 1) / textChunks.length);
          onProgress?.call(progress);
        } catch (e) {
          print('Error processing chunk $i: $e');
        }
      }

      if (documentChunks.isEmpty) {
        throw Exception('Failed to create any document chunks');
      }

      onProgress?.call(1.0);
      return documentChunks;
    } catch (e) {
      throw Exception('Failed to process PDF document: $e');
    }
  }

  /// Calculate statistics about the processed document
  Map<String, dynamic> getDocumentStats(List<DocumentChunk> chunks) {
    if (chunks.isEmpty) {
      return {
        'total_chunks': 0,
        'total_characters': 0,
        'avg_chunk_size': 0,
        'embedding_dimension': 0,
      };
    }

    final totalChars = chunks.fold<int>(
      0,
      (sum, chunk) => sum + chunk.text.length,
    );

    return {
      'total_chunks': chunks.length,
      'total_characters': totalChars,
      'avg_chunk_size': totalChars ~/ chunks.length,
      'embedding_dimension': chunks.first.embedding.length,
      'source': chunks.first.metadata['source'],
      'processed_at': chunks.first.metadata['timestamp'],
    };
  }
}
