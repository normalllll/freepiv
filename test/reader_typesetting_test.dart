import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/ui/custom/reader/reader_typesetting.dart';

ReaderTypesetting _typesetting({required double size, Locale? locale, double scale = 1, ReaderMargins margins = ReaderMargins.regular}) => ReaderTypesetting(
  textSize: size,
  lineHeight: 1.8,
  textScaler: TextScaler.linear(scale),
  body: TextStyle(fontSize: size, height: 1.8),
  chapterTitle: TextStyle(fontSize: size * 1.3),
  margins: margins,
  locale: locale,
  palette: const ReaderPalette(
    background: Color(0xFFFFFFFF),
    text: Color(0xFF000000),
    secondary: Color(0xFF666666),
    link: Color(0xFF0000FF),
    ruby: Color(0xFF333333),
    selection: Color(0x330000FF),
  ),
);

void main() {
  // The test font sets every glyph as a square, as Chinese and Japanese fonts do.
  for (final language in ['zh', 'ja']) {
    test('a line of $language is as many whole glyphs as fit, and fills its column', () {
      for (final width in [320.0, 360.0, 390.0, 412.0, 768.0, 1147.0]) {
        for (final (size, scale) in [(14.0, 1.0), (17.0, 1.15), (18.0, 1.0), (22.0, 1.3)]) {
          for (final margins in ReaderMargins.values) {
            final typesetting = _typesetting(size: size, scale: scale, margins: margins, locale: Locale(language));
            final glyph = size * scale;
            final column = typesetting.columnWidth(width);
            final fit = ((width - 2 * typesetting.horizontalPadding) / glyph).floor().clamp(0, ReaderTypesetting.maxColumnGlyphs);
            final painter = TextPainter(
              text: TextSpan(text: '\u6587' * 200, style: typesetting.body),
              textScaler: typesetting.textScaler,
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: column);
            final where = '$size x$scale at $width, ${margins.name}';
            expect(painter.getLineBoundary(const TextPosition(offset: 0)).end, fit, reason: where);
            expect(column - fit * glyph, inInclusiveRange(0, .5), reason: where);
            painter.dispose();
          }
        }
      }
    });
  }

  test('other text takes the whole room', () {
    expect(_typesetting(size: 18).columnWidth(390), 334);
    expect(_typesetting(size: 18, locale: const Locale('ko')).columnWidth(390), 334);
  });
}
