class Track {
  final String title;
  final String artist;
  final String url;

  Track({required this.title, required this.artist, required this.url});

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      title: json['title'],
      artist: json['artist'],
      url: json['url'],
    );
  }
}

class Playlist {
  final String playlistName;
  final List<Track> tracks;
  final String? error;

  Playlist({required this.playlistName, required this.tracks, this.error});

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      playlistName: json['playlistName'] ?? '',
      tracks: (json['tracks'] as List?)
          ?.map((track) => Track.fromJson(track))
          .toList() ?? [],
      error: json['error'],
    );
  }
}