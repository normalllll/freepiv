import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/user_detail/presentation/user_detail_page.dart';
import 'package:freepiv/features/user_detail/presentation/user_identity_header.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/api.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/ui/compositions/user_card.dart';
import 'package:freepiv/ui/compositions/work_actions.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import 'support/pilot_harness.dart';
import 'support/work_fakes.dart';

/// Takes every follow and unfollow.
class _Api implements PixivApi {
  @override
  Future<String> postFollowAdd({required int userId, required Restrict restrict}) async => '';

  @override
  Future<String> postFollowDelete({required int userId}) async => '';

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Finder get _button => find.descendant(of: find.byType(AppFollowButton), matching: find.byType(FrostButton));

/// The label [text] as laid out in the button, shown or not.
Finder _label(String text) => find.descendant(of: _button, matching: find.text(text, skipOffstage: false));

FontWeight? _weight(WidgetTester tester, String text) =>
    tester.widget<RichText>(find.descendant(of: _label(text), matching: find.byType(RichText, skipOffstage: false), matchRoot: true)).text.style?.fontWeight;

/// Whether only [shown] of the two labels is visible and announced.
void _expectOnly(WidgetTester tester, String shown, String hidden) {
  bool visible(String text) => tester.widget<Visibility>(find.ancestor(of: _label(text), matching: find.byType(Visibility)).first).visible;
  expect((visible(shown), visible(hidden)), (true, false));
  final data = tester.getSemantics(_button).getSemanticsData();
  expect(data.label, shown);
  expect(data.flagsCollection.isEnabled, Tristate.isTrue);
  expect(find.descendant(of: _button, matching: find.bySemanticsLabel(hidden)), findsNothing);
}

void main() {
  setUp(() => pixivApi = _Api());

  final card = UserPreview(user: fakeUser(7), illusts: const [], isMuted: false);
  for (final (place, page, name) in <(String, Widget, Finder Function())>[
    (
      'user card',
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 480, child: AppUserCard(preview: card)),
      ),
      () => find.text(card.user.name),
    ),
    (
      'author header',
      UserDetailPage(userId: 2000, userDetail: sampleUserDetail),
      () => find.descendant(of: find.byType(UserIdentityHeader), matching: find.text(sampleUserDetail.user.name)),
    ),
  ]) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('$place, ${brightness.name}, text at $textScale: following moves nothing and announces the current label alone', (tester) async {
          final semantics = tester.ensureSemantics();
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
          await mountPilotPage(tester, page, textScale: textScale);
          expect(Theme.of(tester.element(_button)).brightness, brightness);
          final follow = t.follow.follow, following = t.follow.followed;
          final followed = tester.widget<FrostButton>(_button).label == following;
          final (first, second) = followed ? (following, follow) : (follow, following);

          final button = tester.getRect(_button), beside = tester.getRect(name());
          final weight = _weight(tester, first);
          _expectOnly(tester, first, second);
          for (final (shown, hidden) in [(second, first), (first, second)]) {
            await tester.tap(_button);
            await settlePilot(tester);
            _expectOnly(tester, shown, hidden);
            expect(tester.getRect(_button), button);
            expect(tester.getRect(name()), beside);
            // A heavier label would be wider in the app's own fonts.
            expect(_weight(tester, shown), weight);
          }
          expectNoLayoutErrors(tester);
          semantics.dispose();
        });
      }
    }
  }
}
