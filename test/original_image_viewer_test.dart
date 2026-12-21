import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/downloads/download_manager.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/dev/sample_images.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/widgets/original_image_viewer_page.dart';
import 'package:freepiv/ui/compositions/pixiv_image.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

/// A manager whose folder and permission check waits on [ready], then saves
/// nothing but records what it was asked to save.
class _GatedManager implements DownloadManager {
  // Made inside the test that uses it, so it completes in the test's time.
  Completer<void>? _ready;
  Completer<void> get ready => _ready ??= Completer<void>();
  final saved = <({DownloadOrigin origin, DownloadSource source, List<int> bytes, Uri sourceUrl, String? thumbnailUrl})>[];

  @override
  Future<void> ensureReadyForDownloads() => ready.future;

  @override
  Future<DownloadedFile> saveBytes({
    required DownloadOrigin origin,
    required DownloadSource source,
    required Uint8List bytes,
    required Uri sourceUrl,
    String? filename,
    String? title,
    String? thumbnailUrl,
    DownloadPart? part,
    DownloadValidationOptions validation = const DownloadValidationOptions(),
  }) async {
    saved.add((origin: origin, source: source, bytes: bytes, sourceUrl: sourceUrl, thumbnailUrl: thumbnailUrl));
    return DownloadedFile(path: 'saved', bytesWritten: bytes.length);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Every sample picture keeps a file of one byte: its seed.
Uint8List? _keptSeed(ImageProvider image) => image is SampleImage ? Uint8List.fromList([image.seed]) : null;

/// Lets the sample originals draw, which takes real time.
Future<void> _loadOriginals(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await settlePilot(tester);
}

Future<void> _tapDownload(WidgetTester tester) async {
  await _loadOriginals(tester);
  await tester.tap(find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == 'Download').hitTestable());
  await tester.pump();
}

OriginalImageViewerArgs _args({String title = 'Sample work', DownloadSource source = const ArtworkSource(illustId: 1, title: 'Sample work')}) =>
    OriginalImageViewerArgs(
      title: title,
      source: source,
      pages: [
        for (var index = 0; index < 3; index++)
          OriginalImagePage(
            url: sampleImageUrl(index),
            previewUrl: sampleImageUrl(index, width: 60, height: 80),
            downloadOrigin: ArtworkPage(illustId: 1, pageIndex: index),
          ),
      ],
    );

void main() {
  setUp(() => pixivImageOverride = sampleImageProvider);
  tearDown(() => pixivImageOverride = null);

  testWidgets('the top row names the work and the page; the arrow keys turn pages', (tester) async {
    await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
    expect(find.text('Sample work'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settlePilot(tester);
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await settlePilot(tester);
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('copy and download wait for the original file, which sample pictures never give', (tester) async {
    await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
    final download = tester.widgetList<FrostButton>(find.byType(FrostButton)).firstWhere((button) => button.label == 'Download');
    expect(download.onPressed, isNull);
  });

  group('downloading while the folder or permission is checked', () {
    late _GatedManager manager;

    setUp(() {
      manager = _GatedManager();
      downloadManagerOverride = manager;
      pixivImageBytesOverride = _keptSeed;
    });
    tearDown(() {
      downloadManagerOverride = null;
      pixivImageBytesOverride = null;
    });

    testWidgets('turning the page meanwhile saves the page asked for, with its own address and preview', (tester) async {
      await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
      await _tapDownload(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settlePilot(tester);
      expect(find.text('2 / 3'), findsOneWidget);
      manager.ready.complete();
      await settlePilot(tester);
      expect(manager.saved, hasLength(1));
      final saved = manager.saved.single;
      expect(saved.origin, const ArtworkPage(illustId: 1, pageIndex: 0));
      expect(saved.bytes, [0]);
      expect(saved.sourceUrl, Uri.parse(sampleImageUrl(0)));
      expect(saved.thumbnailUrl, sampleImageUrl(0, width: 60, height: 80));
    });

    testWidgets('closing the viewer meanwhile still saves the page asked for', (tester) async {
      await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settlePilot(tester);
      await _tapDownload(tester);
      await mountPilotPage(tester, const SizedBox());
      manager.ready.complete();
      await settlePilot(tester);
      expect(manager.saved.single.origin, const ArtworkPage(illustId: 1, pageIndex: 1));
      expect(manager.saved.single.source, const ArtworkSource(illustId: 1, title: 'Sample work'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the viewer given another work meanwhile still files the page under the work asked for', (tester) async {
      final args = ValueNotifier(_args());
      addTearDown(args.dispose);
      await mountPilotPage(
        tester,
        ValueListenableBuilder(
          valueListenable: args,
          builder: (context, value, _) => OriginalImageViewerPage(args: value),
        ),
      );
      await _tapDownload(tester);
      args.value = _args(
        title: 'Other',
        source: const ArtworkSource(illustId: 2, title: 'Other'),
      );
      await settlePilot(tester);
      expect(find.text('Other'), findsOneWidget);
      manager.ready.complete();
      await settlePilot(tester);
      expect(manager.saved.single.source, const ArtworkSource(illustId: 1, title: 'Sample work'));
    });

    testWidgets('a refused permission saves nothing and lets the download be asked again', (tester) async {
      await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
      await _tapDownload(tester);
      manager.ready.completeError(const DownloadException('Download permission was denied.'));
      await settlePilot(tester);
      expect(manager.saved, isEmpty);
      final download = tester.widgetList<FrostButton>(find.byType(FrostButton)).firstWhere((button) => button.label == 'Download');
      expect(download.onPressed, isNotNull);
    });
  });

  group('the page counter', () {
    /// Whether the counter shows the whole of [text].
    bool whole(WidgetTester tester, String text) {
      final paragraph = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(text), matching: find.byType(RichText), matchRoot: true).first);
      return paragraph.getMaxIntrinsicWidth(double.infinity) <= paragraph.size.width + 0.5 && !paragraph.didExceedMaxLines;
    }

    testWidgets('reads as a page of a total on the first and the last page', (tester) async {
      final semantics = tester.ensureSemantics();
      await mountPilotPage(tester, OriginalImageViewerPage(args: _args()));
      expect(find.bySemanticsLabel(RegExp('Page 1 of 3')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settlePilot(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settlePilot(tester);
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Page 3 of 3')), findsOneWidget);
      semantics.dispose();
    });

    for (final locale in AppLocale.values) {
      for (final (size, textScale) in [(phoneSize, 2.0), (desktopSize, 1.0)]) {
        testWidgets('stays whole beside a long title in ${locale.languageCode}-${locale.countryCode} at $size', (tester) async {
          await mountPilotPage(
            tester,
            OriginalImageViewerPage(args: _args(title: longText)),
            size: size,
            textScale: textScale,
            locale: locale,
          );
          final counter = t.viewer.counter(page: 1, total: 3);
          expect(whole(tester, counter), isTrue);
          expect(tester.getRect(find.text(counter)).right, lessThanOrEqualTo(size.width));
          expect(tester.getRect(find.text(longText)).right, lessThanOrEqualTo(tester.getRect(find.text(counter)).left), reason: 'the title gives way');
          expectNoLayoutErrors(tester);
        });
      }
    }
  });

  testWidgets('a long title fits a phone at double text size', (tester) async {
    await mountPilotPage(
      tester,
      OriginalImageViewerPage(args: _args(title: longText)),
      size: phoneSize,
      textScale: 2,
    );
    expectNoLayoutErrors(tester);
  });

  test('the viewer strings exist in all four languages', () => expectLocalesComplete(['viewer']));
}
