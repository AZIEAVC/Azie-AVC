import 'package:azie_avc/data/av_stage_manifest.dart';
import 'package:azie_avc/data/text_to_pages_models.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips TextToPagesDocument and AvStageManifest through WorkspaceStore', () {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-authoring');

    final doc = TextToPagesDocument(
      documentId: 'kin-01',
      title: 'Newton Second Law & FBD',
      blocks: const <PageBlock>[
        PageBlock(
          id: 'b1',
          type: PageBlockType.freeBodyDiagram,
          content: 'Block on incline',
          vectors: <FreeBodyVector>[
            FreeBodyVector(label: 'mg', amharicLabel: 'ክብደት', magnitudeN: 49.05, angleDeg: 270),
            FreeBodyVector(label: 'N', amharicLabel: 'መደበኛ ኃይል', magnitudeN: 42.48, angleDeg: 120),
          ],
        ),
      ],
    );

    final manifest = AvStageManifest(
      projectId: 'av-kin-01',
      script: 'Decompose gravity parallel and perpendicular to the incline.',
      scenes: const <AvStageScene>[
        AvStageScene(
          sceneId: 's1',
          title: 'Free-Body Breakdown',
          durationSeconds: 45,
          narration: 'Show normal force and friction opposing motion.',
          source: SceneAssetSource.simulationLab,
          presetId: 'inclined_plane',
        ),
      ],
    );

    store.updateModule('text_to_pages', doc.toModulePatch());
    store.updateModule('av_stage', manifest.toModulePatch());

    final modules = store.snapshotModules();
    final restoredDoc = TextToPagesDocument.fromModuleMap(modules['text_to_pages']!);
    final restoredManifest = AvStageManifest.fromModuleMap(modules['av_stage']!);

    expect(restoredDoc.title, 'Newton Second Law & FBD');
    expect(restoredDoc.blocks.first.vectors.length, 2);
    expect(restoredManifest.totalDurationSeconds, 45);
    expect(restoredManifest.scenes.first.presetId, 'inclined_plane');
  });
}
