import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';

import 'fanbox_actions.dart';
import 'login_logic.dart';
import 'login_panel.dart';
import 'login_platform.dart';

/// What can be done about a post FANBOX did not send: signing in again when
/// FANBOX wants that first, FANBOX's own page, another try, and the browser.
class FanboxRefusalActions extends ConsumerWidget {
  const FanboxRefusalActions({
    required this.error,
    required this.postId,
    required this.creatorId,
    required this.onRetry,
    this.loading = false,
    this.trailing = const [],
    super.key,
  });

  final Object error;
  final String postId;

  /// Null when nothing says whose post it is; it has no web address then.
  final String? creatorId;
  final VoidCallback onRetry;

  /// Another try is under way.
  final bool loading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.fanbox;
    final concernsKey = FanboxRefusal.of(error)?.concernsKey == true;
    final running = loading ? const FrostActionState.running() : FrostActionState.idle;
    final creatorId = this.creatorId;
    return Wrap(
      spacing: FrostGap.related,
      runSpacing: FrostGap.related,
      children: [
        if (concernsKey && supportsFanboxWebLogin) ...[
          FrostButton(label: t.signInAgain, onPressed: () => unawaited(showFanboxLogin(context, startOver: true))),
          if (creatorId != null)
            FrostButton.outlined(
              label: t.readOnWebsite,
              onPressed: () => unawaited(openFanboxWebPost(context, ref, postId: postId, creatorId: creatorId)),
            ),
          FrostButton.quiet(label: t.retry, state: running, onPressed: loading ? null : onRetry),
        ] else
          FrostButton(label: t.retry, state: running, onPressed: loading ? null : onRetry),
        if (creatorId != null)
          FrostButton.outlined(
            label: t.openOriginal,
            icon: PivIcons.externalLink,
            onPressed: () => unawaited(openFanboxLink(context, fanboxPostUrl(creatorId, postId))),
          ),
        ...trailing,
      ],
    );
  }
}

/// Opens the post on FANBOX's own page inside the app: a window of its own on
/// Windows, a page elsewhere.
Future<void> openFanboxWebPost(BuildContext context, WidgetRef ref, {required String postId, required String creatorId}) async {
  if (!Platform.isWindows) {
    unawaited(GoRouter.of(context).push(AppLocations.fanboxWebPost(postId, creatorId: creatorId)));
    return;
  }
  try {
    await ref.read(fanboxWebLoginProvider.notifier).readWindows(fanboxPostUrl(creatorId, postId));
  } catch (error) {
    if (context.mounted) FrostToast.error(fanboxLoginError(context.t, error));
  }
}

/// The sign-in over the current page; [startOver] as in [FanboxLoginPanel].
Future<void> showFanboxLogin(BuildContext context, {bool startOver = false}) => showFrostDialog<void>(
  context: context,
  builder: (dialogContext) => FrostDialog(
    title: dialogContext.t.fanbox.login,
    showsCloseButton: true,
    content: FanboxLoginPanel(startOver: startOver, onSignedIn: () => Navigator.pop(dialogContext)),
  ),
);
