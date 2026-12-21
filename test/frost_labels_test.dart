import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/i18n/strings.g.dart';

void main() {
  for (final (locale, one, two, many, oneWithProgress, progress) in [
    (AppLocale.enUs, '1 item', '2 items', (String count) => '$count items', '1 item, 40% complete', '40% complete'),
    (AppLocale.zhCn, '1 项', '2 项', (String count) => '$count 项', '1 项，已完成 40%', '已完成 40%'),
    (AppLocale.zhHantTw, '1 項', '2 項', (String count) => '$count 項', '1 項，已完成 40%', '已完成 40%'),
    (AppLocale.jaJp, '1件', '2件', (String count) => '$count件', '1件、進捗40%', '進捗40%'),
  ]) {
    testWidgets('${locale.name}: a navigation entry counts its items, keeps its progress and logs nothing', (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.enUs));
      late String Function(int, int?) status;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            status = freepivFrostLabels(context).navigationStatus;
            return const SizedBox();
          },
        ),
      );
      final printed = <String>[];
      runZoned(() {
        expect(status(0, null), isEmpty);
        expect(status(1, null), one);
        expect(status(2, null), two);
        expect(status(12345, null), many(formatCount(12345)));
        expect(status(1, 40), oneWithProgress);
        expect(status(0, 40), progress);
      }, zoneSpecification: ZoneSpecification(print: (_, _, _, line) => printed.add(line)));
      expect(printed, isEmpty);
    });
  }

  test('the working avatar line ends without an ellipsis in every language, beside its activity indicator', () async {
    for (final locale in AppLocale.values) {
      final t = await locale.build();
      expect(t.profileEdit.avatarWorking, isNot(endsWith('…')), reason: '$locale');
      expect(t.profileEdit.avatarWorking, isNot(endsWith('...')), reason: '$locale');
    }
  });
}
