import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Loads the real fonts so goldens show actual text instead of boxes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await _load('AnekTamil', [
    'assets/fonts/AnekTamil-Regular.ttf',
    'assets/fonts/AnekTamil-Medium.ttf',
    'assets/fonts/AnekTamil-SemiBold.ttf',
    'assets/fonts/AnekTamil-Bold.ttf',
  ]);
  await _load('AnekTamilCondensed', [
    'assets/fonts/AnekTamil-CondensedSemiBold.ttf',
    'assets/fonts/AnekTamil-CondensedBold.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await _load('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  }
  await testMain();
}

Future<void> _load(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    any = true;
  }
  if (any) await loader.load();
}
