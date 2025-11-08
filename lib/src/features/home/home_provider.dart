import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home_data_model.dart';

class HomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  List<AudioFeed> _audioList = [];

  bool get isLoading => _isLoading;
  List<AudioFeed> get audioList => _audioList;

  Future<void> getMusic() async {
    _setLoading(true);

    final url = Uri.parse('https://gaongram.com/api/v1/test/audio-lists/');
    try {
      final response = await http.get(url);
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final parsed = AudioMainResponse.fromJson(jsonDecode(response.body));
        _audioList = parsed.data.results;
      } else {
        _audioList = [];
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching music: $e");
      _audioList = [];
    }

    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearList() {
    _audioList.clear();
    notifyListeners();
  }
}
