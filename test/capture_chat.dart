@Tags(<String>['screenshot'])
library;

// Renders a planning conversation to a PNG with the scripted offline agent:
//
//   SHOT_OUT=/tmp/shots flutter test test/capture_chat.dart

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:backPAC/features/chat/chat_page.dart';
import 'package:backPAC/features/conversation/demo_conversation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'capture_fonts.dart';

void main() {
  setUpAll(loadRealFonts);

  testWidgets('capture chat', (WidgetTester tester) async {
    final String dir = Platform.environment['SHOT_OUT'] ?? 'shots';
    Directory(dir).createSync(recursive: true);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);

    const String opener = 'Plan a weekend in Goa';
    final DemoConversation talk = DemoConversation(opener: opener);
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: captureTheme(),
        home: ChatPage(
          title: 'Goa',
          opener: opener,
          conversation: talk,
        ),
      ),
    ));
    Future<void> wait() async {
      for (int i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Answer the agent's two questions so the picture shows a finished plan.
    await wait();
    for (final String answer in <String>['This weekend', 'Somewhere relaxing']) {
      unawaited(talk.send(answer));
      await wait();
    }
    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final ByteData? bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/chat.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
