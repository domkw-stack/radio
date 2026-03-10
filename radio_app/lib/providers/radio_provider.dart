import 'package:flutter/foundation.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import 'dart:convert';

import '../models/radio_station.dart';
import '../services/audio_handler.dart';
import '../services/radio_browser_api.dart';

enum StationsFilter { top, search, tag, country }

class RadioProvider extends ChangeNotifier {
  final RadioAudioHandler _audioHandler;
  final RadioBrowserApi _api = RadioBrowserApi();

  RadioStation? _currentStation;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _stationsLoading = false;
  String? _stationsError;

  List<RadioStation> _stations = [];
  List<String> _tags = [];
  String _searchQuery = '';
  String _selectedTag = '';
  String _selectedCountry = '';
  StationsFilter _activeFilter = StationsFilter.top;

  RadioProvider(this._audioHandler) {
    _loadLastStation();
    _listenToPlaybackState();
    fetchTopStations();
    _loadTags();
  }

  RadioStation? get currentStation => _currentStation;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get stationsLoading => _stationsLoading;
  String? get stationsError => _stationsError;
  List<RadioStation> get stations => _stations;
  List<String> get tags => _tags;
  String get searchQuery => _searchQuery;
  String get selectedTag => _selectedTag;
  String get selectedCountry => _selectedCountry;
  StationsFilter get activeFilter => _activeFilter;

  void _listenToPlaybackState() {
    _audioHandler.playbackState.listen((state) {
      _isPlaying = state.playing;
      _isLoading = state.processingState == AudioProcessingState.loading ||
          state.processingState == AudioProcessingState.buffering;
      notifyListeners();
      _updateWidget();
    });
  }

  Future<void> _loadLastStation() async {
    final prefs = await SharedPreferences.getInstance();
    final stationJson = prefs.getString('last_station');
    if (stationJson != null) {
      try {
        _currentStation = RadioStation.fromJson(
          jsonDecode(stationJson) as Map<String, dynamic>,
        );
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _saveLastStation(RadioStation station) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_station', jsonEncode(station.toJson()));
  }

  Future<void> fetchTopStations() async {
    _activeFilter = StationsFilter.top;
    _selectedTag = '';
    _selectedCountry = '';
    _searchQuery = '';
    await _loadStations(() => _api.getTopStations(limit: 50));
  }

  Future<void> searchStations(String query) async {
    _searchQuery = query;
    _activeFilter = StationsFilter.search;
    if (query.trim().isEmpty) {
      await fetchTopStations();
      return;
    }
    await _loadStations(() => _api.searchByName(query));
  }

  Future<void> filterByTag(String tag) async {
    _selectedTag = tag;
    _activeFilter = StationsFilter.tag;
    await _loadStations(() => _api.getByTag(tag));
  }

  Future<void> filterByCountry(String countryCode) async {
    _selectedCountry = countryCode;
    _activeFilter = StationsFilter.country;
    await _loadStations(() => _api.getByCountry(countryCode));
  }

  Future<void> _loadStations(Future<List<RadioStation>> Function() fetcher) async {
    _stationsLoading = true;
    _stationsError = null;
    notifyListeners();

    try {
      final result = await fetcher();
      _stations = result;
      if (result.isEmpty) {
        _stationsError = 'No stations found. Try a different search.';
      }
    } catch (e) {
      _stationsError = 'Could not load stations. Check your connection.';
    } finally {
      _stationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadTags() async {
    final tags = await _api.getTags(limit: 40);
    _tags = tags;
    notifyListeners();
  }

  Future<void> playStation(RadioStation station) async {
    _currentStation = station;
    _isLoading = true;
    notifyListeners();

    await _saveLastStation(station);
    await _audioHandler.playStation(station);
    // Register click for station popularity
    _api.registerClick(station.id);
    await _updateWidget();
  }

  Future<void> togglePlayPause() async {
    if (_currentStation == null) return;
    if (_isPlaying) {
      await _audioHandler.pause();
    } else {
      if (_audioHandler.currentStation == null) {
        await _audioHandler.playStation(_currentStation!);
      } else {
        await _audioHandler.play();
      }
    }
    await _updateWidget();
  }

  Future<void> stop() async {
    await _audioHandler.stop();
    await _updateWidget();
  }

  Future<void> _updateWidget() async {
    try {
      await HomeWidget.saveWidgetData<String>(
        'station_name', _currentStation?.name ?? 'No Station');
      await HomeWidget.saveWidgetData<String>(
        'station_logo', _currentStation?.logoUrl ?? '');
      await HomeWidget.saveWidgetData<bool>('is_playing', _isPlaying);
      await HomeWidget.saveWidgetData<String>(
        'station_id', _currentStation?.id ?? '');
      await HomeWidget.updateWidget(
        name: 'RadioWidgetProvider',
        iOSName: 'RadioWidget',
        qualifiedAndroidName: 'com.example.radio_app.RadioWidgetProvider',
      );
    } catch (_) {}
  }
}
