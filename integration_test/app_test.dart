import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/flows/happy_path_test.dart' show runHappyPath;

/// Login -> Home -> Reached Home -> Fees -> download receipt, on a real device or
/// emulator, against the mocked Dio adapter (no backend needed):
///   flutter test integration_test --flavor dev
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('happy path on device', (tester) async {
    await runHappyPath(tester);
    final docs = await getApplicationDocumentsDirectory();
    expect(File('${docs.path}/receipts/Receipt-FI-2026-00123.pdf').existsSync(), isTrue);
  });
}
