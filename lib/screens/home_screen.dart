import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/playlist.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _moodController = TextEditingController();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  Playlist? _playlist;
  String? _sessionId;
  bool _isLoading = false;
  bool _isSpotifyLoading = false;
  int _songCount = 10;
  List<String> _selectedGenres = [];
  bool _showGenres = false;

  final List<String> _genres = [
    'Pop', 'Rock', 'Hip Hop', 'R&B', 'Country', 'Electronic', 'Jazz', 'Classical',
    'Reggae', 'Blues', 'Folk', 'Punk', 'Metal', 'Indie', 'Alternative', 'Funk',
    'Soul', 'Gospel', 'Latin', 'World', 'Ambient', 'House', 'Techno', 'Dubstep'
  ];

  @override
  void initState() {
    super.initState();
    _loadSessionId();
  }

  Future<void> _loadSessionId() async {
    final sessionId = await _storage.read(key: 'spotify_session_id');
    setState(() {
      _sessionId = sessionId;
    });
  }

  Future<void> _saveSessionId(String sessionId) async {
    await _storage.write(key: 'spotify_session_id', value: sessionId);
    setState(() {
      _sessionId = sessionId;
    });
  }

  Future<void> _generatePlaylist() async {
    if (_moodController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _playlist = null;
    });

    try {
      final playlist = await ApiService.generatePlaylist(
        mood: _moodController.text,
        songCount: _songCount,
        genres: _selectedGenres,
      );
      setState(() {
        _playlist = playlist;
      });
    } catch (e) {
      _showSnackBar('Failed to generate playlist: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _connectToSpotify() async {
    try {
      final authUrl = await ApiService.getSpotifyAuthUrl();
      if (await canLaunchUrl(Uri.parse(authUrl))) {
        await launchUrl(Uri.parse(authUrl), mode: LaunchMode.externalApplication);
        _showSnackBar('Please complete authorization in browser, then return to app');
      }
    } catch (e) {
      _showSnackBar('Failed to connect to Spotify: $e');
    }
  }

  Future<void> _importToSpotify() async {
    if (_playlist == null || _playlist!.error != null || _sessionId == null) return;

    setState(() {
      _isSpotifyLoading = true;
    });

    try {
      final result = await ApiService.createSpotifyPlaylist(
        sessionId: _sessionId!,
        playlistName: _playlist!.playlistName,
        tracks: _playlist!.tracks,
      );

      if (result['success'] == true) {
        _showSnackBar('🎉 Playlist created! ${result['tracksAdded']} tracks added');
        if (result['playlistUrl'] != null) {
          launchUrl(Uri.parse(result['playlistUrl']));
        }
      } else {
        _showSnackBar(result['error'] ?? 'Failed to create playlist');
      }
    } catch (e) {
      _showSnackBar('Failed to import playlist: $e');
    } finally {
      setState(() {
        _isSpotifyLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE1D5F7), Color(0xFFBFDBFE)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Text(
                  'Vibe Lister - Create Your Playlist Now 🎶',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // Connect to Spotify or Playlist Form
                if (_sessionId == null) ...[
                  _buildSpotifyConnectCard(),
                ] else ...[
                  _buildPlaylistForm(),
                ],
                
                const SizedBox(height: 20),
                
                // Playlist Display
                if (_playlist != null) _buildPlaylistDisplay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpotifyConnectCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'Connect to Spotify',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Connect your Spotify account to import playlists directly',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _connectToSpotify,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Connect to Spotify'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _showSessionIdDialog();
              },
              child: const Text('Already connected? Enter session ID'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Connected to Spotify',
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Mood Input
            TextField(
              controller: _moodController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe your vibe...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Song Count
            Row(
              children: [
                const Text('Number of songs: '),
                DropdownButton<int>(
                  value: _songCount,
                  items: [10, 25, 50].map((count) {
                    return DropdownMenuItem(value: count, child: Text('$count'));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _songCount = value!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Genres
            const Text('Genres:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                setState(() {
                  _showGenres = !_showGenres;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedGenres.isEmpty 
                        ? 'All genres' 
                        : '${_selectedGenres.length} selected'),
                    Icon(_showGenres ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
              ),
            ),
            
            if (_showGenres) ...[
              const SizedBox(height: 8),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedGenres.clear();
                              });
                            },
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _genres.length,
                        itemBuilder: (context, index) {
                          final genre = _genres[index];
                          return CheckboxListTile(
                            title: Text(genre),
                            value: _selectedGenres.contains(genre),
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  _selectedGenres.add(genre);
                                } else {
                                  _selectedGenres.remove(genre);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _generatePlaylist,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Generate Playlist'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistDisplay() {
    if (_playlist!.error != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _playlist!.error!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              _playlist!.playlistName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            
            // Track List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _playlist!.tracks.length,
              itemBuilder: (context, index) {
                final track = _playlist!.tracks[index];
                return ListTile(
                  leading: const Icon(Icons.music_note, color: Colors.purple),
                  title: Text(track.title),
                  subtitle: Text(track.artist),
                  trailing: IconButton(
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () {
                      launchUrl(Uri.parse(track.url));
                    },
                  ),
                );
              },
            ),
            
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSpotifyLoading ? null : _importToSpotify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSpotifyLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Import to Spotify'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSessionIdDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Session ID'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Paste your session ID here',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _saveSessionId(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}