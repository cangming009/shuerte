import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shuerte/app/schulte_app.dart';
import 'package:shuerte/services/local_storage_service.dart';
import 'package:shuerte/testing/app_test_keys.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    LocalStorageService.debugFileName = 'schulte_app_state_integration.json';
    await LocalStorageService.clear();
  });

  tearDown(() async {
    await LocalStorageService.clear();
  });

  testWidgets('APP-L2-IT-001 first-run entry reaches home', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SchulteApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(AppTestKeys.splashStart));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    expect(find.byKey(AppTestKeys.homeStartDaily), findsOneWidget);
    expect(find.text('今日训练'), findsOneWidget);
  });
}
