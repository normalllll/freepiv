import 'package:flutter/widgets.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:frost_ui/frost_ui.dart';

/// One of the neighbours in [AppAdjacentLinks].
typedef AppAdjacentLink = ({String label, VoidCallback onPressed});

/// The way to the previous and the next piece of a series of readings: side by
/// side at the two edges, one under the other where their labels do not fit in
/// a row. One on its own keeps its edge.
class AppAdjacentLinks extends StatelessWidget {
  const AppAdjacentLinks({this.previous, this.next, super.key});

  final AppAdjacentLink? previous;
  final AppAdjacentLink? next;

  @override
  Widget build(BuildContext context) {
    final before = switch (previous) {
      (:final label, :final onPressed) => FrostButton.outlined(label: label, icon: PivIcons.chevronLeft, onPressed: onPressed),
      null => null,
    };
    final after = switch (next) {
      (:final label, :final onPressed) => FrostButton.outlined(label: label, icon: PivIcons.chevronRight, onPressed: onPressed),
      null => null,
    };
    if (before == null || after == null) {
      return Align(
        alignment: before == null ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: before ?? after ?? const SizedBox.shrink(),
      );
    }
    return OverflowBar(alignment: MainAxisAlignment.spaceBetween, spacing: FrostGap.related, overflowSpacing: FrostGap.related, children: [before, after]);
  }
}
