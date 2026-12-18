import 'dart:io';

import 'package:azie_avc/data/azie_archive_codec.dart';
import 'package:azie_avc/data/workspace_schema.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('azie_avc_store_test_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('WorkspaceStore persistence & .azie archives', () {
    test('persists and reloads workspace.json across store instances', () async {
      final dir = Directory('${tempRoot.path}/ws_json');
      final store = WorkspaceStore(workspaceDir: dir);

      final updated = const WorkspaceSchema().copyWith(
        activeTabIndex: 2,
        simulationLab: <String, dynamic>{
          'preset': 'Constant Acceleration Track',
          'massKg': 2.5,
          'damping': 0.0,
          'frequencyHz': 1.0,
        },
        slides: >[
          <String, dynamic>{'id': 's1', 'title': 'Kinematics', 'body': 'v = u + at'},
        ],
        governance: <String, dynamic>{
          'role': 'labLead',
          'highContrast': true,
          'reducedMotion': false,
        },
      );

      await store.saveWorkspaceJson(updated);
      expect(await store.workspaceJsonFile.exists(), isTrue);

      final reloadedStore = WorkspaceStore(workspaceDir: dir);
      final loaded = await reloadedStore.loadWorkspaceJson();

      expect(loaded.activeTabIndex, 2);
      expect(loaded.simulationLab['preset'], 'Constant Acceleration Track');
      expect(loaded.simulationLab['massKg'], 2.5);
      expect(loaded.slides.single['title'], 'Kinematics');
      expect(loaded.governance['role'], 'labLead');
      expect(loaded.governance['highContrast'], isTrue);
    });

    test('exports and imports .azie archive with matching passphrase', () async {
      final sourceDir = Directory('${tempRoot.path}/source');
      final targetDir = Directory('${tempRoot.path}/target');
      final sourceStore = WorkspaceStore(
        workspaceDir: sourceDir,
        initialState: const WorkspaceSchema().copyWith(
          activeTabIndex: 4,
          avStage: <String, dynamic>{
            'cues': >[
              <String, dynamic>{'id': 'cue_1', 'title': 'Bahir Dar Lab Intro'},
            ],
            'isPlaying': false,
          },
        ),
      );

      final archive = await sourceStore.exportAzieArchive(
        passphrase: 'correct-passphrase-123',
      );
      expect(await archive.exists(), isTrue);

      final targetStore = WorkspaceStore(workspaceDir: targetDir);
      final restored = await targetStore.importAzieArchive(
        archiveFile: archive,
        passphrase: 'correct-passphrase-123',
      );

      expect(restored.activeTabIndex, 4);
      expect(
        (restored.avStage['cues'] as List).first['title'],
        'Bahir Dar Lab Intro',
      );
      expect(await targetStore.workspaceJsonFile.exists(), isTrue);
    });

    test('rejects wrong passphrase without mutating target store state', () async {
      final sourceDir = Directory('${tempRoot.path}/source_wrong_pw');
      final targetDir = Directory('${tempRoot.path}/target_wrong_pw');
      final sourceStore = WorkspaceStore(
        workspaceDir: sourceDir,
        initialState: const WorkspaceSchema().copyWith(activeTabIndex: 3),
      );
      final archive = await sourceStore.exportAzieArchive(passphrase: 'secret-key');

      final targetStore = WorkspaceStore(
        workspaceDir: targetDir,
        initialState: const WorkspaceSchema().copyWith(activeTabIndex: 1),
      );

      await expectLater(
        () => targetStore.importAzieArchive(
          archiveFile: archive,
          passphrase: 'wrong-key',
        ),
        throwsA(isA<AziArchiveException>()),
      );
      expect(targetStore.state.activeTabIndex, 1);
      expect(await targetStore.workspaceJsonFile.exists(), isFalse);
    });

    test('rejects tampered .azie archive bytes', () async {
      final dir = Directory('${tempRoot.path}/tamper');
      final store = WorkspaceStore(
        workspaceDir: dir,
        initialState: const WorkspaceSchema().copyWith(activeTabIndex: 2),
      );
      final archive = await store.exportAzieArchive(passphrase: 'integrity-pass');

      final tamperedBytes = await archive.readAsBytes();
      final flipIndex = tamperedBytes.length - 2;
      tamperedBytes[flipIndex] = tamperedBytes[flipIndex] ^ 0xff;

      final tamperedFile = File('${dir.path}/tampered.azie');
      await tamperedFile.writeAsBytes(tamperedBytes, flush: true);

      final targetStore = WorkspaceStore(workspaceDir: Directory('${dir.path}/restore'));
      await expectLater(
        () => targetStore.importAzieArchive(
          archiveFile: tamperedFile,
          passphrase: 'integrity-pass',
        ),
        throwsA(isA<AziArchiveException>()),
      );
      expect(await targetStore.workspaceJsonFile.exists(), isFalse);
    });
  });
}
