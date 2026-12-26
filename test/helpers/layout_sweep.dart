import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// Screens the app must fit, in dp: small and ordinary phones, a phone held
/// sideways, split screen, a foldable's two sides, and tablets.
const layoutSizes = [
  Size(280, 653),
  Size(320, 568),
  Size(360, 640),
  Size(412, 915),
  Size(568, 320),
  Size(915, 412),
  Size(360, 320),
  Size(673, 841),
  Size(800, 1280),
  Size(1280, 800),
];

/// The system's text sizes: usual, large, and the largest Android offers.
const layoutTextScales = [1.0, 1.3, 2.0];

/// A screen, and how to reach a sheet or dialog on it.
typedef LayoutCase = ({
  String name,
  String location,
  Map<String, Object> prefs,
  bool keyboard,
  List<Override> Function()? overrides,
  Future<void> Function(WidgetTester tester, TestApp app)? open,
});

LayoutCase at(
  String location, {
  String? name,
  Map<String, Object> prefs = const {},

  /// Whether to lay it out with the keyboard open too.
  bool keyboard = false,
  List<Override> Function()? overrides,
  Future<void> Function(WidgetTester tester, TestApp app)? open,
}) => (
  name: name ?? location,
  location: location,
  prefs: prefs,
  keyboard: keyboard,
  overrides: overrides,
  open: open,
);

/// The device's own fonts, so that widths are what a phone shows (the test
/// font draws every letter as a full square).
Future<void> loadDeviceFonts() async {
  final runner = Platform.resolvedExecutable.replaceAll(r'\', '/');
  final cache = runner.substring(0, runner.indexOf('/artifacts/'));
  final folder = '$cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File('$folder/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    return loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

/// Screens tried with the keyboard open, and its height on each.
const _keyboards = {
  (280, 653): 260.0,
  (320, 568): 250.0,
  (360, 640): 270.0,
  (568, 320): 180.0,
  (915, 412): 220.0,
  (800, 1280): 380.0,
  (1280, 800): 380.0,
};

const _scrolled = [Size(280, 653), Size(568, 320)];

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Scrolls the largest list on screen down page by page (a long one only so
/// far), then back to the top.
Future<void> _scrollThrough(WidgetTester tester) async {
  final lists = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => s.position.axis == Axis.vertical && s.position.hasPixels)
      .toList();
  if (lists.isEmpty) return;
  double height(ScrollableState s) => s.position.viewportDimension;
  final list = lists.reduce((a, b) => height(b) > height(a) ? b : a);
  for (var page = 0; page < 25 && list.mounted; page++) {
    final position = list.position;
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + position.viewportDimension * 0.8).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
    await _pumpFrames(tester);
  }
  if (list.mounted) list.position.jumpTo(0);
  await _pumpFrames(tester);
}

/// Declares one test per case: the screen is laid out at every size and text
/// size, and nothing may overflow.
void sweepLayouts(String language, List<LayoutCase> cases) {
  setUpAll(loadDeviceFonts);
  for (final c in cases) {
    testWidgets('$language: ${c.name} fits every screen', (tester) async {
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await TestApp.pump(
        tester,
        location: c.location,
        prefs: {'settings.language': language, ...c.prefs},
        overrides: c.overrides?.call() ?? const [],
      );
      await c.open?.call(tester, app);
      final problems = <String>[];
      for (final scale in layoutTextScales) {
        tester.view.viewInsets = FakeViewPadding.zero;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        for (final (size, keyboard) in [
          for (final size in layoutSizes) (size, 0.0),
          if (c.keyboard)
            for (final MapEntry(key: (w, h), :value) in _keyboards.entries)
              (Size(w.toDouble(), h.toDouble()), value),
        ]) {
          if (keyboard > 0) {
            // As on a phone: a keyboard opens on the screen as it stands,
            // it does not stay open through a change of screen.
            tester.view.viewInsets = FakeViewPadding.zero;
            await _pumpFrames(tester);
          }
          tester.view.physicalSize = size * tester.view.devicePixelRatio;
          if (keyboard > 0) {
            await _pumpFrames(tester);
            tester.view.viewInsets = FakeViewPadding(
              bottom: keyboard * tester.view.devicePixelRatio,
            );
          }
          await _pumpFrames(tester);
          // To the end and back at the tightest sizes, where what is below
          // the first screen has the least room.
          if (_scrolled.contains(size)) await _scrollThrough(tester);
          for (
            var problem = tester.takeException();
            problem != null;
            problem = tester.takeException()
          ) {
            // A sensor or service only a real phone has.
            if (problem is MissingPluginException) continue;
            final text = '$problem'.split('\n').first;
            problems.add(
              '${size.width.round()}x${size.height.round()} '
              'text ${scale}x${keyboard > 0 ? ' keyboard' : ''}: $text',
            );
          }
        }
      }
      await app.dispose(tester);
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
