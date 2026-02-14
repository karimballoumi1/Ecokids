class VideoModel {
  final String path;
  final String title;
  final String description;

  VideoModel({
    required this.path,
    required this.title,
    required this.description,
  });

  // Liste des vidéos disponibles
  static List<VideoModel> getVideos() {
    return [];
  }
}
