import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show MatrixUtils, OffsetLayer;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/app_settings_providers.dart';
import 'package:freepiv/features/series/series_widgets.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/custom/reader/reader_typesetting.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/memory_history.dart';
import 'support/pilot_harness.dart';
import 'support/reader_harness.dart';

double _contrast(Color ink, Color ground) {
  final a = ink.computeLuminance(), b = ground.computeLuminance();
  return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}

SystemUiOverlayStyle _style(WidgetTester tester, double y) =>
    // ignore: invalid_use_of_protected_member
    tester.binding.renderViews.single.layer!.find<SystemUiOverlayStyle>(Offset(tester.view.physicalSize.width / 2, y))!;

Brightness _look(WidgetTester tester, Finder finder) => FrostThemeTokens.of(tester.element(finder)).brightness;

/// The look that suits [theme]'s paper; without a paper, the app's own.
Brightness _paperLook(WidgetTester tester, Finder finder, ReaderTheme theme) => theme == ReaderTheme.app
    ? tester.platformDispatcher.platformBrightness
    : ReaderPalette.of(tester.element(finder), theme).background.computeLuminance() > .5
    ? Brightness.light
    : Brightness.dark;

/// The contrast of each text and glyph in [area] as it is painted: the pixel
/// that stands out most from the one beside it. Glyphs of the test font are
/// solid, so that pixel is the full ink.
Future<Map<Element, double>> _painted(WidgetTester tester, Finder area) async {
  final view = tester.binding.renderViews.single;
  final size = tester.view.physicalSize;
  final width = size.width.toInt();
  final bytes = (await tester.runAsync(() async {
    // ignore: invalid_use_of_protected_member
    final image = await (view.layer! as OffsetLayer).toImage(Offset.zero & size);
    final data = await image.toByteData();
    image.dispose();
    return data!;
  }))!;
  Color at(int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(255, bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
  }

  final painted = <Element, double>{};
  for (final element in find.descendant(of: area, matching: find.byType(RichText)).evaluate()) {
    final box = element.renderObject! as RenderBox;
    final rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
    expect((Offset.zero & size).contains(rect.topLeft) && (Offset.zero & size).contains(rect.bottomRight), isTrue, reason: 'in view');
    final ground = at(rect.left.floor() - 2, rect.center.dy.round());
    var most = 1.0;
    for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
      for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
        most = math.max(most, _contrast(at(x, y), ground));
      }
    }
    painted[element] = most;
  }
  return painted;
}

Future<void> _expectReadable(WidgetTester tester, Finder area) async {
  final painted = await _painted(tester, area);
  expect(painted, isNotEmpty);
  for (final MapEntry(key: element, value: contrast) in painted.entries) {
    // Frost pairs these labels with a fill of their own, the same on any paper.
    final minimum = element.findAncestorWidgetOfExactType<AppSeriesWatchButton>() != null
        ? 2.7
        : element.findAncestorWidgetOfExactType<FrostBadge>() != null
        ? 4.0
        : 4.5;
    expect(contrast, greaterThanOrEqualTo(minimum), reason: (element.widget as RichText).text.toPlainText());
  }
}

