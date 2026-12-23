import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';

import '../tool/automation_entry.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  testWidgets('on Android the state names the package, instance and physical viewport', (tester) async {
    final native = automationState()['native']! as Map<String, Object?>;
    expect(native.keys, unorderedEquals(['pid', 'package', 'instanceToken', 'viewBounds']));
    expect(native['viewBounds'], {'x': 0, 'y': 0, 'width': tester.view.physicalSize.width, 'height': tester.view.physicalSize.height});
    expect(native['instanceToken'], instanceToken);
    expect(instanceToken, isNotEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('on other desktops the state holds the process id alone', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect((automationState()['native']! as Map<String, Object?>).keys, ['pid']);
  });

  testWidgets('the wheel scrolls what is under the point, and only that', (tester) async {
    final left = ScrollController(), right = ScrollController();
    addTearDown(left.dispose);
    addTearDown(right.dispose);
    await tester.pumpWidget(
      automationHost(
        Row(
          children: [
            for (final controller in [left, right])
              Expanded(
                child: SingleChildScrollView(controller: controller, child: const SizedBox(height: 5000, width: 400)),
              ),
          ],
        ),
      ),
    );
    automationWheel(const Offset(100, 300), const Offset(0, 120));
    await tester.pump();
    expect((left.offset, right.offset), (120, 0));
    automationWheel(const Offset(100, 300), const Offset(0, -50));
    await tester.pump();
    expect((left.offset, right.offset), (70, 0));
  });

  testWidgets('the text scale changes in place and goes back to the system one', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.25;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => setAutomationTextScale('system'));
    late double shown;
    await tester.pumpWidget(
      automationHost(
        Builder(
          builder: (context) {
            shown = MediaQuery.textScalerOf(context).scale(10);
            return const _Kept();
          },
        ),
      ),
    );
    final state = tester.state(find.byType(_Kept));
    expect(shown, 12.5);
    for (final (value, size) in [('2', 20.0), ('1', 10.0), ('system', 12.5)]) {
      setAutomationTextScale(value);
      await tester.pump();
      expect(shown, size, reason: value);
      expect(tester.state(find.byType(_Kept)), same(state), reason: 'the app keeps its state');
    }
  });

  test('following a sample user fails as offline unless it is set to succeed', () async {
    addTearDown(() => sampleFollowsSucceed = false);
    final api = samplePixivApiFor(null);
    Future<void> expectBoth(Matcher matcher) async {
      await expectLater(api.postFollowAdd(userId: 1, restrict: Restrict.public), matcher);
      await expectLater(api.postFollowDelete(userId: 1), matcher);
    }

    await expectBoth(throwsStateError);
    sampleFollowsSucceed = true;
    await expectBoth(completes);
    sampleFollowsSucceed = false;
    await expectBoth(throwsStateError);
  });
}

class _Kept extends StatefulWidget {
  const _Kept();

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}
