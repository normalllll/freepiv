import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/shared/logic/optimistic_mutation.dart';

typedef _Toggle = ({bool on, bool updating});

void main() {
  test('a slow failure shows the optimistic state, then rolls it back', () async {
    _Toggle state = (on: false, updating: false);
    final pending = Completer<void>();
    final mutation = runOptimisticMutation<_Toggle>(
      previous: state,
      optimistic: (on: true, updating: true),
      read: () => state,
      write: (next) => state = next,
      mutate: () => pending.future,
      settle: (current) => (on: current.on, updating: false),
      rollback: (previous) => (on: previous.on, updating: false),
    );

    expect(state, (on: true, updating: true));
    pending.completeError(StateError('fixture failure'));
    await expectLater(mutation, throwsStateError);
    expect(state, (on: false, updating: false));
  });
}
