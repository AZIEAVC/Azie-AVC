import 'dart:io';

import 'package:azie_avc/data/av_media_cue_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_media_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('falls back to scriptedFallback when mediaPath is null or empty', () async {
    var stopCalls = 0;
    final service = AvMediaCueService(
      onStopBackend: () async {
        stopCalls++;
      },
    );

    final nullStatus = await service.playCue(
      const AvCueMediaSource(
        cueId: 'cue_1',
        label: 'Inclined Plane Intro',
        filePath: null,
        kind: 'video',
      ),
    );
    expect(nullStatus.mode, AvPlaybackMode.scriptedFallback);
    expect(nullStatus.isPlaying, isTrue);
    expect(nullStatus.activePath, isNull);
    expect(stopCalls, 1);

    final emptyStatus = await service.playCue(
      const AvCueMediaSource(
        cueId: 'cue_2',
        label: 'Blank Path Cue',
        filePath: '   ',
        kind: 'audio',
      ),
    );
    expect(emptyStatus.mode, AvPlaybackMode.scriptedFallback);
    expect(emptyStatus.isPlaying, isTrue);
    expect(stopCalls, 2);
  });

  test('falls back to scriptedFallback when media file does not exist', () async {
    final missingPath = '${tempDir.path}/does_not_exist.mp4';
    var backendInvoked = false;

    final service = AvMediaCueService(
      onPlayBackend: (_) async {
        backendInvoked = true;
        return true;
      },
    );

    final status = await service.playCue(
      AvCueMediaSource(
        cueId: 'cue_missing',
        label: 'Missing Clip',
        filePath: missingPath,
        kind: 'video',
      ),
    );

    expect(status.mode, AvPlaybackMode.scriptedFallback);
    expect(status.isPlaying, isTrue);
    expect(status.activePath, missingPath);
    expect(backendInvoked, isFalse);
  });

  test('uses attachedMedia when file exists and backend succeeds', () async {
    final clipFile = File('${tempDir.path}/lesson_cue.mp3');
    await clipFile.writeAsBytes(const <int>[0, 1, 2, 3]);

    AvCueMediaSource? receivedSource;
    var stopCalls = 0;

    final service = AvMediaCueService(
      onPlayBackend: (source) async {
        receivedSource = source;
        return true;
      },
      onStopBackend: () async {
        stopCalls++;
      },
    );

    final status = await service.playCue(
      AvCueMediaSource(
        cueId: 'cue_audio',
        label: 'Friction Narration',
        filePath: clipFile.path,
        kind: 'audio',
      ),
    );

    expect(status.mode, AvPlaybackMode.attachedMedia);
    expect(status.isPlaying, isTrue);
    expect(status.activePath, clipFile.path);
    expect(status.message, contains('lesson_cue.mp3'));
    expect(receivedSource?.cueId, 'cue_audio');
    expect(receivedSource?.filePath, clipFile.path);

    await service.stop();
    expect(stopCalls, 1);
  });
}
