import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A draft being sent or saved, for every editor that shows it: the one
/// that started it and any that took it back after a navigation took that
/// one away. While it is pending an editor holding the same draft does not
/// send it again; once it succeeds an editor still holding it is done.
class DraftSubmission<T extends Object> extends ChangeNotifier {
  DraftSubmission._(this._drafts, this._key, this.draft);

  final AppDrafts _drafts;
  final Object _key;

  /// What is being sent, as the editor held it.
  final T draft;

  bool? _succeeded;

  bool get pending => _succeeded == null;

  bool get succeeded => _succeeded ?? false;

  /// The draft was sent: a kept copy of exactly this draft is forgotten,
  /// while one kept with other or newer work stays.
  void succeed() {
    if (!pending) return;
    _succeeded = true;
    if (_drafts._kept[_key]?.submission == this) _drafts._kept.remove(_key);
    notifyListeners();
  }

  /// The draft was not sent; whoever holds it keeps it for another try.
  void fail() {
    if (!pending) return;
    _succeeded = false;
    notifyListeners();
  }
}

/// A draft kept for an editor that went, with the submission of exactly
/// this draft when the editor was sending it.
typedef KeptDraft<T extends Object> = ({T draft, DraftSubmission<T>? submission});

/// Unsent work of editors that closed without it being sent or discarded:
/// a comment draft with the comment it answers, a profile or workspace
/// edit. An editor keeps its draft here when it goes and takes it back when
/// it opens again for the same thing. Drafts live in memory only, in the
/// scope of one signed-in account ([appDraftsProvider]) or FANBOX session,
/// so no other account or session sees them; nothing is ever sent from here.
class AppDrafts {
  final _kept = <Object, KeptDraft<Object>>{};

  /// Takes the draft kept under [key], if it is a [T]; the store lets it go.
  KeptDraft<T>? take<T extends Object>(Object key) {
    final kept = _kept[key];
    if (kept == null || kept.draft is! T) return null;
    _kept.remove(key);
    return (draft: kept.draft as T, submission: kept.submission as DraftSubmission<T>?);
  }

  /// Keeps [draft] under [key]; [submission] when the editor was sending
  /// exactly this draft and it is still pending.
  void keep<T extends Object>(Object key, T draft, {DraftSubmission<T>? submission}) =>
      _kept[key] = (draft: draft, submission: submission != null && submission.pending ? submission : null);

  /// Starts sending [draft], kept under [key] should its editor go.
  DraftSubmission<T> submit<T extends Object>(Object key, T draft) => DraftSubmission._(this, key, draft);

  void forget(Object key) => _kept.remove(key);
}

/// The drafts of the signed-in account.
final appDraftsProvider = Provider<AppDrafts>((ref) => AppDrafts());
