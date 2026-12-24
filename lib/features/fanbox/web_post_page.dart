import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/core/services/app_settings_providers.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/api/fanbox_login.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'fanbox_actions.dart';
import 'login_logic.dart';
import 'login_platform.dart';

/// A post on FANBOX's own page, in the browser the sign-in page uses and with
/// that browser's sign-in, not the app's. Nothing is read from it.
class FanboxWebPostPage extends ConsumerStatefulWidget {
  const FanboxWebPostPage({required this.url, super.key});

  final String url;

  @override
  ConsumerState<FanboxWebPostPage> createState() => _FanboxWebPostPageState();
}

class _FanboxWebPostPageState extends ConsumerState<FanboxWebPostPage> {
  WebViewController? _web;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await fanboxLoginChannel.invokeMethod<void>('configure', ref.read(proxySettingsProvider).activeUrl).timeout(const Duration(seconds: 20));
      final web = WebViewController();
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            return uri != null && uri.scheme == 'https' && uri.userInfo.isEmpty ? NavigationDecision.navigate : NavigationDecision.prevent;
          },
          onPageStarted: (_) => _show(loading: true),
          onPageFinished: (_) => _show(loading: false, error: _error),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _show(loading: false, error: FanboxBrowserFailure.unavailable);
          },
        ),
      );
      if (!mounted) return;
      setState(() => _web = web);
      await web.loadRequest(Uri.parse(widget.url));
    } catch (error) {
      _show(loading: false, error: error);
    }
  }

  void _show({required bool loading, Object? error}) {
    if (!mounted) return;
    setState(() {
      _loading = loading;
      _error = error;
    });
  }

  void _retry() {
    _show(loading: true);
    if (_web case final web?) {
      unawaited(web.loadRequest(Uri.parse(widget.url)));
    } else {
      unawaited(_open());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.fanbox;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: FrostPageHeader(
            title: FrostText(t.title),
            actions: [
              FrostToolbarItem.action(
                label: t.openOriginal,
                icon: PivIcons.externalLink,
                showsLabel: false,
                onPressed: () => unawaited(openFanboxLink(context, widget.url)),
              ),
            ],
          ),
        ),
        FrostContentColumn(
          maxWidth: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: FrostGap.related),
            child: Row(
              spacing: FrostGap.related,
              children: [
                if (_loading) FrostActivityIndicator(semanticLabel: t.readOnWebsite),
                Expanded(
                  child: FrostText(
                    _error == null ? t.readOnWebsiteHelp : fanboxLoginError(context.t, _error!),
                    role: FrostTextRole.footnote,
                    tone: _error == null ? FrostTextTone.secondary : FrostTextTone.negative,
                  ),
                ),
                if (_error != null) FrostButton.quiet(label: t.retry, onPressed: _retry),
              ],
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: switch (_web) {
              final web? => WebViewWidget(controller: web),
              null => const SizedBox.expand(),
            },
          ),
        ),
      ],
    );
  }
}