void main() {
  late HistoryRepository history;
  setUp(() => history = useMemoryHistory());

  final text = readerText(
    readerChapters(titles: const ['Coda']),
    seriesId: '500',
    seriesTitle: 'The shore stories',
    seriesNavigation: const NovelNavigationInfo(
      nextNovel: NovelNavigationItem(id: '70001', title: 'The tide table', contentOrder: '4', viewable: true),
      prevNovel: NovelNavigationItem(id: '69999', title: 'The first light', contentOrder: '2', viewable: true),
    ),
  );
  final card = find.byKey(const ValueKey('reader-end-card'));

  Future<void> atEnd(WidgetTester tester) async {
    readerController(tester).goToEnd();
    await settlePilot(tester);
    final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(position.maxScrollExtent);
    await settlePilot(tester);
  }

  for (final brightness in Brightness.values) {
    for (final theme in ReaderTheme.values) {
      testWidgets('${theme.name} paper in the ${brightness.name} app: the end card reads, and the status icons suit the paper', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await mountReader(tester, history, text: text, settings: {...readerScrollSettings, 'themeMode': 0, 'readerTheme': theme.name}, size: phoneSize);
        await atEnd(tester);
        expect(_look(tester, card), _paperLook(tester, card, theme));
        await _expectReadable(tester, card);

        readerState(tester).chrome.hide();
        await settlePilot(tester);
        final paper = ReaderPalette.of(tester.element(card), theme).background;
        final lightPaper = paper.computeLuminance() > .5;
        expect(_style(tester, 2).statusBarIconBrightness, lightPaper ? Brightness.dark : Brightness.light);

        await showReaderBars(tester);
        expect(_style(tester, 2).statusBarIconBrightness, brightness == Brightness.dark ? Brightness.light : Brightness.dark, reason: 'over the bar');
        expectNoLayoutErrors(tester);
      });

      testWidgets('${theme.name} paper in the ${brightness.name} app: the end card reads in pages', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await mountReader(tester, history, text: text, settings: {...readerPagedSettings, 'themeMode': 0, 'readerTheme': theme.name}, size: phoneSize);
        readerController(tester).goToEnd();
        await settlePilot(tester);
        expect(card, findsOneWidget);
        expect(_look(tester, card), _paperLook(tester, card, theme));
        await _expectReadable(tester, card);
        expect(readerController(tester).atEnd, isTrue);
        expectNoLayoutErrors(tester);
      });
    }
  }

  for (final brightness in Brightness.values) {
    for (final theme in ReaderTheme.values) {
      testWidgets('${theme.name} paper in the ${brightness.name} app: a work, a missing picture and an empty text read', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        Future<void> mount(WebviewNovel text) =>
            mountReader(tester, history, text: text, settings: {...readerScrollSettings, 'themeMode': 0, 'readerTheme': theme.name}, size: phoneSize);

        await mount(
          readerText(
            '[pixivimage:9001]\n\n[uploadedimage:404]',
            works: [
              WebviewNovelEmbeddedWork(
                key: '9001',
                illustId: 9001,
                page: 1,
                visible: true,
                title: 'Lanterns on the pier',
                xRestrict: 1,
                userId: '2000',
                userName: 'Sample author',
                imageMedium: readerImageUrl(210, width: 540, height: 756),
                imageOriginal: readerImageUrl(210, width: 1000, height: 1400),
              ),
            ],
          ),
        );
        readerState(tester).chrome.hide();
        await settlePilot(tester);
        final work = find.byKey(const ValueKey('reader-work-card'));
        final missing = find.text(t.novel.reader.embeddedImageUnavailable);
        for (final part in [work, missing]) {
          expect(_look(tester, part), _paperLook(tester, part, theme));
        }
        await _expectReadable(tester, work);
        await _expectReadable(tester, find.ancestor(of: missing, matching: find.byType(FrostText)));

        await mount(readerText(''));
        await _expectReadable(tester, find.byType(FrostEmptyState));
        expectNoLayoutErrors(tester);
      });
    }
  }

  for (final settings in [readerScrollSettings, readerPagedSettings]) {
    final mode = settings == readerPagedSettings ? 'paged' : 'scrolling';
    testWidgets('changing the paper keeps the place and the focus at the end, and what lies over it keeps the app\'s look, $mode', (tester) async {
      await mountReader(tester, history, text: text, settings: settings, size: phoneSize);
      final appLook = FrostThemeTokens.of(readerState(tester).context).brightness;
      if (settings == readerPagedSettings) {
        readerController(tester).goToEnd();
        await settlePilot(tester);
      } else {
        await atEnd(tester);
      }
      final comments = find.descendant(of: find.byKey(const ValueKey('reader-end-comments')), matching: find.byType(RichText)).last;
      final focus = Focus.of(tester.element(comments));
      focus.requestFocus();
      await settlePilot(tester);
      final place = tester.getRect(comments);
      for (final theme in [ReaderTheme.black, ReaderTheme.paper, ReaderTheme.night, ReaderTheme.app]) {
        readerState(tester).ref.read(readerSettingsProvider.notifier).setTheme(theme);
        await settlePilot(tester);
        expect(focus.hasPrimaryFocus, isTrue);
        expect(tester.getRect(comments), place);
        if (theme == ReaderTheme.black) {
          expect(_look(tester, comments), Brightness.dark);
          await showReaderBars(tester);
          unawaited(showFrostDialog<void>(context: tester.element(comments), builder: (_) => const FrostText('over the paper')));
          await settlePilot(tester);
          expect(_look(tester, find.text('over the paper')), appLook);
          Navigator.of(tester.element(find.text('over the paper'))).pop();
          await settlePilot(tester);
          focus.requestFocus();
          await settlePilot(tester);
        }
      }
      expectNoLayoutErrors(tester);
    });

    testWidgets('changing the paper keeps the place, ${settings == readerPagedSettings ? 'paged' : 'scrolling'}', (tester) async {
      await mountReader(tester, history, text: text, settings: settings, size: phoneSize);
      readerController(tester).nextScreen();
      await settlePilot(tester);
      final offset = readerController(tester).offset;
      final state = readerState(tester);
      expect(offset, greaterThan(0));
      for (final theme in [ReaderTheme.paper, ReaderTheme.black, ReaderTheme.app]) {
        state.ref.read(readerSettingsProvider.notifier).setTheme(theme);
        await settlePilot(tester);
        expect(readerState(tester), same(state));
        expect(readerController(tester).offset, offset);
      }
      readerController(tester).goToEnd();
      await settlePilot(tester);
      state.ref.read(readerSettingsProvider.notifier).setTheme(ReaderTheme.paper);
      await settlePilot(tester);
      expectNoLayoutErrors(tester);
    });
  }
}
