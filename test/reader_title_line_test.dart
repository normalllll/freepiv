import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/ui/custom/reader/reader_title_line.dart';

import 'support/memory_history.dart';
import 'support/pilot_harness.dart';
import 'support/reader_harness.dart';

/// Whether the text [text] shows whole.
bool _whole(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  return paragraph.getMaxIntrinsicWidth(double.infinity) <= paragraph.size.width + 0.5 && !paragraph.didExceedMaxLines;
}

Future<void> _line(WidgetTester tester, String title, String subtitle, {double width = 400}) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ReaderTitleLine(
            gap: 8,
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
            subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  group('the title and the subtitle share the line by what they hold', () {
    final long = 'A' * 60;

    testWidgets('both short: both whole, and the line only as wide as they are', (tester) async {
      await _line(tester, 'Title', 'Author');
      expect(_whole(tester, 'Title'), isTrue);
      expect(_whole(tester, 'Author'), isTrue);
      expect(tester.getSize(find.byType(ReaderTitleLine)).width, 50 + 8 + 60);
    });

    testWidgets('a short author stays whole beside a long title', (tester) async {
      await _line(tester, long, 'Author');
      expect(_whole(tester, 'Author'), isTrue);
      expect(_whole(tester, long), isFalse);
      expect(tester.getSize(find.byType(ReaderTitleLine)).width, 400);
    });

    testWidgets('a short title stays whole beside a long series and author', (tester) async {
      await _line(tester, 'Title', long);
      expect(_whole(tester, 'Title'), isTrue);
      expect(tester.getSize(find.text(long)).width, 400 - 8 - 50);
    });

    testWidgets('two long ones divide the line, the title taking more', (tester) async {
      await _line(tester, long, 'B' * 60);
      final title = tester.getSize(find.text(long)).width, subtitle = tester.getSize(find.text('B' * 60)).width;
      expect(title, closeTo((400 - 8) * .6, 1));
      expect(subtitle, closeTo((400 - 8) * .4, 1));
    });
  });

  group('taps on the text', () {
    late HistoryRepository history;
    setUp(() => history = useMemoryHistory());

    String body() => [for (var i = 0; i < 80; i++) '$readerParagraph $i'].join('\n\n');

    double offset(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

    for (final (label, kind, buttons, turns) in [
      ('a primary click', PointerDeviceKind.mouse, kPrimaryMouseButton, true),
      ('a touch', PointerDeviceKind.touch, kPrimaryButton, true),
      ('a middle click', PointerDeviceKind.mouse, kMiddleMouseButton, false),
      ('a secondary click', PointerDeviceKind.mouse, kSecondaryMouseButton, false),
    ]) {
      testWidgets('$label in the right third ${turns ? 'turns forward' : 'leaves the page where it is'}', (tester) async {
        await mountReader(tester, history, text: readerText(body()));
        final before = offset(tester);
        final size = tester.view.physicalSize / tester.view.devicePixelRatio;
        await tester.tapAt(Offset(size.width * .85, size.height / 2), kind: kind, buttons: buttons);
        await settlePilot(tester);
        expect(offset(tester) > before, turns);
      });
    }

    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      testWidgets('a quick ${kind.name} drag past the slop that comes back where it began does not turn the page', (tester) async {
        await mountReader(tester, history, text: readerText(body()));
        final before = offset(tester);
        final size = tester.view.physicalSize / tester.view.devicePixelRatio;
        final gesture = await tester.startGesture(Offset(size.width * .85, size.height / 2), kind: kind);
        await gesture.moveBy(const Offset(kTouchSlop * 3, 0));
        await gesture.moveBy(const Offset(-kTouchSlop * 3, 0));
        await gesture.up();
        await settlePilot(tester);
        expect(offset(tester), before);
      });
    }

    testWidgets('two fingers down together do not turn the page; one finger alone still does', (tester) async {
      await mountReader(tester, history, text: readerText(body()));
      final before = offset(tester);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final point = Offset(size.width * .85, size.height / 2);
      final first = await tester.startGesture(point);
      final second = await tester.startGesture(point + const Offset(4, 0));
      await second.up();
      await first.up();
      await settlePilot(tester);
      expect(offset(tester), before, reason: 'neither finger counts as a tap');

      await tester.tapAt(point);
      await settlePilot(tester);
      expect(offset(tester), greaterThan(before), reason: 'the next tap is a tap again');
    });
  });
}
