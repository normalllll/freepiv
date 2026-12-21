import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/downloads/download_manager.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/features/illust/logic/ugoira_playback.dart';
import 'package:freepiv/features/illust/presentation/artwork_actions.dart';

import 'support/work_fakes.dart';

/// A manager that answers a GIF download with [outcome], recording how it
/// was asked.
class _Manager implements DownloadManager {
  _Manager(this.outcome);

  final Object outcome;
  GenerateDownloadBytes? remake;

  @override
  Future<void> ensureReadyForDownloads() async {}

  @override
  Future<DownloadedFile> saveGenerated({
    required DownloadOrigin origin,
    required DownloadSource source,
    required Uri sourceUrl,
    required String filename,
    required GenerateDownloadBytes generate,
    GenerateDownloadBytes? remake,
    String? title,
    String? thumbnailUrl,
  }) async {
    this.remake = remake;
    throw outcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _page = ArtworkPageImage(
  viewUrl: 'https://i.pximg.net/view.jpg',
  originalUrl: 'https://i.pximg.net/original.zip',
  previewUrl: 'https://i.pximg.net/preview.jpg',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => downloadManagerOverride = null);

  test('a GIF download cancelled from the downloads leaves the animation as it was, not failed', () async {
    final manager = downloadManagerOverride = _Manager(const DownloadCancelled());
    final playback = UgoiraPlayback(fakeIllust(5).id);
    addTearDown(playback.dispose);
    await downloadUgoiraGif(playback, fakeIllust(5), page: _page);
    expect(playback.phase, UgoiraPhase.idle);
    expect(manager.remake, isNotNull, reason: 'a retry in this run can make it again');
  });

  test('a GIF download that fails still says the animation failed', () async {
    downloadManagerOverride = _Manager(StateError('frames unavailable'));
    final playback = UgoiraPlayback(fakeIllust(6).id);
    addTearDown(playback.dispose);
    await downloadUgoiraGif(playback, fakeIllust(6), page: _page);
    expect(playback.phase, UgoiraPhase.failed);
  });
}
