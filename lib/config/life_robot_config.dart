/// Life Robot Configuration
/// Contains API keys and settings for the Life Robot feature
class LifeRobotConfig {
  // Gemini API Key for RAG and Chat
  static const String geminiApiKey = 'AIzaSyB4e-yB5-9WeERJuMI4L8auQbugl8jUFUM';
  
  // Document Processing Settings
  static const int chunkSize = 1000;
  static const int chunkOverlap = 200;
  
  // RAG Settings
  static const int topKChunks = 3;
  static const double minSimilarityThreshold = 0.3;
  
  // Voice Settings (if needed)
  static const String ttsLanguage = 'en-US';
  static const double ttsSpeed = 1.0;
  static const double ttsPitch = 1.0;
}
//cd "C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\fastapi_server"; python main_ctransformers.py   