import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

class MusicProvider with ChangeNotifier {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  List<SongModel> _songs = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  List<SongModel> get songs => _songs;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  Duration get duration => _duration;
  Duration get position => _position;
  SongModel? get currentSong => _currentIndex >= 0 && _currentIndex < _songs.length ? _songs[_currentIndex] : null;

  MusicProvider() {
    _init();
  }

  void _init() {
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((d) {
      if (d != null) {
        _duration = d;
        notifyListeners();
      }
    });

    _audioPlayer.positionStream.listen((p) {
      _position = p;
      notifyListeners();
    });
  }

  Future<void> fetchSongs() async {
    bool permissionStatus = await _audioQuery.permissionsStatus();
    if (!permissionStatus) {
      permissionStatus = await _audioQuery.permissionsRequest();
    }

    if (permissionStatus) {
      _songs = await _audioQuery.querySongs(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      notifyListeners();
    }
  }

  Future<void> playSong(int index) async {
    if (index < 0 || index >= _songs.length) return;
    
    _currentIndex = index;
    try {
      await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(_songs[index].uri!)));
      await _audioPlayer.play();
      notifyListeners();
    } catch (e) {
      debugPrint("Error playing song: $e");
    }
  }

  Future<void> pauseResume() async {
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      if (_currentIndex == -1 && _songs.isNotEmpty) {
        await playSong(0);
      } else {
        await _audioPlayer.play();
      }
    }
    notifyListeners();
  }

  Future<void> playNext() async {
    if (_songs.isEmpty) return;
    int nextIndex = (_currentIndex + 1) % _songs.length;
    await playSong(nextIndex);
  }

  Future<void> playPrevious() async {
    if (_songs.isEmpty) return;
    int prevIndex = (_currentIndex - 1) < 0 ? _songs.length - 1 : _currentIndex - 1;
    await playSong(prevIndex);
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
