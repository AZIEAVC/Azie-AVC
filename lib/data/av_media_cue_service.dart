import 'dart:io';

enum AvPlaybackMode {
  attachedMedia,
  scriptedFallback,
}

class AvCueMediaSource {
  final String cueId;
  final String label;
  final String? filePath;
  final String kind; // 'audio' | 'video' | 'none'

  const AvCueMediaSource({
    required this.cueId,
    required this.label,
    this.filePath,
    this.kind = 'none',
  });

  bool get hasCandidatePath =>
      filePath != null && filePath!.trim().isNotEmpty;
}

class AvPlaybackStatus {
  final AvPlaybackMode mode;
  final bool isPlaying;
  final String? activePath;
  final String message;

  const AvPlaybackStatus({
    required this.mode,
    required this.isPlaying,
    this.activePath,
    required this.message,
  });
}

typedef AvMediaBackendPlay = Future<bool> Function(AvCueMediaSource source);
typedef AvMediaBackendStop = Future<void> Function();

class AvMediaCueService {
  final AvMediaBackendPlay? _onPlayBackend;
  final AvMediaBackendStop? _onStopBackend;

  AvMediaCueService({
    AvMediaBackendPlay? onPlayBackend,
    AvMediaBackendStop? onStopBackend,
  })  : _onPlayBackend = onPlayBackend,
        _onStopBackend = onStopBackend;

  Future<AvPlaybackStatus> playCue(AvCueMediaSource source) async {
    final path = source.filePath?.trim();
    if (path == null || path.isEmpty) {
      await stop();
      return AvPlaybackStatus(
        mode: AvPlaybackMode.scriptedFallback,
        isPlaying: true,
        message: 'No media attached for "${source.label}" — running cue timer.',
      );
    }

    final file = File(path);
    final exists = await file.exists();
    if (!exists) {
      await stop();
      return AvPlaybackStatus(
        mode: AvPlaybackMode.scriptedFallback,
        isPlaying: true,
        activePath: path,
        message: 'Media file missing on disk — fallback cue timer active.',
      );
    }

    if (_onPlayBackend != null) {
      final started = await _onPlayBackend(source);
      if (started) {
        return AvPlaybackStatus(
          mode: AvPlaybackMode.attachedMedia,
          isPlaying: true,
          activePath: path,
          message: 'Playing local ${source.kind}: ${file.uri.pathSegments.last}',
        );
      }
    }

    return AvPlaybackStatus(
      mode: AvPlaybackMode.scriptedFallback,
      isPlaying: true,
      activePath: path,
      message: 'Media plugin not bound — cue timer & storyboard active.',
    );
  }

  Future<void> stop() async {
    if (_onStopBackend != null) {
      await _onStopBackend();
    }
  }
}
