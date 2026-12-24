import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/features/novel/presentation/reader/chrome/reader_bottom_panel.dart';

import 'support/memory_history.dart';
import 'support/pilot_harness.dart';
import 'support/reader_harness.dart';

void main() {
  late HistoryRepository history;
  setUp(() => history = useMemoryHistory());

  testWidgets('the chapter row shows with several chapters', (tester) async {
    await mountReader(tester, history);
    await showReaderBars(tester);
    expect(find.byKey(const ValueKey('reader-chapter-title')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-progress')), findsOneWidget);
  });

  testWidgets('a single chapter has no chapter row and keeps the rest of the panel', (tester) async {
    await mountReader(tester, history, text: readerText('$readerParagraph\n\n$readerParagraph 2'));
    await showReaderBars(tester);
    expect(find.byType(ReaderBottomPanel), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-chapter-title')), findsNothing);
    expect(find.byKey(const ValueKey('reader-progress')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-settings')), findsOneWidget);
  });

  for (final settings in [readerScrollSettings, readerPagedSettings]) {
    testWidgets('after a jump the panel leads back to the place it left, ${settings == readerPagedSettings ? 'paged' : 'scrolling'}', (tester) async {
      await mountReader(tester, history, settings: settings, size: phoneSize);
      for (var screen = 0; screen < 3; screen++) {
        readerController(tester).nextScreen();
        await settlePilot(tester);
      }
      await showReaderBars(tester);
      final back = find.byKey(const ValueKey('reader-return'));
      final panel = find.byType(ReaderBottomPanel);
      expect(back, findsNothing);
      final place = readerController(tester).offset;
      final height = tester.getSize(panel).height;
      expect(place, greaterThan(0));

      final track = tester.getRect(find.byKey(const ValueKey('reader-progress')));
      await tester.tapAt(Offset(track.left + track.width * .8, track.center.dy));
      await settlePilot(tester);
      expect(readerController(tester).offset, greaterThan(place));
      expect(tester.getSize(panel).height, height, reason: 'the track stays under the finger');
      await tester.tap(back);
      await settlePilot(tester);
      expect(readerController(tester).offset, place);
      expect(back, findsNothing);
      expectNoLayoutErrors(tester);
    });
  }
}
