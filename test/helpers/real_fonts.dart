import 'dart:io';

import 'package:flutter/services.dart';

/// The test engine draws every letter as a box unless fonts are loaded.
Future<void> loadRealFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final folder = Directory('$flutterRoot/bin/cache/artifacts/material_fonts');

  Future<void> load(String family, Iterable<String> names) async {
    final loader = FontLoader(family);
    for (final name in names) {
      final bytes = File('${folder.path}/$name').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const roboto = [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ];
  await load('Roboto', roboto);
  await load('monospace', ['Roboto-Regular.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}
