// app-owned: novel reader
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:freepiv/ui/custom/reader/reader_typesetting.dart';
import 'package:frost_ui/frost_ui.dart';

/// The reading surface: [paper] under [child], with the system's status icons
/// over it in the light or the dark look that reads on that paper. A null
/// paper is the app's own surface and look.
///
/// What is read takes its colours from the paper. The app's own components
/// take the light or the dark look that suits it inside a [ReaderPaperLook].
class ReaderPaper extends StatelessWidget {
  const ReaderPaper({required this.paper, required this.child, super.key});

  final ReaderPalette? paper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = FrostThemeTokens.of(context);
    final app = frostSystemOverlayStyle(tokens);
    final brightness = switch (paper?.background.computeLuminance()) {
      null => tokens.brightness,
      > .5 => Brightness.light,
      _ => Brightness.dark,
    };
    final icons = brightness == Brightness.light ? Brightness.dark : Brightness.light;
    final style = paper == null ? app : app.copyWith(statusBarBrightness: brightness, statusBarIconBrightness: icons, systemNavigationBarIconBrightness: icons);
    return _PaperScope(
      brightness: brightness,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: style,
        child: DecoratedBox(decoration: BoxDecoration(color: paper?.background), child: child),
      ),
    );
  }
}

/// The app's components in [child] in the look that reads on the [ReaderPaper]
/// they lie on. What they open, such as a menu or a sheet, keeps the app's own.
class ReaderPaperLook extends StatelessWidget {
  const ReaderPaperLook({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => FrostBrightnessScope(brightness: _PaperScope.of(context), child: child);
}

/// The app's own look for the system's icons, for a bar of the app that lies
/// over a [ReaderPaper].
class ReaderAppSystemIcons extends StatelessWidget {
  const ReaderAppSystemIcons({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(value: frostSystemOverlayStyle(FrostThemeTokens.of(context)), child: child);
}

class _PaperScope extends InheritedWidget {
  const _PaperScope({required this.brightness, required super.child});

  final Brightness brightness;

  static Brightness of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_PaperScope>()!.brightness;

  @override
  bool updateShouldNotify(_PaperScope oldWidget) => brightness != oldWidget.brightness;
}
