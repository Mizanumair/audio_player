import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MusicPlayerProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  Timer? _sleepTimer, _countdownTimer;
  bool autoPlay = true;
  Duration duration = Duration.zero, position = Duration.zero;
  bool isPlaying = false;
  double speed = 1.0;
  List<Map<String, String>> playlist = [];
  int currentIndex = 0;
  Duration? sleepRemaining;

  Map<String, String>? get currentSong =>
      playlist.isNotEmpty && currentIndex < playlist.length
          ? playlist[currentIndex]
          : null;

  String get currentTitle => currentSong?['title'] ?? '';
  String get currentCover => currentSong?['cover'] ?? '';

  MusicPlayerProvider() {
    _init();
  }

  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _player.durationStream.listen((d) {
      if (d != null) {
        duration = d;
        notifyListeners();
      }
    });

    _player.positionStream.listen((p) {
      position = p;
      notifyListeners();
    });

    _player.playerStateStream.listen((state) {
      isPlaying = state.playing;
      notifyListeners();
    });

    _player.processingStateStream.listen((state) async {
      if (state == ProcessingState.completed) {
        if (autoPlay && _player.hasNext) {
          await _player.seekToNext();
          await Future.delayed(const Duration(milliseconds: 300));
          await _player.play();
          showToast("Playing next song");
        } else {
          await _player.pause();
          await _player.seek(Duration.zero);
          showToast("Playback stopped");
        }
      }
    });

    int? lastHandled;
    _player.currentIndexStream.listen((index) async {
      if (index != null && index != lastHandled) {
        lastHandled = index;
        currentIndex = index;
        notifyListeners();
        if (autoPlay) {
          await _player.play();

        } else {
          await _player.pause();
          showToast("Autoplay is off");
        }
      }
    });
  }

  Future<void> setPlaylist(List<Map<String, String>> list, int index) async {
    playlist = list;
    currentIndex = index;
    final sources = list
        .map((song) => AudioSource.uri(
      Uri.parse(song['url']!),
      tag: MediaItem(
        id: song['url']!,
        album: "My Music App",
        title: song['title']!,
        artist: "Unknown Artist",
        artUri: Uri.parse(song['cover']!),
      ),
    ))
        .toList();

    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: index,
    );
    await _player.play();
    showToast("Now playing: $currentTitle");
  }

  void setAutoPlay(bool v) {
    autoPlay = v;
    showToast(v ? "Autoplay on" : "Autoplay off");
    notifyListeners();
  }

  void togglePlayPause() => isPlaying ? pause() : resume();

  Future<void> pause() async {
    await _player.pause();
    showToast("Paused");
  }

  Future<void> resume() async {
    await _player.play();
    showToast("Resumed");
  }

  void seekTo(double s) => _player.seek(Duration(seconds: s.toInt()));

  void skipForward10() => _player.seek(position + const Duration(seconds: 10));

  void skipBackward10() =>
      _player.seek(position - const Duration(seconds: 10));

  void changeSpeed(double s) {
    speed = s;
    _player.setSpeed(s);
    showToast("Speed set to ${s}x");
    notifyListeners();
  }

  Future<void> next() async {
    if (_player.hasNext) {
      await _player.seekToNext();
      await _player.play();
      showToast("Next song");
      notifyListeners();
    } else {
      showToast("No next song");
    }
  }

  Future<void> previous() async {
    if (_player.hasPrevious) {
      await _player.seekToPrevious();
      await _player.play();
      showToast("Previous song");
      notifyListeners();
    } else {
      showToast("No previous song");
    }
  }

  void startSleepTimer(Duration t) {
    _sleepTimer?.cancel();
    _countdownTimer?.cancel();

    _sleepTimer = Timer(t, () async {
      autoPlay = false;
      await _player.stop();
      _sleepTimer = null;
      _countdownTimer?.cancel();
      sleepRemaining = null;
      showToast("Sleep timer expired");
      notifyListeners();
    });

    sleepRemaining = t;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (sleepRemaining!.inSeconds <= 1) {
        _countdownTimer?.cancel();
        sleepRemaining = null;
      } else {
        sleepRemaining = sleepRemaining! - const Duration(seconds: 1);
      }
      notifyListeners();
    });

    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _countdownTimer?.cancel();
    sleepRemaining = null;
    showToast("Sleep timer cancelled");
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    _sleepTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }
}
