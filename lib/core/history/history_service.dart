import 'package:freepiv/core/history/history_models.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';

HistoryRepository? _repository;

/// The device's browsing history; opened on first use. The sample entry and
/// tests replace it with one in memory.
HistoryRepository get historyRepository => _repository ??= HistoryRepository.open();

set historyRepository(HistoryRepository value) => _repository = value;

/// Notes that [account] viewed [illust], unless recording is off or nobody is
/// signed in. A page calls it when it is visited, with the account it was
/// opened in: a visit is noted in that account's history even when another
/// account is current by the time it is written. A history that cannot be
/// kept never fails the page that asked.
Future<void> recordIllustView(String? account, Illust illust) => _record(account, (at) => HistoryEntry.ofIllust(illust, at));

/// Notes that [account] viewed [novel], as [recordIllustView] does.
Future<void> recordNovelView(String? account, Novel novel) => _record(account, (at) => HistoryEntry.ofNovel(novel, at));

/// Where [account] stopped reading [novelId]; null when nobody is signed in
/// or it cannot be read. Kept apart from the history: turning recording off
/// or clearing the history leaves it.
Future<ReadingProgress?> loadReadingProgress(String? account, int novelId) async {
  if (account == null) return null;
  try {
    return await historyRepository.readingProgress(account, novelId);
  } catch (_) {
    return null;
  }
}

/// Keeps where [account] stopped reading [novelId], whether or not the
/// history is being recorded. Signed out or unwritable, it does nothing.
Future<void> saveReadingProgress(String? account, int novelId, {required int offset, required int totalLength, double depth = 0}) async {
  if (account == null || !_kept(account)) return;
  try {
    await historyRepository.saveReadingProgress(
      account,
      novelId,
      ReadingProgress(offset: offset, totalLength: totalLength, updatedAt: DateTime.now(), depth: depth),
    );
  } catch (_) {
    // Losing a reading position is not worth an error.
  }
}

Future<void> _record(String? account, HistoryEntry Function(DateTime at) entry) async {
  if (account == null || !AppSettings.recordHistory || !_kept(account)) return;
  try {
    await historyRepository.record(account, entry(DateTime.now()), limit: AppSettings.historyLimitOf(account));
  } catch (_) {
    // The history is a convenience; failing to keep it is not worth an error.
  }
}

/// Whether [account] is still kept on this device. A write for an account
/// that was removed, such as a visit or a reading position finishing late,
/// would bring its data back after it was forgotten; it is checked as the
/// write is issued, and the history runs its writes in order, so one issued
/// before the removal is forgotten with the rest.
bool _kept(String account) => AppSettings.accounts.entry(account) != null;
