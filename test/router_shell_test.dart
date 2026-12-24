import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/refresh/app_refresh.dart';
import 'package:freepiv/app/router/app_navigation.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/downloads/presentation/downloads_page.dart';
import 'package:freepiv/features/fanbox/browse_page.dart';
import 'package:freepiv/features/home/presentation/home_page.dart';
import 'package:freepiv/features/illust/presentation/illust_detail_page.dart';
import 'package:freepiv/features/settings/presentation/settings_page.dart';
import 'package:freepiv/features/user_detail/logic/user_detail_logic.dart';
import 'package:freepiv/features/user_detail/presentation/user_detail_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/ui/compositions/avatar_flight.dart';
import 'package:freepiv/ui/compositions/composer_bar.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

/// The app itself, with its router, shell wiring and sample data.
Future<void> _mount(WidgetTester tester, {String at = '/', Size size = const Size(1147, 717), bool expanded = false}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: SampleSettingsStore({...sampleSettings, 'sidebarExpanded': expanded}));
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  AppRouter.router.go(at);
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(320, 480)),
      overrides: sampleOverrides,
    ),
  );
  await _frames(tester);
}

/// Sample pages keep placeholders ticking, so time is advanced in steps.
Future<void> _frames(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _go(WidgetTester tester, String location) async {
  AppRouter.router.go(location);
  await _frames(tester);
}

Future<void> _push(WidgetTester tester, String location) async {
  AppRouter.router.push(location);
  await _frames(tester);
}

FrostShell _shell(WidgetTester tester) => tester.widget<FrostShell>(find.byType(FrostShell));

/// A phone: the bottom bar layout.
const _phone = Size(390, 844);

/// A narrow window under the bottom bar, where a secondary page needs its own
/// way back.
const _narrow = Size(395, 793);

/// The route of a secondary destination's root page.
ModalRoute<Object?> _secondaryRoute(WidgetTester tester, AppRoute route) {
  final page = switch (route) {
    AppRoute.downloads => DownloadsPage,
    AppRoute.fanbox => FanboxBrowsePage,
    _ => SettingsPage,
  };
  return ModalRoute.of(tester.element(find.byType(page, skipOffstage: false)))!;
}

/// Whether a page header paints [title]; the sidebar layout keeps a root
/// page's title for screen readers only, fully transparent.
bool _headerTitleShown(WidgetTester tester, String title) {
  final texts = find.descendant(of: find.byType(FrostPageHeader), matching: find.text(title));
  return texts.evaluate().any(
    (element) => find
        .ancestor(of: find.byElementPredicate((e) => e == element), matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity == 0))
        .evaluate()
        .isEmpty,
  );
}

/// Whether [title] is painted in the top row, outside any page header; that is where the
/// shell's title row draws the visible page's title.
bool _titleRowShown(WidgetTester tester, String title) {
  return find.text(title).evaluate().any((element) {
    var painted = true;
    var inHeader = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Opacity && widget.opacity == 0) painted = false;
      if (widget is FrostPageHeader) inHeader = true;
      return painted;
    });
    return painted && !inHeader && tester.getTopLeft(find.byElementPredicate((e) => e == element)).dy < 48;
  });
}

/// Chooses a secondary destination where the layout shows it: among the
/// sidebar's destinations, or in the shell's secondary group with the bottom
/// bar.
void _chooseSecondary(WidgetTester tester, AppRoute route) {
  final shell = _shell(tester);
  final index = appSecondaryRoutes.indexOf(route);
  if (shell.secondary case final secondary?) {
    secondary.onSelected(index);
  } else {
    shell.onDestinationSelected(appRouteDestinations.length + index);
  }
}

Future<void> _selectSecondary(WidgetTester tester, AppRoute route) async {
  _chooseSecondary(tester, route);
  await _frames(tester);
}

/// The sidebar's index of a secondary destination.
int _sidebarIndex(AppRoute route) => appRouteDestinations.length + appSecondaryRoutes.indexOf(route);

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await _frames(tester);
}

