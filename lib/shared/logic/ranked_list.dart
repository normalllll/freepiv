import 'package:freepiv/core/block/block_filter.dart';
import 'package:frost_data/frost_data.dart';

/// A work with its place in the ranking it came from.
typedef Ranked<T> = ({T work, int rank});

/// [works] with their places in that order, counted from one, keeping only
/// those [keep] accepts: what is left out still takes its place.
List<Ranked<T>> rankedWorks<T>(List<T> works, {required bool Function(T work) keep}) => [
  for (final (index, work) in works.indexed)
    if (keep(work)) (work: work, rank: index + 1),
];

/// A ranking read page by page, which knows each item's place in the order
/// Pixiv gave the pages: counted before anything is left out, so filtering
/// and later pages keep the numbers the ranking has. Only loads that are
/// applied count, so a refresh that fails keeps the numbers of the list it
/// leaves in place.
mixin RankedCursorList<Item, Page> on FrostCursorListSource<Item, Page>, BlockFilteredCursorList<Item, Page> {
  var _ranks = Map<Item, int>.identity();

  /// The place of a loaded [item] in the ranking.
  int? rankOf(Item item) => _ranks[item];

  @override
  void didApplyPage(Page page) {
    super.didApplyPage(page);
    if (applyingFirstPage) _ranks = Map<Item, int>.identity();
    for (final item in itemsFromPage(page)) {
      _ranks.putIfAbsent(item, () => _ranks.length + 1);
    }
  }

  @override
  void clearData() {
    _ranks = Map<Item, int>.identity();
    super.clearData();
  }
}
