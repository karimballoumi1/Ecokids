# Life Robot - Clean Architecture Setup

## Step 1: Dependencies & Folder Structure ✅

### Dependencies Added:
```yaml
# Core AI & PDF Processing
syncfusion_flutter_pdf: ^23.1.44  # PDF text extraction
google_generative_ai: ^0.2.2      # Gemini API for embeddings & chat
file_picker: ^6.0.0               # File selection

# Voice Interface (Already installed)
speech_to_text: ^6.6.0            # STT
flutter_tts: ^3.8.3               # TTS

# State Management (Already installed)
provider: ^6.1.1                  # State management
```

### Folder Structure:
```
lib/
├── features/
│   └── life_robot/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── gemini_service.dart        # Gemini API integration
│       │   │   └── vector_store_local.dart    # In-memory vector storage
│       │   ├── models/
│       │   │   ├── document_chunk_model.dart  # Data model for chunks
│       │   │   └── chat_message_model.dart    # Chat history model
│       │   └── repositories/
│       │       └── robot_repository_impl.dart # Repository implementation
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── document_chunk.dart        # Domain entity
│       │   │   └── chat_message.dart          # Domain entity
│       │   ├── repositories/
│       │   │   └── robot_repository.dart      # Repository interface
│       │   └── usecases/
│       │       ├── process_document.dart      # PDF processing usecase
│       │       ├── query_robot.dart           # Query with RAG
│       │       └── update_document.dart       # Update knowledge base
│       └── presentation/
│           ├── pages/
│           │   └── life_robot_page.dart       # Main UI
│           ├── widgets/
│           │   ├── robot_button.dart          # Central robot button
│           │   ├── thinking_animation.dart    # Thinking indicator
│           │   └── chat_bubble.dart           # Chat UI
│           └── providers/
│               └── robot_provider.dart        # State management
```

## Next Steps:
- ✅ Step 1: Setup complete
- 🔄 Step 2: Implement GeminiService and VectorStore
