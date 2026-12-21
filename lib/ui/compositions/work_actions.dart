import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/logic/illust_bookmark_logic.dart';
import 'package:freepiv/shared/logic/user_follow_logic.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart' show Restrict;
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:frost_ui/frost_ui.dart';

/// A work's bookmark state and its toggle ([WorkBookmarks.toggle]: shown at
/// once, rolled back on failure with a toast), for the control [builder]
/// draws.
class AppBookmarkBuilder extends ConsumerWidget {
  const AppBookmarkBuilder({required this.workId, required this.initiallyBookmarked, required this.builder, this.novel = false, super.key});

  final int workId;
  final bool initiallyBookmarked;
  final bool novel;

  /// [toggle] is null while a change is on its way or nobody is signed in.
  final Widget Function(BuildContext context, bool bookmarked, VoidCallback? toggle) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder(
      valueListenable: pixivAccountNotifier,
      builder: (context, account, _) {
        final accountId = account?.user.id;
        final provider = illustBookmarkProvider(IllustBookmarkArgs(accountId: accountId, illustId: workId, isBookmarked: initiallyBookmarked, isNovel: novel));
        final bookmark = ref.watch(provider);
        Future<void> toggle() async {
          try {
            await ref.read(provider.notifier).toggle();
          } catch (error) {
            if (pixivAccountNotifier.value?.user.id == accountId) toastErrorWithCause(t.toast.bookmarkFailed, error);
          }
        }

        return builder(context, bookmark.isBookmarked, bookmark.updating || accountId == null ? null : toggle);
      },
    );
  }
}

/// The bookmark button at the end of a work card's text, filled once
/// bookmarked.
class AppCardBookmarkButton extends StatelessWidget {
  const AppCardBookmarkButton({required this.workId, required this.initiallyBookmarked, this.novel = false, super.key});

  final int workId;
  final bool initiallyBookmarked;
  final bool novel;

  @override
  Widget build(BuildContext context) => AppBookmarkBuilder(
    workId: workId,
    initiallyBookmarked: initiallyBookmarked,
    novel: novel,
    builder: (context, bookmarked, toggle) => FrostButton.icon(
      icon: bookmarked ? PivIcons.heartFilled : PivIcons.heart,
      label: bookmarked ? context.t.illust.tooltip.removeBookmark : context.t.illust.tooltip.addBookmark,
      size: FrostControlSize.compact,
      selected: bookmarked,
      onPressed: toggle,
    ),
  );
}

/// The bookmark button of a list row: an icon, filled once bookmarked.
class AppRowBookmarkButton extends StatelessWidget {
  const AppRowBookmarkButton({required this.workId, required this.initiallyBookmarked, this.novel = false, super.key});

  final int workId;
  final bool initiallyBookmarked;
  final bool novel;

  @override
  Widget build(BuildContext context) => AppBookmarkBuilder(
    workId: workId,
    initiallyBookmarked: initiallyBookmarked,
    novel: novel,
    builder: (context, bookmarked, toggle) => FrostButton.icon(
      icon: bookmarked ? PivIcons.heartFilled : PivIcons.heart,
      label: bookmarked ? context.t.illust.tooltip.removeBookmark : context.t.illust.tooltip.addBookmark,
      selected: bookmarked,
      onPressed: toggle,
    ),
  );
}

/// The bookmark button of a work's detail page: a neutral button with an
/// outline heart, an accent solid one with a filled heart once bookmarked, so
/// it reads like the hearts on the cards.
class AppDetailBookmarkButton extends StatelessWidget {
  const AppDetailBookmarkButton({required this.bookmarked, required this.label, this.tooltip, this.onPressed, super.key});

  final bool bookmarked;
  final String label;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => bookmarked
      ? FrostButton.prominent(label: label, icon: PivIcons.heartFilled, tooltip: tooltip, onPressed: onPressed)
      : FrostButton(label: label, icon: PivIcons.heart, tooltip: tooltip, onPressed: onPressed);
}

/// A user's follow state and its toggle (public; optimistic, rolled back on
/// failure with a toast). Draws nothing for the signed-in user.
class AppFollowBuilder extends ConsumerWidget {
  const AppFollowBuilder({required this.userId, required this.initiallyFollowed, required this.builder, super.key});

