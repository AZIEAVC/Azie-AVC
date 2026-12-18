import 'dart:io';

import 'package:azie_avc/security/azie_safety_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final guard = AzieSafetyGuard();

  test('blocks PE/ELF executable headers and allows clean .azie files', () async {
    final dir = await Directory.systemTemp.createTemp('azie_guard_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    final exeFile = File('${dir.path}/payload.azie');
    await exeFile.writeAsBytes(<int>[0x4D, 0x5A, 0x90, 0x00]);
    final exeReport = await guard.scanFile(exeFile);
    expect(exeReport.isBlocked, true);
    expect(exeReport.sha256Hex, isNotNull);

    final cleanFile = File('${dir.path}/notes.azie');
    await cleanFile.writeAsString('{"format":"azie.backup"}');
    final cleanReport = await guard.scanFile(cleanFile);
    expect(cleanReport.verdict, SafetyVerdict.allow);
  });

  test('blocks harassment, hate/racism, political agitation, and script injection', () {
    expect(guard.scanEducationalText('<script>alert(1)</script>').isBlocked, true);
    expect(guard.scanEducationalText('sexual assault reference').isBlocked, true);
    expect(guard.scanEducationalText('ethnic cleansing').isBlocked, true);
    expect(guard.scanEducationalText('የምርጫ ቅስቀሳ').isBlocked, true);
    expect(guard.scanEducationalText('Newton second law F = ma').verdict, SafetyVerdict.allow);
  });

  test('enforces ad safety and school mode blocking', () {
    final blocked = guard.validateAdSlot(
      schoolModeEnabled: true,
      isPersonalized: true,
      category: 'politics',
      destinationUrl: 'http://example.com',
    );
    expect(blocked.isBlocked, true);
  });
}