void main() {
  testWidgets('back to the first page from deep inside animates only the page on top', (tester) async {
    await _mount(tester, size: _phone);
    var firstDone = false;
    unawaited(AppRouter.router.push<void>(AppLocations.illust(sampleIllusts(count: 1).single.id)).then((_) => firstDone = true));
    await _frames(tester);
    await _push(tester, AppLocations.user(2000));
    expect(AppRouter.rightNavigatorDepth, 2);

    _shell(tester).backToFirst!.onPressed();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(UserDetailPage, skipOffstage: false), findsOneWidget, reason: 'the page on top leaves with its animation');
    expect(find.byType(IllustDetailPage, skipOffstage: false), findsNothing, reason: 'the pages under it go at once');

    await _frames(tester);
    expect(find.byType(UserDetailPage, skipOffstage: false), findsNothing);
    expect(AppRouter.rightNavigatorDepth, 0);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    expect(firstDone, isTrue, reason: 'whoever opened a page hears it has closed');
  });

  testWidgets('the sidebar lists every destination; the bottom bar keeps FANBOX and settings in the secondary group', (tester) async {
    await _mount(tester);
    final shell = _shell(tester);
    expect(shell.destinations.map((destination) => destination.label), ['Home', 'Newest', 'Me', 'FANBOX', 'Settings']);
    expect(shell.secondary, isNull);
    expect(appSecondaryRoutes, [AppRoute.fanbox, AppRoute.settings]);
    expect(shell.atDestinationRoot, isTrue);
    expect(shell.canGoBack, isFalse);
    expect(shell.backToFirst, isNotNull);
    expect(shell.brand, isNotNull);

    tester.view.physicalSize = _phone;
    await _frames(tester);
    expect(_shell(tester).destinations.map((destination) => destination.label), ['Home', 'Newest', 'Me']);
    expect(_shell(tester).secondary!.destinations.map((destination) => destination.label), ['FANBOX', 'Settings']);
  });

  test('a sidebar index names its route, so a reselection past the primary destinations names FANBOX or settings', () {
    expect([for (var index = 0; index < 5; index++) appShellRouteAt(index)], [AppRoute.home, AppRoute.newest, AppRoute.me, AppRoute.fanbox, AppRoute.settings]);
    expect(_sidebarIndex(AppRoute.settings), 4);
  });

  testWidgets('a page any destination opens keeps the destination it was opened from highlighted', (tester) async {
    await _mount(tester, size: _phone);
    for (final (destination, index) in [(AppRoute.newest, 1), (AppRoute.me, 2), (AppRoute.home, 0)]) {
      await _go(tester, destination.path);
      expect(_shell(tester).selectedIndex, index, reason: destination.path);
      await _selectSecondary(tester, AppRoute.settings);
      expect(AppRouter.currentUri.path, AppRoute.settings.path);
      expect(_shell(tester).secondary!.selectedIndex, appSecondaryRoutes.indexOf(AppRoute.settings));
      expect(_shell(tester).selectedIndex, index, reason: 'the bottom bar keeps the opener of settings from ${destination.path} lit');
      await _push(tester, AppRoute.about.path);
      expect(_shell(tester).selectedIndex, index, reason: 'two pages up from ${destination.path}');
    }
    await _go(tester, AppRoute.meFollowing.path);
    expect(_shell(tester).selectedIndex, 2, reason: 'a page of Me highlights Me');
    await _go(tester, AppRoute.meMypixiv.path);
    expect(_shell(tester).selectedIndex, 2, reason: 'My pixiv belongs to Me');
  });

  testWidgets('in the sidebar a secondary page selects its own destination, and the opener takes the highlight back', (tester) async {
    await _mount(tester);
    await _selectSecondary(tester, AppRoute.settings);
    expect(_shell(tester).selectedIndex, _sidebarIndex(AppRoute.settings));
    await _push(tester, AppLocations.fanboxPost('1001'));
    expect(_shell(tester).selectedIndex, _sidebarIndex(AppRoute.fanbox), reason: 'a FANBOX page belongs to FANBOX');
    await _escape(tester);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
    _shell(tester).onDestinationSelected(0);
    await _frames(tester);
    expect(_shell(tester).selectedIndex, 0);
  });

  testWidgets('with the bottom bar a FANBOX page selects FANBOX and keeps its opener, and the opener takes the highlight back', (tester) async {
    await _mount(tester, size: _phone);
    await _push(tester, AppLocations.fanboxPost('1001'));
    expect(_shell(tester).secondary!.selectedIndex, appSecondaryRoutes.indexOf(AppRoute.fanbox));
    expect(_shell(tester).selectedIndex, 0, reason: 'the bottom bar keeps Home, which opened it');
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    expect(_shell(tester).selectedIndex, 0);
    expect(_shell(tester).secondary!.selectedIndex, isNull);
  });

  for (final (name, size) in [('sidebar', const Size(1147, 717)), ('bottom bar', _phone)]) {
    testWidgets('My pixiv opens from Me and Back returns to Me with the $name layout', (tester) async {
      await _mount(tester, size: size, at: AppRoute.me.path);
      await _push(tester, AppRoute.meMypixiv.path);
      expect(AppRouter.currentUri.path, AppRoute.meMypixiv.path);
      expect(_shell(tester).selectedIndex, 2);
      await _escape(tester);
      expect(AppRouter.currentUri.path, AppRoute.me.path);
    });
  }

  testWidgets('in the sidebar layout a secondary destination switches in with no motion', (tester) async {
    await _mount(tester);
    for (final route in appSecondaryRoutes) {
      await _go(tester, AppRoute.home.path);
      _chooseSecondary(tester, route);
      await tester.pump();
      await tester.pump();
      expect(AppRouter.currentUri.path, route.path);
      final top = _secondaryRoute(tester, route);
      expect(top.animation!.status, AnimationStatus.completed, reason: '${route.path} covers Home from its first frame');
      expect(find.byType(HomePage), findsNothing, reason: 'Home is no longer painted under ${route.path}');
      await _frames(tester);
    }
  });

  testWidgets('with the bottom bar a secondary destination is pushed as a detail page', (tester) async {
    await _mount(tester, size: _phone);
    _shell(tester).secondary!.onSelected(appSecondaryRoutes.indexOf(AppRoute.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final top = _secondaryRoute(tester, AppRoute.settings);
    expect(top.animation!.status, AnimationStatus.forward, reason: 'settings moves in');
    await _frames(tester);
    expect(top.animation!.status, AnimationStatus.completed);
    expect(_shell(tester).selectedIndex, 0, reason: 'the bottom bar keeps Home lit under settings');
  });

  testWidgets('the title row names every page in the sidebar layout; under the bottom bar only pushed pages paint their title', (tester) async {
    await _mount(tester);
    final roots = {AppRoute.home.path: 'Home', AppRoute.newest.path: 'Newest', AppRoute.me.path: 'Me'};
    for (final MapEntry(key: path, value: title) in roots.entries) {
      await _go(tester, path);
      expect(_headerTitleShown(tester, title), isFalse, reason: '$path in the sidebar layout');
      expect(_titleRowShown(tester, title), isTrue, reason: '$path in the title row');
    }
    for (final (route, title) in [(AppRoute.settings, 'Settings')]) {
      await _go(tester, AppRoute.home.path);
      await _selectSecondary(tester, route);
      expect(_headerTitleShown(tester, title), isFalse, reason: '${route.path} in the sidebar layout');
      await _push(tester, AppRoute.about.path);
      expect(_headerTitleShown(tester, 'About'), isFalse, reason: 'a pushed page hands its title to the title row');
      expect(_titleRowShown(tester, 'About'), isTrue, reason: 'the title row shows the pushed page title');
    }

    tester.view.physicalSize = _phone;
    await _go(tester, AppRoute.me.path);
    expect(_headerTitleShown(tester, 'Me'), isFalse, reason: 'the bottom bar names Me');
    await _push(tester, AppRoute.about.path);
    expect(_headerTitleShown(tester, 'About'), isTrue, reason: 'a pushed page has its title beside Back');
    await _go(tester, AppRoute.home.path);
    await _selectSecondary(tester, AppRoute.settings);
    expect(_headerTitleShown(tester, 'Settings'), isTrue, reason: 'a secondary destination pushed under the bottom bar has its title beside Back');
  });

  for (final (label, size, sidebar) in [('sidebar', const Size(1147, 717), true), ('bottom bar', _phone, false)]) {
    testWidgets('$label: a user page names its author once the identity has gone; the avatar flies only into a painted header', (tester) async {
      await _mount(tester, size: size);
      await _push(tester, AppLocations.user(3000));
      final name = tester.widget<AppFlightChrome>(find.byType(AppFlightChrome)).name!;
      final outer = tester.state<NestedScrollViewState>(find.byType(NestedScrollView)).outerController;
      final flight = AppAvatarFlight.of(tester.element(find.byType(NestedScrollView)));
      final phases = <AppAvatarFlightPhase>{};
      flight.phase.addListener(() => phases.add(flight.phase.value));
      for (var offset = 0.0; offset <= outer.position.maxScrollExtent; offset += 8) {
        outer.jumpTo(offset);
        await tester.pump();
      }
      outer.jumpTo(outer.position.maxScrollExtent);
      await _frames(tester);
      expect(tester.takeException(), isNull, reason: 'the title row builds the title outside the page');
      expect(flight.phase.value, AppAvatarFlightPhase.header);
      if (sidebar) {
        expect(phases, isNot(contains(AppAvatarFlightPhase.flying)), reason: 'the header paints no title to land in');
        expect(_titleRowShown(tester, name), isTrue);
      } else {
        expect(phases, contains(AppAvatarFlightPhase.flying), reason: 'a pushed page paints its title beside Back');
        expect(_headerTitleShown(tester, name), isTrue);
      }
    });
  }

  testWidgets('Downloads is a pushed page with Back, outside the destinations, reached by the one entry', (tester) async {
    await _mount(tester);
    expect(_shell(tester).destinations.map((destination) => destination.label), isNot(contains('Downloads')));
    expect(_shell(tester).taskEntry!.visible, isTrue);
    await _push(tester, AppRoute.downloads.path);
    expect(AppRouter.currentUri.path, AppRoute.downloads.path);
    expect(_shell(tester).selectedIndex, 0, reason: 'Downloads keeps its opener');
    expect(_shell(tester).canGoBack, isTrue);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
  });

  testWidgets('choosing the secondary page already on top opens nothing', (tester) async {
    await _mount(tester);
    await _selectSecondary(tester, AppRoute.settings);
    expect(AppRouter.rightNavigatorDepth, 1);
    await _selectSecondary(tester, AppRoute.settings);
    expect(AppRouter.rightNavigatorDepth, 1, reason: 'no second settings page');
    await _push(tester, AppRoute.about.path);
    await _selectSecondary(tester, AppRoute.settings);
    expect(AppRouter.rightNavigatorDepth, 1, reason: 'settings below the top page does not count: it replaces both');
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
  });

  testWidgets('a sidebar choice of a secondary destination is a switch: Back works as after a primary switch and the stack does not grow', (tester) async {
    await _mount(tester);
    // A primary switch: a destination root, nothing to go back to.
    _shell(tester).onDestinationSelected(1);
    await _frames(tester);
    expect(_shell(tester).canGoBack, isFalse);

    await _push(tester, AppRoute.ranking.path);
    for (final route in [...appSecondaryRoutes, ...appSecondaryRoutes]) {
      await _selectSecondary(tester, route);
      expect(AppRouter.currentUri.path, route.path);
      expect(AppRouter.rightNavigatorDepth, 1, reason: '${route.path} replaces the pages above the destination root');
      expect(_shell(tester).atDestinationRoot, isTrue, reason: '${route.path} is a destination root');
      expect(_shell(tester).canGoBack, isFalse, reason: 'no Back to the page it was chosen from');
      await _escape(tester);
      expect(AppRouter.currentUri.path, route.path, reason: 'Escape does nothing at a destination root');
    }

    // Pages opened from a switched destination go back to it, and it stays a root.
    await _push(tester, AppRoute.about.path);
    expect(_shell(tester).canGoBack, isTrue);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
    expect(_shell(tester).canGoBack, isFalse);

    // The same page opened from a row of Me is pushed and keeps Back.
    _shell(tester).onDestinationSelected(2);
    await _frames(tester);
    await _push(tester, AppRoute.settings.path);
    expect(_shell(tester).canGoBack, isTrue);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.me.path);
  });

  group('a secondary destination chosen in the sidebar, then narrowed to the bottom bar', () {
    Future<void> resize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      await _frames(tester);
    }

    Future<void> tapSidebar(WidgetTester tester, AppRoute route) async {
      final label = appRouteNavigationLabel(t, route);
      await tester.tap(find.byWidgetPredicate((widget) => widget is FrostNavItem && widget.label == label).hitTestable().first);
      await _frames(tester);
    }

    Finder back(WidgetTester tester) => find.byType(FrostCompactBackButton).hitTestable();

    for (final route in appSecondaryRoutes) {
      testWidgets('${route.path} gets Back, and Back, Escape and widening unwind predictably', (tester) async {
        await _mount(tester);
        await tapSidebar(tester, route);
        expect(AppRouter.currentUri.path, route.path);
        expect(_shell(tester).canGoBack, isFalse, reason: 'beside the sidebar it is a destination root');

        // Narrow and wide again, more than once: the page stays and the root rule follows the layout.
        for (final size in [_narrow, const Size(1147, 717), _narrow]) {
          await resize(tester, size);
          expect(AppRouter.currentUri.path, route.path);
          expect(_shell(tester).canGoBack, size == _narrow, reason: 'at ${size.width} wide');
        }
        expect(back(tester), findsOneWidget, reason: 'the page has a way out');
        await tester.tap(back(tester));
        await _frames(tester);
        expect(AppRouter.currentUri.path, AppRoute.home.path);

        await resize(tester, const Size(1147, 717));
        await tapSidebar(tester, route);
        await resize(tester, _narrow);
        await _escape(tester);
        expect(AppRouter.currentUri.path, AppRoute.home.path, reason: 'Escape leaves it too');
        expect(_shell(tester).selectedIndex, 0);
      });
    }
  });

  testWidgets('an author\'s location opens the section it names, bookmarks included', (tester) async {
    await _mount(tester);
    for (final (tab, kind) in [
      (AppUserTab.novel, UserContentTabKind.novel),
      (AppUserTab.bookmarks, UserContentTabKind.bookmarks),
      (AppUserTab.illust, UserContentTabKind.illust),
    ]) {
      await _push(tester, AppLocations.user(sampleAccount.user.id, tab: tab));
      expect(tester.widget<UserDetailContent>(find.byType(UserDetailContent)).initialTab, kind);
      await _escape(tester);
    }
  });

  group('names and scopes', () {
    testWidgets('Newest is one name in the navigation and on its page', (tester) async {
      await _mount(tester);
      final index = appRouteDestinations.indexWhere((destination) => destination.route == AppRoute.newest);
      expect(_shell(tester).destinations[index].label, t.navigation.newest);
      await tester.tap(find.byWidgetPredicate((widget) => widget is FrostNavItem && widget.label == t.navigation.newest).hitTestable().first);
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.newest.path);
      expect(find.descendant(of: find.byType(FrostPageHeader), matching: find.text(t.navigation.newest)), findsWidgets);
    });

    testWidgets('FANBOX in the navigation does not wear the bookmark heart', (tester) async {
      await _mount(tester);
      final fanbox = _shell(tester).destinations[_sidebarIndex(AppRoute.fanbox)];
      expect(fanbox.label, t.fanbox.title);
      expect(fanbox.icon, isNot(PivIcons.heart));
      expect(fanbox.icon, isNot(PivIcons.heartFilled));
    });

    testWidgets('the Pixiv search shows its whole placeholder in a desktop window', (tester) async {
      await _mount(tester);
      expect(_clipped(tester, find.text(t.appSearch.placeholder)), isFalse);
    });

    for (final size in [_narrow, const Size(305, 793)]) {
      testWidgets('FANBOX at ${size.width.toInt()} wide gives its row to its name and section, and Search opens its field over the row', (tester) async {
        await _mount(tester, size: size);
        await _push(tester, AppRoute.fanbox.path);
        final header = find.descendant(of: find.byType(FanboxBrowsePage), matching: find.byType(FrostPageHeader));
        expect(find.descendant(of: header, matching: find.textContaining('${t.fanbox.title} · ')), findsOneWidget);
        expect(find.byType(FrostSearchInput), findsNothing, reason: 'no field shares the row with the title');
        // Search sits in the row, or under More where the whole title needs the room.
        final inRow = find.descendant(of: header, matching: find.bySemanticsLabel(t.fanboxPage.searchPlaceholder)).hitTestable();
        if (inRow.evaluate().isEmpty) {
          await tester.tap(
            find.descendant(of: header, matching: find.bySemanticsLabel(RegExp(FrostScope.labelsOf(tester.element(header)).more))).hitTestable().first,
          );
          await _frames(tester);
          await tester.tap(find.text(t.fanboxPage.searchPlaceholder).hitTestable().last);
        } else {
          await tester.tap(inRow.first);
        }
        await _frames(tester);
        final input = find.byType(FrostSearchInput);
        expect(input, findsOneWidget);
        expect(tester.widget<EditableText>(find.descendant(of: input, matching: find.byType(EditableText))).focusNode.hasFocus, isTrue);
        expect(find.text(FrostScope.labelsOf(tester.element(input)).cancel), findsOneWidget, reason: 'the field covers the row');
        await tester.enterText(find.descendant(of: input, matching: find.byType(EditableText)), 'harbour');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await _frames(tester);
        expect(find.byType(FrostSearchInput), findsNothing, reason: 'the row comes back once searched');
        expect(find.descendant(of: find.byType(FrostPageHeader), matching: find.textContaining('harbour')), findsOneWidget);
        expectNoLayoutErrors(tester);
      });
    }

    testWidgets('FANBOX beside the sidebar keeps its search field in the row', (tester) async {
      await _mount(tester);
      await _push(tester, AppRoute.fanbox.path);
      expect(find.descendant(of: find.byType(FanboxBrowsePage), matching: find.byType(FrostSearchInput)), findsOneWidget);
    });

    for (final (route, local) in [(AppRoute.pixivision, () => t.pixivision.searchHint), (AppRoute.fanbox, () => t.fanboxPage.searchPlaceholder)]) {
      testWidgets('on ${route.path} the Pixiv search and the page\'s own search name different scopes', (tester) async {
        await _mount(tester);
        await _push(tester, route.path);
        final global = tester.widget<FrostCaptionSearch>(find.byType(FrostCaptionSearch)).placeholder;
        final inputs = tester.widgetList<FrostSearchInput>(find.byType(FrostSearchInput)).map((input) => input.placeholder).toList();
        expect(global, t.appSearch.placeholder);
        expect(inputs, contains(local()));
        expect(local(), isNot(global));
        expect(global, contains('Pixiv'));
        expect(local(), contains(route == AppRoute.fanbox ? 'FANBOX' : 'pixivision'));
      });
    }
  });

  group('leaving pages with unsaved work', () {
    Finder field(int index) => find.descendant(of: find.byType(FrostTextField).at(index), matching: find.byType(EditableText));
    String name(WidgetTester tester) => tester.widget<EditableText>(field(0)).controller.text;

    Future<void> tapNav(WidgetTester tester, String label) async {
      await tester.tap(find.byWidgetPredicate((widget) => widget is FrostNavItem && widget.label == label).hitTestable().first);
      await _frames(tester);
    }

    Future<void> openProfile(WidgetTester tester) async {
      await tapNav(tester, t.navigation.me);
      await tester.tap(find.text(t.me.editProfile).hitTestable());
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.meProfileEdit.path);
    }

    Future<void> edit(WidgetTester tester, String text) async {
      await tester.enterText(field(0), text);
      await _frames(tester);
    }

    Finder navItem(String label) => find.byWidgetPredicate((widget) => widget is FrostNavItem && widget.label == label).hitTestable().first;

    Future<void> chooseByEnter(WidgetTester tester, String label) async {
      Focus.of(tester.element(find.descendant(of: navItem(label), matching: find.byType(FrostIcon)).first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _frames(tester);
    }

    Finder question() => find.text(t.profileEdit.discardTitle);
    Finder draftQuestion() => find.text(t.illust.comments.discardDraftTitle);
    int indexOf(AppRoute route) => appRouteDestinations.indexWhere((destination) => destination.route == route);

    for (final (input, choose) in [
      (
        'a mouse click',
        (WidgetTester tester, String label) async {
          await tester.tap(navItem(label), kind: PointerDeviceKind.mouse);
          await _frames(tester);
        },
      ),
      ('a touch', tapNav),
      ('Enter', chooseByEnter),
    ]) {
      testWidgets('a destination chosen by $input asks before it leaves an edited profile: keeping changes nothing, discarding leaves for good', (
        tester,
      ) async {
        await _mount(tester);
        await openProfile(tester);
        final original = name(tester);
        await edit(tester, 'Edited name');
        final editor = tester.state(field(0));

        await choose(tester, t.navigation.home);
        expect(question(), findsOneWidget);
        expect(AppRouter.currentUri.path, AppRoute.meProfileEdit.path);
        // Another choice meanwhile asks nothing more and goes nowhere.
        tester.widgetList<FrostNavItem>(find.byType(FrostNavItem)).firstWhere((item) => item.label == t.navigation.newest).onPressed!();
        await _frames(tester);
        expect(question(), findsOneWidget);
        await tester.tap(find.text(t.profileEdit.keepEditing));
        await _frames(tester);
        expect(question(), findsNothing);
        expect(AppRouter.currentUri.path, AppRoute.meProfileEdit.path);
        expect(tester.state(field(0)), same(editor));
        expect(name(tester), 'Edited name');
        expect(_shell(tester).selectedIndex, indexOf(AppRoute.me));

        await choose(tester, t.navigation.home);
        await tester.tap(find.text(t.profileEdit.discard));
        await _frames(tester);
        expect(question(), findsNothing, reason: 'asked once');
        expect(AppRouter.currentUri.path, AppRoute.home.path);
        expect(AppRouter.rightNavigatorDepth, 0);
        await openProfile(tester);
        expect(name(tester), original, reason: 'discarded edits do not come back');
      });
    }

    for (final expanded in [false, true]) {
      testWidgets('a typed comment is asked about before Newest and Settings, ${expanded ? 'in the expanded sidebar' : 'on the rail'}', (tester) async {
        final comments = AppLocations.illustComments(sampleIllusts().first.id);
        final input = find.descendant(of: find.byType(AppComposerBar), matching: find.byType(EditableText));
        String typed() => tester.widget<EditableText>(input).controller.text;
        await _mount(tester, expanded: expanded);
        for (final (label, route) in [(t.navigation.newest, AppRoute.newest), (t.navigation.settings, AppRoute.settings)]) {
          await _push(tester, comments);
          expect(typed(), isEmpty, reason: 'a discarded comment does not come back');
          await tester.enterText(input, 'Half written');
          await _frames(tester);
          final selected = _shell(tester).selectedIndex;

          await tapNav(tester, label);
          expect(draftQuestion(), findsOneWidget);
          await tester.tap(find.text(t.illust.comments.continueEditing));
          await _frames(tester);
          expect(AppRouter.currentUri.path, comments);
          expect(typed(), 'Half written');
          expect(_shell(tester).selectedIndex, selected);

          await chooseByEnter(tester, label);
          await tester.tap(find.text(t.illust.comments.discardDraft));
          await _frames(tester);
          expect(AppRouter.currentUri.path, route.path);
          expect(find.byType(AppComposerBar), findsNothing);
        }
        await _push(tester, comments);
        expect(typed(), isEmpty);
      });
    }

    testWidgets('a destination leaves a clean editor within the same press', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      await tester.tap(navItem(t.navigation.home));
      expect(AppRouter.currentUri.path, AppRoute.home.path, reason: 'before any frame');
      await _frames(tester);
      expect(question(), findsNothing);
    });

    testWidgets('in a narrow window Back asks about an edited profile and closes a clean one at once', (tester) async {
      await _mount(tester, size: _narrow);
      await _go(tester, AppRoute.me.path);
      await _push(tester, AppRoute.meProfileEdit.path);
      await edit(tester, 'Edited name');
      await tester.binding.handlePopRoute();
      await _frames(tester);
      expect(question(), findsOneWidget);
      await tester.tap(find.text(t.profileEdit.keepEditing));
      await _frames(tester);
      expect(name(tester), 'Edited name');
      await tester.binding.handlePopRoute();
      await _frames(tester);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.me.path);

      await _push(tester, AppRoute.meProfileEdit.path);
      await tester.binding.handlePopRoute();
      await _frames(tester);
      expect(question(), findsNothing);
      expect(AppRouter.currentUri.path, AppRoute.me.path);
    });

    testWidgets('a page opened while the question waits drops the choice and keeps the edits under it', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      await edit(tester, 'Edited name');
      await tapNav(tester, t.navigation.home);
      await _push(tester, AppRoute.meFollowing.path);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.meFollowing.path, reason: 'the user is somewhere else by now');
      AppRouter.popRightNavigator();
      await _frames(tester);
      expect(name(tester), 'Edited name');

      // The consent went with the choice: the next one asks again, and a
      // removal nobody was asked about keeps the edits.
      await tapNav(tester, t.navigation.newest);
      expect(question(), findsOneWidget);
      await tester.tap(find.text(t.profileEdit.keepEditing));
      await _frames(tester);
      await _go(tester, AppRoute.home.path);
      await openProfile(tester);
      expect(name(tester), 'Edited name');
    });

    testWidgets('a page that replaces the editor at the same depth while the question waits stays, and the edits are kept', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      await edit(tester, 'Edited name');
      await tapNav(tester, t.navigation.home);
      AppRouter.router.pushReplacement(AppRoute.meFollowing.path);
      await _frames(tester);
      expect(AppRouter.rightNavigatorDepth, 1);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.meFollowing.path);

      // Nothing is stuck: the page left has nothing to lose now.
      await tapNav(tester, t.navigation.newest);
      expect(AppRouter.currentUri.path, AppRoute.newest.path);
      await openProfile(tester);
      expect(name(tester), 'Edited name');
    });

    testWidgets('an account change while the question waits leaves the new account free to choose', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      await edit(tester, 'Edited name');
      await tapNav(tester, t.navigation.home);
      expect(question(), findsOneWidget);
      pixivAccountNotifier.value = sampleAccount.copyWith(user: sampleAccount.user.copyWith(id: '2000'));
      await _frames(tester);
      expect(question(), findsNothing);
      await openProfile(tester);
      await edit(tester, 'Another name');
      await tapNav(tester, t.navigation.home);
      expect(question(), findsOneWidget);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.home.path);
    });

    testWidgets('a removal nobody was asked about keeps the edits; opening the editor again brings them back until they are discarded', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      final original = name(tester);
      await edit(tester, 'Edited name');

      await _go(tester, AppRoute.home.path);
      expect(AppRouter.currentUri.path, AppRoute.home.path);
      await openProfile(tester);
      expect(name(tester), 'Edited name', reason: 'the draft came back');

      // Ordinary Back asks: keeping edits stays, discarding leaves and forgets them.
      await _escape(tester);
      expect(find.text(t.profileEdit.discardTitle), findsOneWidget);
      await tester.tap(find.text(t.profileEdit.keepEditing));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.meProfileEdit.path);
      await _escape(tester);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.me.path);
      await tester.tap(find.text(t.me.editProfile).hitTestable());
      await _frames(tester);
      expect(name(tester), original);
    });

    testWidgets('back to the first page asks first: cancel keeps the editor, confirm leaves once', (tester) async {
      await _mount(tester, size: _narrow);
      await tester.tap(find.text(t.navigation.me).hitTestable().last);
      await _frames(tester);
      await _push(tester, AppRoute.meFollowing.path);
      await _push(tester, AppRoute.meProfileEdit.path);
      final original = name(tester);
      await edit(tester, 'Edited name');
      final backToFirst = find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.navigation.backToFirst).hitTestable();

      await tester.tap(backToFirst);
      await _frames(tester);
      expect(find.text(t.profileEdit.discardTitle), findsOneWidget);
      await tester.tap(find.text(t.profileEdit.keepEditing));
      await _frames(tester);
      expect(AppRouter.currentUri.path, AppRoute.meProfileEdit.path);
      expect(AppRouter.rightNavigatorDepth, 2);
      expect(name(tester), 'Edited name');
      expect(_shell(tester).selectedIndex, appRouteDestinations.indexWhere((destination) => destination.route == AppRoute.me));

      await tester.tap(backToFirst);
      await _frames(tester);
      await tester.tap(find.text(t.profileEdit.discard));
      await _frames(tester);
      expect(find.text(t.profileEdit.discardTitle), findsNothing, reason: 'asked once');
      expect(AppRouter.currentUri.path, AppRoute.me.path);
      expect(AppRouter.rightNavigatorDepth, 0);
      await _push(tester, AppRoute.meProfileEdit.path);
      expect(name(tester), original, reason: 'discarded edits do not come back');
    });

    testWidgets('a clean editor goes back to the first page without a question', (tester) async {
      await _mount(tester, size: _narrow);
      await _push(tester, AppRoute.meFollowing.path);
      await _push(tester, AppRoute.meProfileEdit.path);
      await tester.tap(find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.navigation.backToFirst).hitTestable());
      await _frames(tester);
      expect(find.text(t.profileEdit.discardTitle), findsNothing);
      expect(AppRouter.rightNavigatorDepth, 0);
    });

    testWidgets('a draft stays with its account', (tester) async {
      await _mount(tester);
      await openProfile(tester);
      final original = name(tester);
      await edit(tester, 'Edited name');
      await _go(tester, AppRoute.home.path);

      pixivAccountNotifier.value = sampleAccount.copyWith(user: sampleAccount.user.copyWith(id: '2000'));
      await _frames(tester);
      await _go(tester, AppRoute.me.path);
      await _push(tester, AppRoute.meProfileEdit.path);
      expect(name(tester), original, reason: 'another account never sees it');
    });
  });

  testWidgets('secondary navigation preserves the source page and its state', (tester) async {
    await _mount(tester);
    final home = find.byType(HomePage);
    final homeElement = tester.element(home);
    // The page's own vertical scroll, not a row inside it.
    ScrollableState pageScroll() => tester
        .stateList<ScrollableState>(find.descendant(of: home, matching: find.byType(Scrollable)))
        .where((state) => state.position.axis == Axis.vertical && state.position.maxScrollExtent > 300)
        .first;
    final scroll = pageScroll();
    scroll.position.jumpTo(300);
    await tester.pump();

    await _selectSecondary(tester, AppRoute.settings);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
    _shell(tester).onDestinationSelected(0);
    await _frames(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    expect(tester.element(home), same(homeElement), reason: 'the home page was kept, not rebuilt');
    expect(pageScroll(), same(scroll));
    expect(scroll.position.pixels, 300);
  });

  testWidgets('back goes one page at a time, and from a deep link to the page it belongs to', (tester) async {
    await _mount(tester);
    await _push(tester, AppRoute.settings.path);
    await _push(tester, AppRoute.about.path);
    expect(AppRouter.rightNavigatorDepth, 2);
    expect(_shell(tester).routeDepth, 2);

    AppRouter.popRightNavigator();
    await _frames(tester);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
    expect(_shell(tester).routeDepth, 1);
    AppRouter.popRightNavigator();
    await _frames(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    expect(_shell(tester).atDestinationRoot, isTrue);
    AppRouter.popRightNavigator();
    await _frames(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path, reason: 'nothing below a destination root');

    await _go(tester, AppRoute.meFollowing.path);
    expect(AppRouter.rightNavigatorDepth, 0);
    expect(_shell(tester).canGoBack, isTrue);
    AppRouter.popRightNavigator();
    await _frames(tester);
    expect(AppRouter.currentUri.path, AppRoute.me.path);
  });

  testWidgets('Escape goes back one page at a time and does nothing at a destination root', (tester) async {
    await _mount(tester);
    await _push(tester, AppRoute.settings.path);
    await _push(tester, AppRoute.about.path);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    await _escape(tester);
    expect(AppRouter.currentUri.path, AppRoute.home.path);
    expect(_shell(tester).atDestinationRoot, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Escape leaves a focused field before it leaves the page', (tester) async {
    await _mount(tester);
    await _push(tester, AppRoute.settings.path);
    final focus = FocusNode();
    final controller = TextEditingController();
    addTearDown(focus.dispose);
    addTearDown(controller.dispose);
    final overlay = OverlayEntry(
      builder: (_) => Center(
        child: SizedBox(
          width: 200,
          child: FrostTextField(controller: controller, focusNode: focus),
        ),
      ),
    );
    AppRouter.rightNavigatorKey.currentState!.overlay!.insert(overlay);
    addTearDown(overlay.remove);
    await tester.pump();
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    expect(AppRouter.currentUri.path, AppRoute.settings.path);
  });

  testWidgets('F5 refreshes the visible page only', (tester) async {
    await _mount(tester);
    final refreshed = <String>[];
    final scope = OverlayEntry(
      builder: (_) => Align(
        alignment: Alignment.bottomCenter,
        child: AppRefreshScope(
          onRefresh: () async {
            refreshed.add('top');
            return true;
          },
          child: const Text('scope'),
        ),
      ),
    );
    AppRouter.rightNavigatorKey.currentState!.overlay!.insert(scope);
    addTearDown(scope.remove);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f5);
    await tester.pump();
    expect(refreshed, ['top']);
  });
}

/// Whether the one line of text under [finder] is cut short of its width.
bool _clipped(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first);
  return paragraph.getMaxIntrinsicWidth(double.infinity) > paragraph.size.width + 0.5;
}