  final int userId;
  final bool initiallyFollowed;
  final Widget Function(BuildContext context, bool followed, VoidCallback? toggle) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder(
      valueListenable: pixivAccountNotifier,
      builder: (context, account, _) {
        final accountId = account?.user.id;
        if (int.tryParse(accountId ?? '') == userId) return const SizedBox.shrink();
        final provider = userFollowProvider(UserFollowArgs(userId: userId, isFollowed: initiallyFollowed, accountId: accountId));
        final follow = ref.watch(provider);
        Future<void> toggle() async {
          try {
            await ref.read(provider.notifier).toggle(restrict: Restrict.public);
          } catch (error) {
            if (pixivAccountNotifier.value?.user.id == accountId) toastErrorWithCause(t.toast.followFailed, error);
          }
        }

        return builder(context, follow.isFollowed, follow.updating || accountId == null ? null : toggle);
      },
    );
  }
}

/// Choosing whether the account follows [user] publicly or privately, for an
/// author's More menu; nothing on one's own page or without an account.
List<FrostMenuEntry> followRestrictMenuEntries(BuildContext context, WidgetRef ref, User user) {
  final account = pixivAccountNotifier.value?.user.id;
  if (account == null || int.tryParse(account) == user.id) return const [];
  final t = context.t;
  final args = UserFollowArgs(userId: user.id, isFollowed: user.isFollowed ?? false, accountId: account);
  final follow = ref.watch(userFollowProvider(args));
  // A follow made a moment ago with the button may not read back yet; the
  // button follows publicly.
  final current = follow.isFollowed ? ref.watch(userFollowRestrictProvider(args)) : null;
  final restrict = current?.value ?? (current == null || current.isLoading ? null : Restrict.public);
  final ready = !follow.updating && (!follow.isFollowed || (current?.hasValue ?? false));
  FrostMenuAction choice(String label, Restrict value) => FrostMenuAction(
    label,
    checked: follow.isFollowed && restrict == value,
    onSelected: !ready
        ? null
        : () async {
            try {
              await ref.read(userFollowProvider(args).notifier).setRestrict(value);
            } catch (error) {
              if (pixivAccountNotifier.value?.user.id == account) toastErrorWithCause(t.toast.followFailed, error);
            }
          },
  );
  return [
    FrostMenuSection(header: t.follow.restrictTitle, entries: [choice(t.privacy.public, Restrict.public), choice(t.privacy.private, Restrict.private)]),
  ];
}

/// Follow as the one primary action of an identity header or an author
/// line; "Following" once followed.
class AppFollowButton extends StatelessWidget {
  const AppFollowButton({required this.user, this.prominent = true, super.key});

  final User user;

  /// The solid button; a row's quieter button otherwise.
  final bool prominent;

  @override
  Widget build(BuildContext context) => AppFollowBuilder(
    userId: user.id,
    initiallyFollowed: user.isFollowed ?? false,
    builder: (context, followed, toggle) {
      final labels = [context.t.follow.follow, context.t.follow.followed];
      final label = labels[followed ? 1 : 0];
      final tooltip = followed ? context.t.follow.tooltipUnfollow : context.t.follow.tooltipFollow;
      // The plate is as wide as the longer label in both states, so the
      // button does not resize, and nothing beside it moves, when it toggles.
      final labelWidget = _FollowLabel(labels: labels, shown: label);
      return followed
          ? FrostButton.tinted(label: label, labelWidget: labelWidget, tooltip: tooltip, onPressed: toggle)
          : prominent
          ? FrostButton.prominent(label: label, labelWidget: labelWidget, tooltip: tooltip, onPressed: toggle)
          : FrostButton.outlined(label: label, labelWidget: labelWidget, tooltip: tooltip, onPressed: toggle);
    },
  );
}

/// [shown] centred in the width of the longest of [labels], in the button's
/// own text style.
class _FollowLabel extends StatelessWidget {
  const _FollowLabel({required this.labels, required this.shown});

  final List<String> labels;
  final String shown;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      for (final label in labels) Visibility(visible: false, maintainSize: true, maintainAnimation: true, maintainState: true, child: Text(label, maxLines: 1)),
      Text(shown, maxLines: 1),
    ],
  );
}
