import 'dart:io';

import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_profile_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('saveWorkspaceJsonMap persists profile without overwriting pages or slides', () async {
    final store = WorkspaceStore(workspaceDir: tempDir);

    await store.saveWorkspaceJsonMap(<String, dynamic>{
      'pages': <Map<String, dynamic>[]<String, dynamic>{'id': 'p1', 'title': 'Kinematics'},
      ],
      'slides': <Map<String, dynamic>[]<String, dynamic>{'id': 's1', 'title': 'Slide 1'},
      ],
    });

    final current = await store.loadWorkspaceJsonMap();
    current['profile'] = <String, dynamic>{
      'institutionName': 'Open Science Academy',
      'subject': 'Physics & Engineering',
      'curriculumLevel': 'Undergraduate',
    };
    await store.saveWorkspaceJsonMap(current);

    final reloaded = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJsonMap();
    final profile = reloaded['profile'] as Map<String, dynamic>;

    expect(profile['institutionName'], 'Open Science Academy');
    expect(profile['subject'], 'Physics & Engineering');
    expect(profile['curriculumLevel'], 'Undergraduate');
    expect((reloaded['pages'] as List<dynamic>).length, 1);
    expect((reloaded['slides'] as List<dynamic>).length, 1);
  });
}
