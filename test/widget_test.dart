import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuerte/app/schulte_app.dart';
import 'package:shuerte/services/local_storage_service.dart';
import 'package:shuerte/testing/app_test_keys.dart';

void main() {
  setUpAll(() {
    LocalStorageService.debugFileName = 'schulte_app_state_widget_test.json';
  });

  setUp(() async {
    await LocalStorageService.clear();
  });

  tearDown(() async {
    await LocalStorageService.clear();
  });

  testWidgets('shows first-run splash and enters home after one tap',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SchulteApp());
    await _pumpFrames(tester);

    expect(find.text('儿童舒尔特方格'), findsOneWidget);
    expect(find.text('开始体验'), findsOneWidget);

    await tester.tap(find.byKey(AppTestKeys.splashStart));
    await _pumpFrames(tester);

    expect(find.text('今日训练'), findsOneWidget);
    expect(find.text('开始今日训练'), findsOneWidget);
    await _waitForStoredSplash(tester);
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(seconds: 1));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pump(const Duration(milliseconds: 360));
  await tester.pump(const Duration(milliseconds: 360));
  await tester.pump(const Duration(milliseconds: 360));
}

Future<void> _waitForStoredSplash(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 20; i += 1) {
      final stored = await LocalStorageService.load();
      if (stored?.hasSeenSplash == true) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('Splash completion was not persisted.');
  });
}
