# Vibe Lister Flutter

A Flutter app for creating mood-based playlists and importing them to Spotify.

## Features

- Generate playlists based on mood descriptions
- Select specific genres or use all genres
- Choose playlist size (10, 25, or 50 songs)
- Connect to Spotify account
- Import generated playlists directly to Spotify
- Cross-platform (Android/iOS)

## Setup

1. Install Flutter SDK
2. Run `flutter pub get` to install dependencies
3. Update the API base URL in `lib/services/api_service.dart` to point to your backend
4. Run `flutter run` to start the app

## Backend

This app requires the vibe-lister-backend to be running. Make sure to:
1. Update the `baseUrl` in `ApiService` to your backend URL
2. Ensure your backend is accessible from the mobile device/emulator

## Building for Release

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```