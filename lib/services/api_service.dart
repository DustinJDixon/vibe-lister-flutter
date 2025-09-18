import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/playlist.dart';

class ApiService {
  static const String baseUrl = 'https://vibe-lister-backend.onrender.com';
  
  static Future<Playlist> generatePlaylist({
    required String mood,
    required int songCount,
    required List<String> genres,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/generate-playlist'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'mood': mood,
          'songCount': songCount,
          'genres': genres,
        }),
      );

      if (response.statusCode == 200) {
        return Playlist.fromJson(jsonDecode(response.body));
      } else {
        return Playlist(
          playlistName: '',
          tracks: [],
          error: 'Failed to generate playlist',
        );
      }
    } catch (e) {
      return Playlist(
        playlistName: '',
        tracks: [],
        error: 'Network error: $e',
      );
    }
  }

  static Future<String> getSpotifyAuthUrl() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/spotify?platform=flutter'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['authUrl'];
      }
      throw Exception('Failed to get auth URL');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<String> handleSpotifyCallback(String code) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/callback'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code, 'platform': 'flutter'}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['sessionId'];
      }
      throw Exception('Authentication failed');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> createSpotifyPlaylist({
    required String sessionId,
    required String playlistName,
    required List<Track> tracks,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create-spotify-playlist'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'sessionId': sessionId,
          'playlistName': playlistName,
          'tracks': tracks.map((track) => {
            'title': track.title,
            'artist': track.artist,
            'url': track.url,
          }).toList(),
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Failed to create playlist');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}