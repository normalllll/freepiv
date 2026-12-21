import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/shared/logic/bookmark_tags.dart';
import 'package:freepiv/shared/logic/illust_bookmark_logic.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bookmark_options_logic.g.dart';

typedef WorkBookmarkKey = ({String? accountId, int workId, bool novel});

/// How a work is bookmarked now and the tags offered for it.
class WorkBookmarkOptions {
  const WorkBookmarkOptions({required this.restrict, required this.tags, required this.chosen});

  final Restrict restrict;

  /// The bookmark's own tags first, then the work's, then the account's.
  final List<String> tags;

  /// The tags the bookmark carries.
  final Set<String> chosen;
}

/// Read each time the options open, so they show what Pixiv holds. The
/// answer goes through [workBookmarksProvider] first, and the options show
/// what is known there afterwards: the same as every heart of the work, and
/// never an answer older than a change made here or than another read.
/// Every request is made with the client of the account that opened the
/// options, and stops once that account is no longer current.
///
/// While a change to the work waits, the options wait with it and are read
/// once it settles: an answer read meanwhile can show neither the change nor
/// its rollback, and would otherwise be offered as the bookmark to save.
@riverpod
Future<WorkBookmarkOptions> workBookmarkOptions(Ref ref, WorkBookmarkKey key) async {
  final work = (id: key.workId, novel: key.novel);
  if (ref.watch(workBookmarksProvider.select((works) => works[work]?.pending ?? false))) return Completer<WorkBookmarkOptions>().future;
  final bookmarks = ref.read(workBookmarksProvider.notifier);
  final api = pixivApi;
  bool alive() => bookmarks.servesAccount(key.accountId);
  if (!alive()) throw StateError('The options belong to an account that is not current.');
  final ticket = bookmarks.startRead(work);
  final detail = (key.novel ? await api.getNovelBookmarkDetail(novelId: key.workId) : await api.getIllustBookmarkDetail(illustId: key.workId)).bookmarkDetail;
  if (!alive()) throw StateError('The account changed while the options were read.');
  final userId = int.tryParse(key.accountId ?? '');

  // The account's tags only add choices; the bookmark can be saved without.
  Future<List<String>> own(Restrict restrict) async {
    if (userId == null) return const [];
    try {
      return [for (final tag in await readBookmarkTags(userId: userId, restrict: restrict, novel: key.novel, api: api, alive: alive)) tag.name];
    } catch (_) {
      return const [];
    }
  }

  final accountTags = await Future.wait([own(Restrict.public), own(Restrict.private)]);
  if (!alive()) throw StateError('The account changed while the options were read.');
  final known = bookmarks.observe(work, ticket, detail);
  final bookmarked = known?.bookmarked ?? detail.isBookmarked;
  final chosen = !bookmarked
      ? <String>{}
      : known?.tags?.toSet() ??
            {
              for (final tag in detail.tags)
                if (tag.isRegistered) tag.name,
            };
  return WorkBookmarkOptions(
    restrict: bookmarked ? known?.restrict ?? detail.restrict : Restrict.public,
    chosen: chosen,
    tags: {...chosen, for (final tag in detail.tags) tag.name, ...accountTags.expand((tags) => tags)}.toList(),
  );
}
