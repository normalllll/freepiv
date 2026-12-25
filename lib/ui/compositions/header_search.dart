import 'package:flutter/widgets.dart';
import 'package:frost_ui/frost_ui.dart';

/// Gives a page header its title and actions back once the search field that
/// covers them is left: a listener for [field]. The words typed stay.
///
/// A window or an app that goes to the background takes the focus along and
/// returns it, so the search stays open for it.
void closeHeaderSearchWhenLeft(FocusNode field, FrostPageHeaderSearchController header) {
  if (field.hasFocus || !header.expanded) return;
  if (WidgetsBinding.instance.lifecycleState case null || AppLifecycleState.resumed) header.collapse();
}
