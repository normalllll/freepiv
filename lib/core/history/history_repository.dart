import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'history_database.dart';
import 'history_models.dart';

/// The browsing history of every account, kept on this device. Each account
/// has its own entries and its own limit applies to them.
class HistoryRepository {
  HistoryRepository(this._database);

  /// The repository on the app's own database file.
  factory HistoryRepository.open() => HistoryRepository(HistoryDatabase());

  final HistoryDatabase _database;
  bool _closed = false;

  /// The database, unless the repository was closed: a database that was
  /// closed before its first use would otherwise open on demand.
  HistoryDatabase get _db => _closed ? throw StateError('The history was closed.') : _database;

  Future<void> close() {
    _closed = true;
    return _database.close();
  }

  /// Remembers [entry] for [account], replacing what an earlier view of the
  /// same work kept, then drops the account's oldest entries beyond [limit].
  Future<void> record(String account, HistoryEntry entry, {required HistoryLimit limit}) async {
    await _db.transaction(() async {
      await _db
          .into(_db.historyRecords)
          .insertOnConflictUpdate(
            HistoryRecordsCompanion.insert(
              account: account,
              kind: entry.kind,
              workId: entry.workId,
              title: entry.title,
              authorId: entry.authorId,
              authorName: entry.authorName,
              thumbnailUrl: entry.thumbnailUrl,
              xRestrict: entry.xRestrict,
              aiGenerated: entry.aiGenerated,
              viewedAt: entry.viewedAt.millisecondsSinceEpoch,
              width: Value(entry.width),
              height: Value(entry.height),
              pageCount: Value(entry.pageCount),
              textLength: Value(entry.textLength),
            ),
          );
      await _prune(account, limit);
    });
  }

  /// [account]'s illustrations and manga, or its novels, the last viewed first.
  Future<List<HistoryEntry>> list(String account, {required bool novels}) async {
    final query = _db.select(_db.historyRecords)
      ..where((row) => row.account.equals(account) & (novels ? row.kind.equalsValue(HistoryWorkKind.novel) : row.kind.equalsValue(HistoryWorkKind.novel).not()))
      ..orderBy([(row) => OrderingTerm.desc(row.viewedAt), (row) => OrderingTerm.desc(row.workId)]);
    return [for (final row in await query.get()) _entry(row)];
  }

  Future<int> count(String account) async {
    final count = _db.historyRecords.workId.count();
    final query = _db.selectOnly(_db.historyRecords)
      ..addColumns([count])
      ..where(_db.historyRecords.account.equals(account));
    return await query.map((row) => row.read(count)).getSingle() ?? 0;
  }

  /// How many of [account]'s oldest entries a lower [limit] would delete.
  Future<int> countBeyond(String account, HistoryLimit limit) async => math.max(0, await count(account) - limit.count);

  /// Applies [limit] to [account]'s entries; other accounts keep theirs.
  Future<void> prune(String account, HistoryLimit limit) => _prune(account, limit);

  /// Forgets one viewed work. Where a novel was left off stays: reading
  /// progress is kept apart from the history, see [clearReadingProgress].
  Future<void> remove(String account, HistoryWorkKind kind, int workId) async {
    await (_db.delete(_db.historyRecords)..where((row) => row.account.equals(account) & row.kind.equalsValue(kind) & row.workId.equals(workId))).go();
  }

  /// Forgets everything [account] has viewed. Where it stopped reading stays.
  Future<void> clear(String account) async {
    await (_db.delete(_db.historyRecords)..where((row) => row.account.equals(account))).go();
  }

  /// Forgets everything kept for [account], its history and where it stopped
  /// reading, at once: for an account that is removed from the device.
  Future<void> forgetAccount(String account) async {
    await _db.transaction(() async {
      await (_db.delete(_db.historyRecords)..where((row) => row.account.equals(account))).go();
      await (_db.delete(_db.readingProgressRecords)..where((row) => row.account.equals(account))).go();
    });
  }

  /// Forgets where [account] stopped reading every novel; its history stays.
  Future<void> clearReadingProgress(String account) async {
    await (_db.delete(_db.readingProgressRecords)..where((row) => row.account.equals(account))).go();
  }

  Future<ReadingProgress?> readingProgress(String account, int novelId) async {
    final row = await (_db.select(_db.readingProgressRecords)..where((row) => row.account.equals(account) & row.novelId.equals(novelId))).getSingleOrNull();
    return row == null ? null : _progress(row);
  }

  /// The stored progress of those of [novelIds] that have one.
  Future<Map<int, ReadingProgress>> readingProgressOf(String account, Iterable<int> novelIds) async {
    final ids = novelIds.toSet();
    if (ids.isEmpty) return const {};
    final rows = await (_db.select(_db.readingProgressRecords)..where((row) => row.account.equals(account) & row.novelId.isIn(ids))).get();
    return {for (final row in rows) row.novelId: _progress(row)};
  }

  Future<void> saveReadingProgress(String account, int novelId, ReadingProgress progress) async {
    await _db
        .into(_db.readingProgressRecords)
        .insertOnConflictUpdate(
          ReadingProgressRecordsCompanion.insert(
            account: account,
            novelId: novelId,
            offset: progress.offset,
            totalLength: progress.totalLength,
            updatedAt: progress.updatedAt.millisecondsSinceEpoch,
            depth: Value(progress.depth),
          ),
        );
  }

  ReadingProgress _progress(ReadingProgressRow row) => ReadingProgress(
    offset: row.offset,
    totalLength: row.totalLength,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    depth: row.depth,
  );

  Future<void> _prune(String account, HistoryLimit limit) async {
    await _db.customUpdate(
      'DELETE FROM history_records WHERE account = ?1 AND rowid NOT IN ('
      'SELECT rowid FROM history_records WHERE account = ?1 ORDER BY viewed_at DESC, work_id DESC LIMIT ?2)',
      variables: [Variable<String>(account), Variable<int>(limit.count)],
      updates: {_db.historyRecords},
    );
  }

  HistoryEntry _entry(HistoryRow row) => HistoryEntry(
    kind: row.kind,
    workId: row.workId,
    title: row.title,
    authorId: row.authorId,
    authorName: row.authorName,
    thumbnailUrl: row.thumbnailUrl,
    xRestrict: row.xRestrict,
    aiGenerated: row.aiGenerated,
    viewedAt: DateTime.fromMillisecondsSinceEpoch(row.viewedAt),
    width: row.width,
    height: row.height,
    pageCount: row.pageCount,
    textLength: row.textLength,
  );
}
