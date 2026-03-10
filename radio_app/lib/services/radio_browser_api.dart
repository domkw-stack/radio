import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/radio_station.dart';

/// Service for Radio Browser API (https://api.radio-browser.info)
/// Uses DNS-based server discovery for load balancing as recommended by the API.
class RadioBrowserApi {
  static const _appName = 'RadioLiveApp/1.0';
  static const _fallbackServer = 'de1.api.radio-browser.info';

  String? _serverHost;

  /// Discover a random API server from the DNS pool
  Future<String> _getServer() async {
    if (_serverHost != null) return _serverHost!;
    try {
      // Try to get all servers via all.api.radio-browser.info
      final res = await http.get(
        Uri.https('all.api.radio-browser.info', '/json/servers'),
        headers: {'User-Agent': _appName},
      ).timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final servers = jsonDecode(res.body) as List<dynamic>;
        if (servers.isNotEmpty) {
          final random = Random();
          final picked = servers[random.nextInt(servers.length)] as Map<String, dynamic>;
          _serverHost = picked['name'] as String? ?? _fallbackServer;
          return _serverHost!;
        }
      }
    } catch (_) {}
    _serverHost = _fallbackServer;
    return _serverHost!;
  }

  Future<Uri> _buildUri(String path, Map<String, String> params) async {
    final server = await _getServer();
    return Uri.https(server, path, params);
  }

  Map<String, String> get _headers => {
        'User-Agent': _appName,
        'Content-Type': 'application/json',
      };

  /// Fetch top stations by votes (popular stations)
  Future<List<RadioStation>> getTopStations({int limit = 40}) async {
    final uri = await _buildUri('/json/stations/search', {
      'order': 'votes',
      'reverse': 'true',
      'limit': '$limit',
      'lastcheckok': '1',
      'hidebroken': 'true',
    });

    return _fetch(uri);
  }

  /// Search stations by name
  Future<List<RadioStation>> searchByName(String name, {int limit = 30}) async {
    final uri = await _buildUri('/json/stations/search', {
      'name': name,
      'order': 'votes',
      'reverse': 'true',
      'limit': '$limit',
      'hidebroken': 'true',
    });

    return _fetch(uri);
  }

  /// Get stations by genre/tag
  Future<List<RadioStation>> getByTag(String tag, {int limit = 30}) async {
    final uri = await _buildUri('/json/stations/search', {
      'tag': tag,
      'order': 'votes',
      'reverse': 'true',
      'limit': '$limit',
      'lastcheckok': '1',
      'hidebroken': 'true',
    });

    return _fetch(uri);
  }

  /// Get stations by country code (e.g. 'SA', 'US', 'EG')
  Future<List<RadioStation>> getByCountry(String countryCode, {int limit = 30}) async {
    final uri = await _buildUri('/json/stations/search', {
      'countrycode': countryCode.toUpperCase(),
      'order': 'votes',
      'reverse': 'true',
      'limit': '$limit',
      'lastcheckok': '1',
      'hidebroken': 'true',
    });

    return _fetch(uri);
  }

  /// Get available tags/genres list
  Future<List<String>> getTags({int limit = 50}) async {
    final uri = await _buildUri('/json/tags', {
      'order': 'stationcount',
      'reverse': 'true',
      'limit': '$limit',
    });

    try {
      final res = await http.get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list
            .map((e) => (e as Map<String, dynamic>)['name'] as String)
            .where((t) => t.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  /// Register a click on a station (helps station popularity)
  Future<void> registerClick(String stationUuid) async {
    try {
      final server = await _getServer();
      await http.get(
        Uri.https(server, '/json/url/$stationUuid'),
        headers: _headers,
      ).timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  Future<List<RadioStation>> _fetch(Uri uri) async {
    try {
      final res = await http.get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list
            .map((e) => RadioStation.fromApiJson(e as Map<String, dynamic>))
            .where((s) => s.id.isNotEmpty && s.playbackUrl.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
