import 'dart:async';

import 'package:flutter/foundation.dart' show protected;
import 'package:freepiv/core/block/block_list.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:frost_data/frost_data.dart';

/// How many pages a single load reads at most while everything on them is
/// blocked.
const blockBackfillPages = 5;

/// What a list source keeps of the block list: that it listens to it while it
/// is in use, which of its loads is the current one, and the loaded items the
/// block list hides, to bring back when it stops hiding them.
final class BlockFilterState<T> {
  BlockFilterState({required this.isBlocked, required this.removeLoaded, required this.reload, this.changed});

  /// Whether [blocks] hides [item].
  final bool Function(BlockList blocks, T item) isBlocked;

  /// Takes the loaded items [test] accepts out of the list in place.
  final int Function(bool Function(T item) test) removeLoaded;

  /// Reads the list again, for items the block list no longer hides.
  final void Function() reload;

  /// Runs after the block list changed and the loaded items were filtered.
  final void Function(BlockList blocks)? changed;

  var _watching = false;
  var _load = 0;

  /// The items of the loads the list shows that the block list left out.
  var _hidden = <T>[];

  /// Starts listening to the block list; does nothing once it does.
  void watch() {
    if (_watching) return;
    _watching = true;
    AppSettings.blockListListenable.addListener(_notify);
  }

  /// Starts a load, which supersedes the one before it.
  int beginLoad() => ++_load;

  bool isCurrent(int load) => load == _load;

  /// Whether the block list hides [item] now.
  bool hides(T item) => isBlocked(AppSettings.blockList, item);

  /// The items a finished load read that the block list leaves now, in
  /// order. Those it hides are kept to bring back; a load from the start
  /// replaces what the loads before it kept.
  List<T> settle(List<T> read, {required bool first}) {
    final blocks = AppSettings.blockList;
    final hidden = first ? <T>[] : [..._hidden];
    final shown = <T>[];
    for (final item in read) {
      (isBlocked(blocks, item) ? hidden : shown).add(item);
    }
    _hidden = hidden;
    return shown;
  }

  /// Forgets the loads so far: a load still on its way is no longer current.
  void clear() {
    _load++;
    _hidden = [];
  }

  void dispose() {
    _watching = false;
    AppSettings.blockListListenable.removeListener(_notify);
  }

  void _notify() {
    final blocks = AppSettings.blockList;
    final restored = _hidden.any((item) => !isBlocked(blocks, item));
    removeLoaded((item) {
      final blocked = isBlocked(blocks, item);
      if (blocked) _hidden.add(item);
      return blocked;
    });
    changed?.call(blocks);
    if (restored) reload();
  }
}

/// A page one load read: its items, where the page after it is read from,
/// and whether there is one.
typedef BlockReadPage<T, C> = ({List<T> items, C next, bool hasNext});

/// One load: the page at [from], and where the block list hides every item
/// on it the pages after it, up to [blockBackfillPages] in all. [readPage]
/// reads a page without changing the source, so a load that fails or is
/// superseded leaves the source as it was. Answers every item read in order
/// with where the next load starts, or null once [mayAsk] says the load is
/// no longer wanted.
Future<BlockReadPage<T, C>?> readUnblockedPages<T, C>({
  required C from,
  required Future<BlockReadPage<T, C>> Function(C at) readPage,
  required bool Function(T item) isBlocked,
  required bool Function() mayAsk,
}) async {
  final items = <T>[];
  var at = from;
  var hasNext = true;
  for (var pages = 1; pages <= blockBackfillPages && hasNext; pages++) {
    if (!mayAsk()) return null;
    final page = await readPage(at);
    if (!mayAsk()) return null;
    items.addAll(page.items);
    at = page.next;
    hasNext = page.hasNext;
    if (page.items.any((item) => !isBlocked(item))) break;
  }
  return (items: items, next: at, hasNext: hasNext);
}

/// A cursor list that leaves out what the block list hides, for the sources
/// that list works or users. Each class keeps its own [itemsFromPage]; this
/// reads on where a whole page was blocked, and takes the items the block
/// list newly hides out of the loaded list in place. When the block list
/// stops hiding something the list left out, the list is read again, keeping
/// what it shows until the new answer replaces it.
///
/// A load is applied only once it has read all its pages, against the block
/// list as it is then: the next page to read, and what [didApplyPage] keeps,
/// stay with the list shown while a load fails or is superseded.
mixin BlockFilteredCursorList<Item, Page> on FrostCursorListSource<Item, Page> {
  /// Whether [blocks] hides [item].
  bool isBlocked(BlockList blocks, Item item);

  /// Runs after the block list changed and the loaded items were filtered, for
  /// what a source shows apart from its list.
  @protected
  void didChangeBlockList(BlockList blocks) {}

  late final BlockFilterState<Item> _blockState = BlockFilterState(
    isBlocked: isBlocked,
    removeLoaded: removeWhere,
    reload: () {
      if (initialized && !isDisposed) unawaited(refresh(false));
    },
    changed: (blocks) => didChangeBlockList(blocks),
  );

  /// Where the next page is read from.
  String? _next;

  var _applyingFirstPage = false;

  /// Whether [didApplyPage] is applying the first page of a load from the
  /// start.
  @protected
  bool get applyingFirstPage => _applyingFirstPage;

  @override
  String? get nextUrl => _next;

  @override
  bool get hasNextPage => _next != null && _next!.isNotEmpty;

  @override
  Future<List<Item>> initList() => _read(first: true);

  @override
  Future<List<Item>> nextList() async => hasNextPage ? _read(first: false) : <Item>[];

  Future<List<Item>> _read({required bool first}) async {
    _blockState.watch();
    final load = _blockState.beginLoad();
    final pages = <Page>[];
    final read = await readUnblockedPages<Item, String?>(
      from: first ? null : _next,
      readPage: (url) async {
        final page = url == null ? await loadFirstPage() : await loadNextPage(url);
        pages.add(page);
        final next = nextUrlFromPage(page);
        return (items: itemsFromPage(page), next: next, hasNext: next != null && next.isNotEmpty);
      },
      isBlocked: _blockState.hides,
      mayAsk: () => !isDisposed && _blockState.isCurrent(load),
    );
    if (read == null) return <Item>[];
    _next = read.next;
    for (final (index, page) in pages.indexed) {
      _applyingFirstPage = first && index == 0;
      didApplyPage(page);
    }
    _applyingFirstPage = false;
    return _blockState.settle(read.items, first: first);
  }

  @override
  void clearData() {
    _blockState.clear();
    _next = null;
    super.clearData();
  }

  @override
  void dispose() {
    _blockState.dispose();
    super.dispose();
  }
}
