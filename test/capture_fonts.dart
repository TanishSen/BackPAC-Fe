import 'dart:io';

import 'package:backPAC/app/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The test engine draws every letter as a box until real fonts are loaded.
Future<void> loadRealFonts() async {
  final FontLoader poppins = FontLoader('Poppins');
  for (final String w in <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
    poppins.addFont(rootBundle.load('assets/fonts/Poppins-$w.ttf'));
  }
  await poppins.load();
  // The tests run on the Dart that ships inside Flutter's own cache.
  final String flutter = Platform.environment['FLUTTER_ROOT'] ??
      Platform.resolvedExecutable.split('/bin/cache/').first;
  final File icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final FontLoader material = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())));
    await material.load();
  }
  // macOS only. Elsewhere the captures still run, with boxes for emoji.
  final File emoji = File('/System/Library/Fonts/Apple Color Emoji.ttc');
  if (emoji.existsSync()) {
    final FontLoader color = FontLoader('Emoji')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(emoji.readAsBytesSync())));
    await color.load();
  }
}

/// The app's theme, falling back to the emoji font loaded above.
ThemeData captureTheme() {
  final ThemeData theme = buildAppTheme();
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: <String>['Emoji']),
  );
}

/// The sound player has no native side in a test, so its calls go nowhere.
void silenceAudio() {
  for (final String name in <String>[
    'xyz.luan/audioplayers.global',
    'xyz.luan/audioplayers.global/events',
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers/events/orb-voice',
    'xyz.luan/audioplayers/events/orb-poke',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(name), (_) async => null);
  }
}
