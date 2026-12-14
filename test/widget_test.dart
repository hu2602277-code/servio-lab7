import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servio/preview.dart' as app;

void main() {
  testWidgets(
    'Register, sign out, log in, create, edit, cancel and confirm deletion',
    (t) async {
      t.view.physicalSize = const Size(430, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final root = Platform.environment['FLUTTER_ROOT'];
      if (root != null) {
        for (final font in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(font.key)
            ..addFont(
              Future.value(
                ByteData.sublistView(
                  File('$root/bin/cache/artifacts/material_fonts/${font.value}')
                      .readAsBytesSync(),
                ),
              ),
            );
          await loader.load();
        }
      }
      app.main();
      await t.pumpAndSettle();
      Future<void> shot(int i) async {
        if (!const bool.fromEnvironment('capture')) return;
        await t.pump(const Duration(seconds: 5));
        await t.pumpAndSettle();
        final boundary = t.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        await t.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory('captures').createSync();
          File('captures/$i.png').writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> tap(String text) async {
        await t.tap(find.text(text));
        await t.pumpAndSettle();
      }

      Future<void> fill(int i, String value) async {
        await t.enterText(find.byType(TextFormField).at(i), value);
        await t.pumpAndSettle();
      }

      Future<void> credentials() async {
        await fill(0, 'studio@example.com');
        await fill(1, 'demo-only');
      }

      await shot(1);
      await tap('New User Account');
      await shot(2);
      await tap('Create account');
      expect(find.text('Enter a valid email.'), findsOneWidget);
      await credentials();
      await fill(2, 'different');
      await tap('Create account');
      expect(find.text('Passwords must match.'), findsOneWidget);
      await fill(2, 'demo-only');
      await tap('Create account');
      await tap('Logout');
      await tap('Login');
      await shot(3);
      await credentials();
      await tap('Login');
      await shot(4);
      await tap('Add service');
      await tap('Save');
      expect(find.text('Required'), findsNWidgets(2));
      await fill(0, 'Poster design');
      await fill(1, 'A custom event poster for print and social media.');
      await t.tap(find.byTooltip('Design'));
      await t.pumpAndSettle();
      await shot(5);
      await tap('Save');
      await shot(6);
      await tap('Edit');
      await fill(0, 'Event photography');
      await fill(1, 'Two hours of coverage and 30 edited photos.');
      await t.tap(find.byTooltip('Photo'));
      await t.pumpAndSettle();
      await shot(7);
      await tap('Save');
      expect(find.text('Event photography'), findsOneWidget);
      await shot(9);
      await t.tap(find.byTooltip('Delete service'));
      await t.pumpAndSettle();
      await shot(8);
      await tap('Cancel');
      await t.tap(find.byTooltip('Delete service'));
      await t.pumpAndSettle();
      await tap('Delete');
      expect(find.text('Your catalog is empty'), findsOneWidget);
      await shot(10);
      await tap('Logout');
      expect(find.text('Login'), findsOneWidget);
    },
  );
}
