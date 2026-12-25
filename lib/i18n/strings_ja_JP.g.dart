///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsJaJp extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsJaJp({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.jaJp,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ja-JP>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsJaJp _root = this; // ignore: unused_field

	@override 
	TranslationsJaJp $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsJaJp(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$downloadEntry$ja_JP downloadEntry = _Translations$downloadEntry$ja_JP._(_root);
	@override late final _Translations$novelText$ja_JP novelText = _Translations$novelText$ja_JP._(_root);
	@override late final _Translations$signOut$ja_JP signOut = _Translations$signOut$ja_JP._(_root);
	@override late final _Translations$accounts$ja_JP accounts = _Translations$accounts$ja_JP._(_root);
	@override late final _Translations$appSearch$ja_JP appSearch = _Translations$appSearch$ja_JP._(_root);
	@override late final _Translations$frost$ja_JP frost = _Translations$frost$ja_JP._(_root);
	@override late final _Translations$nativeWindow$ja_JP nativeWindow = _Translations$nativeWindow$ja_JP._(_root);
	@override late final _Translations$discover$ja_JP discover = _Translations$discover$ja_JP._(_root);
	@override late final _Translations$app$ja_JP app = _Translations$app$ja_JP._(_root);
	@override late final _Translations$navigation$ja_JP navigation = _Translations$navigation$ja_JP._(_root);
	@override late final _Translations$errors$ja_JP errors = _Translations$errors$ja_JP._(_root);
	@override late final _Translations$common$ja_JP common = _Translations$common$ja_JP._(_root);
	@override late final _Translations$refresh$ja_JP refresh = _Translations$refresh$ja_JP._(_root);
	@override late final _Translations$toast$ja_JP toast = _Translations$toast$ja_JP._(_root);
	@override late final _Translations$login$ja_JP login = _Translations$login$ja_JP._(_root);
	@override late final _Translations$settings$ja_JP settings = _Translations$settings$ja_JP._(_root);
	@override late final _Translations$me$ja_JP me = _Translations$me$ja_JP._(_root);
	@override late final _Translations$about$ja_JP about = _Translations$about$ja_JP._(_root);
	@override late final _Translations$home$ja_JP home = _Translations$home$ja_JP._(_root);
	@override late final _Translations$ranking$ja_JP ranking = _Translations$ranking$ja_JP._(_root);
	@override late final _Translations$search$ja_JP search = _Translations$search$ja_JP._(_root);
	@override late final _Translations$user$ja_JP user = _Translations$user$ja_JP._(_root);
	@override late final _Translations$newest$ja_JP newest = _Translations$newest$ja_JP._(_root);
	@override late final _Translations$illust$ja_JP illust = _Translations$illust$ja_JP._(_root);
	@override late final _Translations$novel$ja_JP novel = _Translations$novel$ja_JP._(_root);
	@override late final _Translations$follow$ja_JP follow = _Translations$follow$ja_JP._(_root);
	@override late final _Translations$richText$ja_JP richText = _Translations$richText$ja_JP._(_root);
	@override late final _Translations$fanbox$ja_JP fanbox = _Translations$fanbox$ja_JP._(_root);
	@override late final _Translations$pixivision$ja_JP pixivision = _Translations$pixivision$ja_JP._(_root);
	@override late final _Translations$artworkCard$ja_JP artworkCard = _Translations$artworkCard$ja_JP._(_root);
	@override late final _Translations$illustDetail$ja_JP illustDetail = _Translations$illustDetail$ja_JP._(_root);
	@override late final _Translations$viewer$ja_JP viewer = _Translations$viewer$ja_JP._(_root);
	@override late final _Translations$userPage$ja_JP userPage = _Translations$userPage$ja_JP._(_root);
	@override late final _Translations$novelDetail$ja_JP novelDetail = _Translations$novelDetail$ja_JP._(_root);
	@override late final _Translations$commentsPage$ja_JP commentsPage = _Translations$commentsPage$ja_JP._(_root);
	@override late final _Translations$searchPage$ja_JP searchPage = _Translations$searchPage$ja_JP._(_root);
	@override late final _Translations$downloadsPage$ja_JP downloadsPage = _Translations$downloadsPage$ja_JP._(_root);
	@override late final _Translations$loginPage$ja_JP loginPage = _Translations$loginPage$ja_JP._(_root);
	@override late final _Translations$fanboxPage$ja_JP fanboxPage = _Translations$fanboxPage$ja_JP._(_root);
	@override late final _Translations$discoverPage$ja_JP discoverPage = _Translations$discoverPage$ja_JP._(_root);
	@override late final _Translations$privacy$ja_JP privacy = _Translations$privacy$ja_JP._(_root);
	@override late final _Translations$bookmarkOptions$ja_JP bookmarkOptions = _Translations$bookmarkOptions$ja_JP._(_root);
	@override late final _Translations$series$ja_JP series = _Translations$series$ja_JP._(_root);
	@override late final _Translations$history$ja_JP history = _Translations$history$ja_JP._(_root);
	@override late final _Translations$block$ja_JP block = _Translations$block$ja_JP._(_root);
	@override late final _Translations$watchlist$ja_JP watchlist = _Translations$watchlist$ja_JP._(_root);
	@override late final _Translations$profileEdit$ja_JP profileEdit = _Translations$profileEdit$ja_JP._(_root);
	@override late final _Translations$workspaceEdit$ja_JP workspaceEdit = _Translations$workspaceEdit$ja_JP._(_root);
}

// Path: downloadEntry
class _Translations$downloadEntry$ja_JP extends Translations$downloadEntry$en_US {
	_Translations$downloadEntry$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get retryFailed => '失敗を再試行';
	@override String get clearCompleted => '完了を消去';
	@override String get viewAll => 'すべて表示';
	@override String get viewDownloads => 'ダウンロードを表示';
}

// Path: novelText
class _Translations$novelText$ja_JP extends Translations$novelText$en_US {
	_Translations$novelText$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get loadFailed => '本文を読み込めませんでした';
}

// Path: signOut
class _Translations$signOut$ja_JP extends Translations$signOut$en_US {
	_Translations$signOut$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'pixiv からログアウトしますか？';
	@override String get message => '閲覧するには再度ログインが必要です。ダウンロードと設定はこの端末に残ります。';
	@override String get confirm => 'ログアウト';
}

// Path: accounts
class _Translations$accounts$ja_JP extends Translations$accounts$en_US {
	_Translations$accounts$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get switchAccount => 'アカウントを切り替え';
	@override String get current => '現在';
	@override String switchTo({required Object name}) => '${name} に切り替え';
	@override String get needsSignIn => '再ログインが必要';
	@override String get add => 'アカウントを追加';
	@override String get manage => 'アカウントを管理';
	@override String get signOutOne => 'このアカウントからログアウト';
	@override String signOutTitle({required Object name}) => '${name} からログアウトしますか？';
	@override String get signOutMessage => 'このアカウントはアプリから削除されます。ダウンロードと設定はこの端末に残ります。';
	@override String switched({required Object name}) => '${name} に切り替えました';
	@override String get switchFailed => 'アカウントを切り替えられませんでした';
	@override String get addTitle => 'アカウントを追加';
	@override String get addIntro => 'ブラウザで別の pixiv アカウントにログインします。現在のアカウントはログインしたままです。';
}

// Path: appSearch
class _Translations$appSearch$ja_JP extends Translations$appSearch$en_US {
	_Translations$appSearch$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get placeholder => 'Pixiv を検索';
	@override String get allHistory => 'すべての履歴';
	@override String get allTrendingTags => 'すべての人気タグ';
	@override String searchIllust({required Object query}) => '「${query}」をイラスト・マンガで検索';
	@override String searchNovel({required Object query}) => '「${query}」を小説で検索';
	@override String searchUser({required Object query}) => '「${query}」をユーザーで検索';
	@override String get openGroup => '開く';
	@override String get tagGroup => 'タグ';
	@override String get noSuggestions => '候補はありません';
	@override String get suggestionsFailed => '候補を読み込めませんでした';
}

// Path: frost
class _Translations$frost$ja_JP extends Translations$frost$en_US {
	_Translations$frost$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get retry => '再試行';
	@override String get error => 'エラー';
	@override String get errorDetails => 'エラーの詳細';
	@override String get copyDetails => '詳細をコピー';
	@override String get copied => 'コピーしました';
	@override String get loading => '読み込み中';
	@override String get actionSucceeded => '完了しました';
	@override String get actionFailed => '失敗しました';
	@override String get loadFailed => '読み込めませんでした';
	@override String get noItems => 'まだ項目がありません';
	@override String get noMoreItems => 'すべて表示しました';
	@override String get pullToRefresh => '引っ張って更新';
	@override String get releaseToRefresh => '離して更新';
	@override String get refreshing => '更新中';
	@override String get refreshComplete => '更新しました';
	@override String get refreshFailed => '更新できませんでした';
	@override String get previous => '前へ';
	@override String get next => '次へ';
	@override String get back => '戻る';
	@override String get more => 'その他';
	@override String get expandNavigation => 'サイドバーを開く';
	@override String get collapseNavigation => 'サイドバーを閉じる';
	@override String get clearText => '入力を消去';
	@override String get search => '検索';
	@override String noResults({required Object query}) => '「${query}」の結果はありません';
	@override String get clearSearch => '検索を消去';
	@override String get dismiss => '閉じる';
	@override String get expandText => 'もっと見る';
	@override String get collapseText => '折りたたむ';
	@override String get showAll => 'すべて表示';
	@override String get copy => 'コピー';
	@override String get clearAll => 'すべて消去';
	@override String get showPassword => 'パスワードを表示';
	@override String get hidePassword => 'パスワードを隠す';
	@override String get chooseDate => '日付を選択';
	@override String get chooseTime => '時刻を選択';
	@override String get increment => '増やす';
	@override String get decrement => '減らす';
	@override String get reorderHandle => '並べ替え';
	@override String get sortAscending => '昇順';
	@override String get sortDescending => '降順';
	@override String get play => '再生';
	@override String get pause => '一時停止';
	@override String get loop => 'ループ再生';
	@override String get live => 'ライブ';
	@override String get mute => 'ミュート';
	@override String get unmute => 'ミュートを解除';
	@override String get fullscreen => '全画面表示';
	@override String get exitFullscreen => '全画面表示を終了';
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '元のサイズに戻す';
	@override String get close => '閉じる';
	@override String get cancel => 'キャンセル';
	@override String get apply => '適用';
	@override String get clear => '消去';
	@override String get choose => '選択';
	@override String get showInFolder => 'フォルダーで表示';
	@override String selectedCount({required Object count}) => '${count}件を選択中';
	@override String pageOf({required Object total, required Object page}) => '${total}ページ中${page}ページ';
	@override String get selectAll => 'すべて選択';
	@override String get done => '完了';
	@override String itemPosition({required Object total, required Object position}) => '${total}件中${position}件目';
	@override String tableDimensions({required Object rows, required Object columns}) => '${rows}行、${columns}列';
	@override String get taskQueued => '待機中';
	@override String get taskRunning => 'ダウンロード中';
	@override String get taskPaused => '一時停止中';
	@override String get taskCompleted => '完了';
	@override String get taskFailed => '失敗';
	@override String get taskCancelled => 'キャンセル済み';
	@override String get remove => '削除';
	@override String get seek => '再生位置';
	@override String showReplies({required Object count}) => '${count}件の返信を表示';
	@override String moreMedia({required Object count}) => 'ほか${count}枚';
	@override String navigationCount({required Object count}) => '${count}件';
	@override String navigationCountOne({required Object count}) => '${count}件';
	@override String navigationProgress({required Object progress}) => '進捗${progress}%';
	@override String get listSeparator => '、';
	@override String retryAfter({required Object seconds}) => '${seconds} 秒後に再試行';
}

// Path: nativeWindow
class _Translations$nativeWindow$ja_JP extends Translations$nativeWindow$en_US {
	_Translations$nativeWindow$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '元に戻す';
	@override String get close => '閉じる';
	@override String get illust => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novel => '小説';
	@override String workFallback({required Object type, required Object id}) => '${type}：${id}';
	@override String workTitle({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}';
	@override String relatedTitle({required Object title}) => '関連作品 · ${title}';
	@override String get user => 'ユーザー';
	@override String userFallback({required Object id}) => 'ユーザー：${id}';
	@override String viewerTitle({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}';
}

// Path: discover
class _Translations$discover$ja_JP extends Translations$discover$en_US {
	_Translations$discover$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Pixiv を検索';
	@override String get history => '検索履歴';
	@override String get viewAll => 'すべて見る';
	@override String get clearHistory => '履歴を削除';
	@override String get deleteHistoryItem => 'この検索履歴を削除';
	@override String get emptyHistory => '検索履歴がここに表示されます';
}

// Path: app
class _Translations$app$ja_JP extends Translations$app$en_US {
	_Translations$app$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'freepiv';
}

// Path: navigation
class _Translations$navigation$ja_JP extends Translations$navigation$en_US {
	_Translations$navigation$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get backToFirst => '最初のページに戻る';
	@override String get home => 'ホーム';
	@override String get search => '検索';
	@override String get newest => '最新';
	@override String get ranking => 'ランキング';
	@override String get me => '自分';
	@override String get settings => '設定';
	@override String get more => 'その他';
	@override String get expand => 'ナビゲーションを展開';
	@override String get collapse => 'ナビゲーションを折りたたむ';
	@override String get downloads => 'ダウンロード';
	@override String get about => 'アプリ情報';
}

// Path: errors
class _Translations$errors$ja_JP extends Translations$errors$en_US {
	_Translations$errors$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get generic => '読み込めませんでした。もう一度お試しください。';
	@override String get connection => '接続を確認して、もう一度お試しください。';
	@override String get session => 'セッションが切れました。再度ログインしてください。';
	@override String get forbidden => 'このコンテンツへのアクセス権がありません。';
	@override String get missing => 'このコンテンツは利用できません。';
}

// Path: common
class _Translations$common$ja_JP extends Translations$common$en_US {
	_Translations$common$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get viewLog => 'ログを表示';
	@override String get apply => '適用';
	@override String get reset => 'リセット';
	@override String get discover => '見つける';
	@override String get back => '戻る';
	@override String get cancel => 'キャンセル';
	@override String get retry => '再試行';
	@override String get send => '送信';
	@override String get filter => '絞り込み';
	@override String get type => '種類';
	@override String get id => 'ID';
	@override String get error => 'エラー';
	@override String get notFound => '見つかりません';
	@override String copy({required Object label}) => '${label}をコピー';
	@override String labelValue({required Object label, required Object value}) => '${label}：${value}';
	@override String errorWithCause({required Object message, required Object cause}) => '${message}：${cause}';
	@override String get errorDetails => 'エラーの詳細';
	@override String get copyDetails => '詳細をコピー';
	@override String get detailsCopied => 'エラーの詳細をコピーしました';
	@override String get refresh => '更新';
}

// Path: refresh
class _Translations$refresh$ja_JP extends Translations$refresh$en_US {
	_Translations$refresh$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get pullToRefresh => '引っ張って更新';
	@override String get releaseToRefresh => '離して更新';
	@override String get refreshing => '更新中';
	@override String get refreshComplete => '更新しました';
	@override String get refreshFailed => '更新に失敗しました';
	@override String get pullToLoadMore => '引っ張ってさらに読み込む';
	@override String get releaseToLoad => '離して読み込む';
	@override String get loading => '読み込み中';
	@override String get loadComplete => '読み込みました';
	@override String get noMoreItems => 'これ以上ありません';
	@override String get loadFailed => '読み込みに失敗しました';
	@override String get lastUpdated => '最終更新 %T';
}

// Path: toast
class _Translations$toast$ja_JP extends Translations$toast$en_US {
	_Translations$toast$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get bookmarkFailed => 'ブックマークに失敗しました';
	@override String get followFailed => 'フォローに失敗しました';
}

// Path: login
class _Translations$login$ja_JP extends Translations$login$en_US {
	_Translations$login$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'ログイン';
	@override String get notSignedIn => 'Pixiv にログインしていません';
	@override String signedInAs({required Object name}) => '${name} としてログイン中';
	@override String get signInToPixiv => 'Pixiv にログイン';
	@override String get signInAgain => '再ログイン';
	@override String get openingBrowser => 'ブラウザを開いています';
	@override String get apiNotInitialized => 'Pixiv API が初期化されていません。';
	@override String get desktopOnly => 'システムブラウザでのログインは現在 Linux、macOS、Windows のみ対応しています。';
	@override String get openedInBrowser => 'システムブラウザで Pixiv ログインを開きました。ログイン後にアプリへ戻ってください。';
	@override String callbackMissingCode({required Object uri}) => 'Pixiv コールバックに code がありません：${uri}';
	@override String get callbackReceived => 'Pixiv コールバックを受信しました。トークンを取得しています。';
	@override String get browserOpenUnsupported => 'この環境ではシステムブラウザを開く処理が実装されていません。';
	@override String browserOpenFailed({required Object browser, required Object output}) => '${browser} でログインリンクを開けませんでした：${output}';
	@override String get proxyHint => 'ネットワークプロキシを使用している場合は、ログイン前にここでプロキシアドレスを設定してください。';
}

// Path: settings
class _Translations$settings$ja_JP extends Translations$settings$en_US {
	_Translations$settings$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override late final _Translations$settings$theme$ja_JP theme = _Translations$settings$theme$ja_JP._(_root);
	@override late final _Translations$settings$language$ja_JP language = _Translations$settings$language$ja_JP._(_root);
	@override late final _Translations$settings$images$ja_JP images = _Translations$settings$images$ja_JP._(_root);
	@override late final _Translations$settings$downloads$ja_JP downloads = _Translations$settings$downloads$ja_JP._(_root);
	@override late final _Translations$settings$proxy$ja_JP proxy = _Translations$settings$proxy$ja_JP._(_root);
	@override late final _Translations$settings$account$ja_JP account = _Translations$settings$account$ja_JP._(_root);
}

// Path: me
class _Translations$me$ja_JP extends Translations$me$en_US {
	_Translations$me$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get profile => 'プロフィール';
	@override String get openProfile => 'プロフィールを開く';
	@override String get following => 'フォロー中';
	@override String get followers => 'フォロワー';
	@override String get mypixiv => 'マイピク';
	@override String get emptyFollowing => 'フォロー中のユーザーはいません';
	@override String get emptyFollowers => 'フォロワーはいません';
	@override String get emptyMypixiv => 'マイピクはいません';
	@override String get about => 'このアプリについて';
	@override String get settings => '設定';
	@override String get watchlist => '追いかけ中のシリーズ';
	@override String get history => '閲覧履歴';
	@override String get editProfile => 'プロフィール編集';
	@override String get workspace => '作業環境';
}

// Path: about
class _Translations$about$ja_JP extends Translations$about$en_US {
	_Translations$about$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'このアプリについて';
	@override String get appName => 'freepiv';
	@override String get subtitle => 'Pixiv コンテンツを閲覧するための軽量クライアントです。現在のバージョン確認、更新チェック、プロジェクトのダウンロードページへの移動ができます。';
	@override String get project => 'プロジェクト';
	@override String get projectPage => 'プロジェクトページ';
	@override String get releasePage => 'リリースページ';
	@override String get versionInfo => 'バージョン情報';
	@override String get appVersion => 'アプリバージョン';
	@override String get latestVersion => '最新バージョン';
	@override String currentVersion({required Object version, required Object buildNumber}) => '現在のバージョン ${version}+${buildNumber}';
	@override String get noCachedUpdate => '利用可能な更新はありません';
	@override String get loading => '読み込み中';
	@override String get community => 'コミュニティ';
	@override String get telegram => 'Telegram';
	@override String get discord => 'Discord';
	@override String get checkUpdate => '更新を確認';
	@override String get checkingUpdateShort => '確認中';
	@override String get checkingUpdate => '更新を確認しています';
	@override String get noUpdate => '現在のバージョンは最新です';
	@override String updateAvailable({required Object version, required Object buildNumber}) => '新しいバージョンがあります: ${version}+${buildNumber}';
	@override String get checkUpdateFailed => '更新の確認に失敗しました';
	@override String get downloadPage => 'ダウンロードページ';
	@override String get downloadAssetUnavailable => 'このプラットフォームに合うダウンロード項目が見つかりません。リリースページを開きます。';
	@override String get openDownloadFailed => 'ダウンロードページを開けませんでした';
	@override String get openLinkFailed => 'リンクを開けませんでした';
	@override String latestValue({required Object version, required Object buildNumber}) => '最新: ${version}+${buildNumber}';
	@override String get downloadUpdate => 'ダウンロード';
	@override String downloadingUpdate({required Object version, required Object buildNumber}) => '${version}+${buildNumber} をダウンロード中';
	@override String get reconnectingUpdate => '接続が切れたため再接続中';
	@override String updateReady({required Object version, required Object buildNumber}) => '${version}+${buildNumber} をインストールできます';
	@override String get restartToUpdate => '再起動して更新';
	@override String get restartingToUpdate => '更新のため再起動しています';
	@override String get downloadUpdateFailed => '更新をダウンロードできませんでした';
	@override String get installUpdateFailed => '更新をインストールできませんでした';
	@override String get updateUntrusted => '更新を検証できなかったため、更新を拒否しました';
	@override String get viewUpdate => '表示';
	@override String get restartWithDownloadsTitle => 'ダウンロードが完了していません。再起動しますか？';
	@override String restartWithDownloadsMessage({required Object count}) => '未完了のダウンロード: ${count} 件。再起動すると中断されますが、ダウンロードページで再試行できます。';
	@override String get restartAnyway => '再起動する';
	@override String get installUpdate => 'インストール';
	@override String get confirmInstall => 'システムの画面でインストールを確認してください';
	@override String get allowInstalls => 'システムの設定で freepiv にアプリのインストールを許可してから、もう一度「インストール」をタップしてください';
	@override String get installWithDownloadsTitle => 'ダウンロードが完了していません。インストールしますか？';
	@override String installWithDownloadsMessage({required Object count}) => '未完了のダウンロード: ${count} 件。インストールするとアプリが終了し、ダウンロードは中断されますが、ダウンロードページで再試行できます。';
	@override String get installAnyway => 'インストールする';
	@override String get getInstaller => '自動更新に対応した版を入手';
	@override String get getInstallerHint => 'インストールするとアプリ内で更新できます。アカウント、設定、履歴は引き継がれます。';
}

// Path: home
class _Translations$home$ja_JP extends Translations$home$en_US {
	_Translations$home$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => 'おすすめはまだありません';
	@override String get emptyMessage => '下に引っ張るとおすすめを再取得できます。';
	@override String get rankings => 'ランキング';
	@override String get seeMore => 'もっと見る';
	@override String get recommended => 'おすすめ';
	@override String get illustrations => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novels => '小説';
	@override String get users => 'ユーザー';
}

// Path: ranking
class _Translations$ranking$ja_JP extends Translations$ranking$en_US {
	_Translations$ranking$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => 'ランキング作品はまだありません';
	@override String get emptyMessage => '下に引っ張るとランキングを再取得できます。';
	@override late final _Translations$ranking$date$ja_JP date = _Translations$ranking$date$ja_JP._(_root);
	@override late final _Translations$ranking$types$ja_JP types = _Translations$ranking$types$ja_JP._(_root);
	@override late final _Translations$ranking$modes$ja_JP modes = _Translations$ranking$modes$ja_JP._(_root);
	@override String get r18Section => 'R-18';
}

// Path: search
class _Translations$search$ja_JP extends Translations$search$en_US {
	_Translations$search$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get placeholder => 'タグ、作品 ID、ユーザー ID を検索';
	@override String get submit => '検索';
	@override String get trendingTags => '人気タグ';
	@override String get emptyTrendingTitle => '人気タグはありません';
	@override String get emptyTrendingMessage => '下に引っ張ると人気タグを再取得できます。';
	@override String get noSuggestions => '候補はありません';
	@override late final _Translations$search$filters$ja_JP filters = _Translations$search$filters$ja_JP._(_root);
	@override late final _Translations$search$type$ja_JP type = _Translations$search$type$ja_JP._(_root);
	@override late final _Translations$search$sort$ja_JP sort = _Translations$search$sort$ja_JP._(_root);
	@override late final _Translations$search$target$ja_JP target = _Translations$search$target$ja_JP._(_root);
	@override late final _Translations$search$contentType$ja_JP contentType = _Translations$search$contentType$ja_JP._(_root);
	@override late final _Translations$search$ratio$ja_JP ratio = _Translations$search$ratio$ja_JP._(_root);
	@override late final _Translations$search$size$ja_JP size = _Translations$search$size$ja_JP._(_root);
	@override late final _Translations$search$date$ja_JP date = _Translations$search$date$ja_JP._(_root);
	@override late final _Translations$search$bookmarks$ja_JP bookmarks = _Translations$search$bookmarks$ja_JP._(_root);
	@override late final _Translations$search$direct$ja_JP direct = _Translations$search$direct$ja_JP._(_root);
	@override late final _Translations$search$empty$ja_JP empty = _Translations$search$empty$ja_JP._(_root);
}

// Path: user
class _Translations$user$ja_JP extends Translations$user$en_US {
	_Translations$user$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get noPublicWorks => '公開作品はありません';
	@override late final _Translations$user$tabs$ja_JP tabs = _Translations$user$tabs$ja_JP._(_root);
	@override late final _Translations$user$related$ja_JP related = _Translations$user$related$ja_JP._(_root);
	@override late final _Translations$user$stats$ja_JP stats = _Translations$user$stats$ja_JP._(_root);
	@override late final _Translations$user$bookmarks$ja_JP bookmarks = _Translations$user$bookmarks$ja_JP._(_root);
	@override late final _Translations$user$empty$ja_JP empty = _Translations$user$empty$ja_JP._(_root);
	@override late final _Translations$user$profile$ja_JP profile = _Translations$user$profile$ja_JP._(_root);
	@override late final _Translations$user$meta$ja_JP meta = _Translations$user$meta$ja_JP._(_root);
	@override late final _Translations$user$error$ja_JP error = _Translations$user$error$ja_JP._(_root);
}

// Path: newest
class _Translations$newest$ja_JP extends Translations$newest$en_US {
	_Translations$newest$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override late final _Translations$newest$audience$ja_JP audience = _Translations$newest$audience$ja_JP._(_root);
	@override late final _Translations$newest$workType$ja_JP workType = _Translations$newest$workType$ja_JP._(_root);
	@override late final _Translations$newest$followScope$ja_JP followScope = _Translations$newest$followScope$ja_JP._(_root);
	@override String get emptyTitle => '最新作品はありません';
	@override String compactFilter({required Object workType, required Object scope}) => '${workType} · ${scope}';
	@override String novelChars({required Object count}) => '${count} 文字';
	@override String novelPages({required Object count}) => '${count} ページ';
	@override late final _Translations$newest$empty$ja_JP empty = _Translations$newest$empty$ja_JP._(_root);
}

// Path: illust
class _Translations$illust$ja_JP extends Translations$illust$en_US {
	_Translations$illust$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get pageJump => 'ページへ移動';
	@override late final _Translations$illust$contextMenu$ja_JP contextMenu = _Translations$illust$contextMenu$ja_JP._(_root);
	@override late final _Translations$illust$imageLabels$ja_JP imageLabels = _Translations$illust$imageLabels$ja_JP._(_root);
	@override late final _Translations$illust$toast$ja_JP toast = _Translations$illust$toast$ja_JP._(_root);
	@override late final _Translations$illust$tooltip$ja_JP tooltip = _Translations$illust$tooltip$ja_JP._(_root);
	@override late final _Translations$illust$section$ja_JP section = _Translations$illust$section$ja_JP._(_root);
	@override late final _Translations$illust$metadata$ja_JP metadata = _Translations$illust$metadata$ja_JP._(_root);
	@override late final _Translations$illust$badge$ja_JP badge = _Translations$illust$badge$ja_JP._(_root);
	@override late final _Translations$illust$stats$ja_JP stats = _Translations$illust$stats$ja_JP._(_root);
	@override late final _Translations$illust$tags$ja_JP tags = _Translations$illust$tags$ja_JP._(_root);
	@override late final _Translations$illust$comments$ja_JP comments = _Translations$illust$comments$ja_JP._(_root);
	@override late final _Translations$illust$works$ja_JP works = _Translations$illust$works$ja_JP._(_root);
	@override late final _Translations$illust$related$ja_JP related = _Translations$illust$related$ja_JP._(_root);
}

// Path: novel
class _Translations$novel$ja_JP extends Translations$novel$en_US {
	_Translations$novel$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override late final _Translations$novel$detail$ja_JP detail = _Translations$novel$detail$ja_JP._(_root);
	@override late final _Translations$novel$reader$ja_JP reader = _Translations$novel$reader$ja_JP._(_root);
}

// Path: follow
class _Translations$follow$ja_JP extends Translations$follow$en_US {
	_Translations$follow$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get tooltipFollow => 'ユーザーをフォロー';
	@override String get tooltipUnfollow => 'フォロー解除';
	@override String get followed => 'フォロー中';
	@override String get follow => 'フォロー';
	@override String get restrictTitle => 'フォローの公開範囲';
}

// Path: richText
class _Translations$richText$ja_JP extends Translations$richText$en_US {
	_Translations$richText$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String twitterUser({required Object username}) => 'Twitter：${username}';
	@override String illustId({required Object id}) => 'イラスト ID：${id}';
	@override String userId({required Object id}) => 'ユーザー ID：${id}';
}

// Path: fanbox
class _Translations$fanbox$ja_JP extends Translations$fanbox$en_US {
	_Translations$fanbox$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get accountConnected => 'ログイン済み';
	@override String get updateSession => 'Cookie を更新';
	@override String get title => 'FANBOX';
	@override String get home => 'フォロー中の投稿';
	@override String get feedGroup => 'フィード';
	@override String get supporting => '支援中の投稿';
	@override String get following => 'フォロー中';
	@override String get recommended => 'クリエイターを探す';
	@override String get pixiv => 'Pixiv のフォロー';
	@override String get plans => '支援中のプラン';
	@override String get searchCreators => 'クリエイター';
	@override String get searchTags => 'タグ';
	@override String get notices => '通知';
	@override String get messages => 'メッセージ';
	@override String get bookmarks => '保存した投稿';
	@override String get login => 'FANBOX にログイン';
	@override String get cookieHint => 'FANBOXSESSID の値または FANBOXSESSID=値を貼り付け';
	@override String get importSession => 'ログインファイルを読み込む';
	@override String get openWebsite => 'FANBOX を開く';
	@override String get loginHelp => 'ブラウザでログインし、開発者ツール → Application → Cookies から FANBOXSESSID をコピーしてください。Pixiv とは別のログインです。';
	@override String get logout => 'ログアウト';
	@override String get empty => 'まだありません';
	@override String get loadMore => 'もっと見る';
	@override String get searchHint => 'クリエイター名、ID またはタグ';
	@override String get creatorId => 'ID でクリエイターを開く';
	@override String get posts => '投稿';
	@override String get creatorPlans => 'クリエイターのプラン';
	@override String restricted({required Object fee}) => '月額 ¥${fee} 以上の支援で閲覧可能';
	@override String get free => '全体公開';
	@override String get readable => '閲覧できます';
	@override String get viewPlans => '支援プランを見る';
	@override String monthlyFee({required Object fee}) => '月額 ¥${fee}';
	@override String get supportOnWebsite => 'FANBOX でプランを見る';
	@override String get follow => 'フォロー';
	@override String get unfollow => 'フォロー解除';
	@override String get like => 'いいね';
	@override String get liked => 'いいね済み';
	@override String get comments => 'コメント';
	@override String get reply => '返信';
	@override String get commentHint => 'コメントを入力';
	@override String get deleteComment => 'コメントを削除';
	@override String get deleteConfirm => 'このコメントを削除しますか？';
	@override String get send => '送信';
	@override String get save => '投稿を保存';
	@override String get saved => '保存済み';
	@override String get download => 'ダウンロード';
	@override String get downloadAll => 'メディアをすべて保存';
	@override String get downloadCreator => '投稿を一括ダウンロード';
	@override String get fanCard => 'ファンカード';
	@override String get previous => '前の投稿';
	@override String get next => '次の投稿';
	@override String get unknown => '未対応の形式です。元の投稿を開いてください。';
	@override String get openOriginal => '元の投稿を開く';
	@override String get openLink => 'リンクを開く';
	@override String get sessionExpired => 'FANBOX セッションが無効か期限切れです。再ログインしてください。';
	@override String get requestFailed => 'FANBOX を読み込めません。接続を確認して再試行してください。';
	@override String get accessDenied => 'FANBOX がリクエストを拒否しました。閲覧権限を確認するかサイトを開いてください。';
	@override String get environmentBlocked => 'FANBOX が現在の環境からのリクエストを拒否しました。ネットワークやプロキシが原因の可能性があります。';
	@override String get signInAgainRequired => 'この投稿を開くには、アプリでもう一度 FANBOX にログインする必要があります。FANBOX の公式ページでも読めます。閲覧権限がないという意味ではありません。';
	@override String get signInAgain => 'もう一度ログイン';
	@override String get readOnWebsite => 'FANBOX のページで読む';
	@override String get readOnWebsiteHelp => 'FANBOX の公式ページです。ページ側のログイン状態を使い、このブラウザの確認を求められることがあります。';
	@override String get postRefused => 'この投稿を開けませんでした';
	@override String get plansUnlocking => 'この投稿を閲覧できるプラン';
	@override String get plansLower => 'この投稿を閲覧できないプラン';
	@override String noPlanUnlocks({required Object fee}) => '現在、月額 ¥${fee} 以上のプランはありません';
	@override String postId({required Object id}) => '投稿 ${id}';
	@override String get removeSaved => '保存から削除';
	@override String get removeSavedConfirm => 'この投稿を保存した投稿から削除しますか？';
	@override String get rateLimited => 'リクエストが多すぎます。しばらくお待ちください。';
	@override String get loginFailed => 'セッションを確認できません。Cookie とプロキシ設定を確認してください。';
	@override String get working => '処理中';
	@override String get cancel => 'キャンセル';
	@override String get retry => '再試行';
	@override String get done => '完了';
	@override String get newNotice => '未読';
	@override String get unknownNotice => 'FANBOX のお知らせ';
	@override String get chooseFolder => '保存先を選択';
	@override String get unsupportedUrl => 'このリンクは開けません。';
	@override String get restrictedInfo => '投稿カードは表示されますが、本文の閲覧には条件を満たす支援が必要です。';
	@override String get noPlans => 'プランがありません';
	@override String get downloadPreparing => '閲覧可能な投稿を収集中';
	@override String downloadQueued({required Object count}) => '${count} 件のファイルをダウンロードキューに追加しました';
	@override String get downloadNothingNew => 'これらのファイルはすべてダウンロード待ちです';
	@override String get browserLogin => 'ブラウザーでログイン';
	@override String get manualLogin => 'Cookie を手動で入力';
	@override String get browserHelp => '公式ページでログインしてください。セッションの確認後、このウィンドウは自動的に閉じます。';
	@override String get browserCheck => 'ログインしました';
	@override String get browserCheckFailed => '確認に失敗しました。「ログインしました」で再試行してください。';
	@override String get browserUnavailable => 'ログインページを開くか読み取ることができません。再試行するか Cookie を手動入力してください。';
	@override String get browserProxyUnsupported => 'このブラウザーは設定されたプロキシを使用できません。対応する HTTP/SOCKS5 プロキシ、システムプロキシ、または Cookie の手動入力を使用してください。';
	@override String get browserCleanupFailed => 'ログアウトしましたが、ブラウザーデータを削除できませんでした。次回のログイン前に再試行します。';
	@override String get browserTimedOut => 'ログインがタイムアウトしました。ウィンドウを閉じてやり直してください。';
	@override String get browserBusy => '別のログインウィンドウを終了中です。しばらくしてから再試行してください。';
	@override String get runtimeTitle => 'ログイン用コンポーネントのインストール';
	@override String get runtimeMissing => 'WebView2 Runtime がないか、利用できません。インストール後、再確認してください。';
	@override String get runtimeInstall => 'Microsoft から WebView2 を入手';
	@override String get runtimeHelp => 'Microsoft のサイトで Evergreen Runtime を選択してください。オンラインインストールに失敗した場合はスタンドアロン版を利用できます。他のアプリ機能には影響しません。';
	@override String get runtimeRecheck => '再確認';
}

// Path: pixivision
class _Translations$pixivision$ja_JP extends Translations$pixivision$en_US {
	_Translations$pixivision$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'pixivision';
	@override String get searchHint => 'pixivision を検索';
	@override String get latest => '新着';
	@override String get ranking => '月間ランキング';
	@override String get recommended => 'おすすめ';
	@override String get tags => 'タグ';
	@override String get allCategories => 'すべてのカテゴリ';
	@override String get empty => '記事がありません';
	@override String get requestFailed => '読み込みに失敗しました。再試行してください。';
	@override String get loadMore => 'もっと見る';
	@override String get openOriginal => '元の記事を開く';
	@override String get openFailed => 'リンクを開けません';
	@override String get translations => '他の言語';
	@override String get previous => '前の記事';
	@override String get next => '次の記事';
	@override String get unsupported => 'このコンテンツは元の記事でご覧いただけます。';
	@override String userId({required Object id}) => 'User ID: ${id}';
	@override String userName({required Object name}) => 'ユーザー: ${name}';
}

// Path: artworkCard
class _Translations$artworkCard$ja_JP extends Translations$artworkCard$en_US {
	_Translations$artworkCard$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get ai => 'AI';
	@override String get ugoira => 'うごイラ';
	@override String semantics({required Object title, required Object author}) => '${title}（${author}）';
	@override String menuHeader({required Object title, required Object author}) => '${title} · ${author}';
	@override String get openAuthor => '作者を開く';
}

// Path: illustDetail
class _Translations$illustDetail$ja_JP extends Translations$illustDetail$en_US {
	_Translations$illustDetail$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get downloadGif => 'GIF をダウンロード';
	@override String get copyGif => 'GIF をコピー';
	@override String get pause => '一時停止';
	@override late final _Translations$illustDetail$ugoira$ja_JP ugoira = _Translations$illustDetail$ugoira$ja_JP._(_root);
	@override String bookmarkCount({required Object count}) => 'ブックマーク ${count}';
	@override String get copyId => 'ID をコピー';
	@override String views({required Object count}) => '閲覧 ${count}';
	@override String pages({required Object count}) => '${count} ページ';
	@override String get copyTag => 'タグをコピー';
	@override String allComments({required Object count}) => 'コメント ${count} 件をすべて見る';
	@override String get moreRelated => 'もっと見る';
	@override String get missing => '作品が存在しないか、閲覧できません';
}

// Path: viewer
class _Translations$viewer$ja_JP extends Translations$viewer$en_US {
	_Translations$viewer$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String counter({required Object page, required Object total}) => '${page} / ${total}';
	@override String counterLabel({required Object total, required Object page}) => '${total} 枚中 ${page} 枚目';
	@override String get loading => '元画像を読み込み中';
}

// Path: userPage
class _Translations$userPage$ja_JP extends Translations$userPage$en_US {
	_Translations$userPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get copyLink => 'プロフィールのリンクをコピー';
	@override String get linkCopied => 'リンクをコピーしました';
	@override String get openInBrowser => 'ブラウザで開く';
	@override String get copyBio => '自己紹介をコピー';
	@override String get bioCopied => '自己紹介をコピーしました';
	@override String get copyFailed => 'コピーできませんでした';
	@override String get openFailed => 'リンクを開けませんでした';
}

// Path: novelDetail
class _Translations$novelDetail$ja_JP extends Translations$novelDetail$en_US {
	_Translations$novelDetail$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get missing => '小説が存在しないか、閲覧できません';
	@override String get bookmark => 'ブックマーク';
	@override String get bookmarked => 'ブックマーク済み';
	@override String bookmarks({required Object count}) => 'ブックマーク ${count}';
	@override String get related => '関連小説';
	@override String get noRelated => '関連小説はありません';
	@override String get authorNovels => '作者のほかの小説';
	@override String get original => 'オリジナル';
	@override String readingTime({required Object minutes}) => '約 ${minutes} 分';
	@override String readingTimeHours({required Object hours, required Object minutes}) => '約 ${hours} 時間 ${minutes} 分';
	@override String readingTimeWholeHours({required Object hours}) => '約 ${hours} 時間';
	@override String get factPublished => '公開日';
	@override String chapterCount({required Object count}) => '${count} 章';
	@override String sectionCount({required Object count}) => '${count} セクション';
	@override String views({required Object count}) => '閲覧 ${count}';
	@override String partOf({required Object part, required Object total}) => '第 ${part} 話 / 全 ${total} 話';
	@override String get previousPart => '前の話';
	@override String get nextPart => '次の話';
	@override String get partsBetween => '間の話';
	@override String allParts({required Object count}) => '全 ${count} 話を見る';
	@override String get seriesFailed => 'シリーズを読み込めませんでした';
}

// Path: commentsPage
class _Translations$commentsPage$ja_JP extends Translations$commentsPage$en_US {
	_Translations$commentsPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get empty => 'まだコメントはありません。最初のコメントを書きましょう';
}

// Path: searchPage
class _Translations$searchPage$ja_JP extends Translations$searchPage$en_US {
	_Translations$searchPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get minWidth => '最小の幅';
	@override String get minHeight => '最小の高さ';
	@override String get clearFilters => '絞り込みを解除';
	@override String get noUserFilters => 'ユーザー検索には絞り込みがありません';
}

// Path: downloadsPage
class _Translations$downloadsPage$ja_JP extends Translations$downloadsPage$en_US {
	_Translations$downloadsPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get all => 'すべて';
	@override String get unfinished => '未完了';
	@override String get nothingUnfinished => '未完了のダウンロードはありません';
	@override String get nothingDone => 'まだダウンロードしていません';
	@override String failedGroup({required Object count}) => '失敗 ${count} 件';
}

// Path: loginPage
class _Translations$loginPage$ja_JP extends Translations$loginPage$en_US {
	_Translations$loginPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get intro => 'ブラウザで pixiv アカウントにログインしてから、ここに戻ってください';
	@override String get signIn => 'ブラウザでログイン';
	@override String get waiting => 'ブラウザでログインを完了してください';
	@override String get reopen => 'ブラウザをもう一度開く';
}

// Path: fanboxPage
class _Translations$fanboxPage$ja_JP extends Translations$fanboxPage$en_US {
	_Translations$fanboxPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get groupFeed => 'フィード';
	@override String get groupDiscover => '見つける';
	@override String get groupMine => 'マイページ';
	@override late final _Translations$fanboxPage$shortTitles$ja_JP shortTitles = _Translations$fanboxPage$shortTitles$ja_JP._(_root);
	@override String get searchPlaceholder => 'FANBOX を検索';
	@override String openPost({required Object id}) => '投稿 ${id} を開く';
	@override String openCreator({required Object id}) => 'クリエイター @${id} を開く';
	@override String get creatorMissing => 'このクリエイターは存在しません';
	@override String get postMissing => '投稿が存在しないか、削除されています';
	@override String searchCreators({required Object query}) => 'クリエイターを「${query}」で検索';
	@override String searchTags({required Object query}) => 'タグを「${query}」で検索';
	@override String get accountSettings => 'FANBOX アカウント設定';
	@override String get localOnly => '保存した投稿はこの端末にのみ残ります';
	@override String get creatorPage => 'クリエイターを開く';
	@override String get noComments => 'コメントはまだありません';
	@override String get collecting => '投稿を収集中';
}

// Path: discoverPage
class _Translations$discoverPage$ja_JP extends Translations$discoverPage$en_US {
	_Translations$discoverPage$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get noArticles => '現在記事はありません';
}

// Path: privacy
class _Translations$privacy$ja_JP extends Translations$privacy$en_US {
	_Translations$privacy$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get label => '公開範囲';
	@override String get public => '公開';
	@override String get private => '非公開';
}

// Path: bookmarkOptions
class _Translations$bookmarkOptions$ja_JP extends Translations$bookmarkOptions$en_US {
	_Translations$bookmarkOptions$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'ブックマーク設定';
	@override String get tags => 'タグ';
	@override String get addTag => 'タグを入力して Enter';
	@override String get noTags => '選べるタグはまだありません';
	@override String get remove => 'ブックマークを解除';
	@override String get save => '保存';
	@override String get failed => 'ブックマークを保存できませんでした';
	@override String get loadFailed => 'ブックマーク情報を読み込めませんでした';
}

// Path: series
class _Translations$series$ja_JP extends Translations$series$en_US {
	_Translations$series$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'シリーズ';
	@override String link({required Object title}) => 'シリーズ · ${title}';
	@override String episodes({required Object count}) => '全${count}話';
	@override String get concluded => '完結';
	@override String get ongoing => '連載中';
	@override String get watch => '追いかける';
	@override String get watching => '追いかけ中';
	@override String get watchFailed => '追いかけ設定を変更できませんでした';
	@override String get startFromFirst => '第1話から読む';
	@override String get empty => 'このシリーズにはまだ作品がありません';
}

// Path: history
class _Translations$history$ja_JP extends Translations$history$en_US {
	_Translations$history$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '閲覧履歴';
	@override String get record => '閲覧履歴を記録';
	@override String get limit => '保存件数の上限';
	@override String get illustrations => 'イラスト・マンガ';
	@override String get novels => '小説';
	@override String get localOnly => 'この端末にのみ保存されます';
	@override String get empty => '閲覧履歴はまだありません';
	@override String get open => '開く';
	@override String get remove => '閲覧履歴から削除';
	@override String get clear => '閲覧履歴を消去';
	@override String get clearMessage => 'この端末にあるこのアカウントの閲覧履歴を消去します。小説の読書位置は残ります。元に戻せません。';
	@override String get clearConfirm => '消去';
	@override String get lowerLimitTitle => '上限を下げますか？';
	@override String lowerLimitMessage({required Object count}) => 'このアカウントの閲覧履歴の古い順に ${count} 件を削除します。元に戻せません。';
	@override String get lowerLimitConfirm => '削除';
	@override String get limitScope => 'このアカウントのみ';
	@override String get resetProgress => '読書位置をリセット';
	@override String get resetProgressMessage => 'この端末にあるこのアカウントの、各小説の読書位置を消去します。閲覧履歴は残ります。元に戻せません。';
	@override String get resetProgressConfirm => 'リセット';
}

// Path: block
class _Translations$block$ja_JP extends Translations$block$en_US {
	_Translations$block$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'ブロック';
	@override String get localOnly => 'この端末だけに適用され、pixiv アカウントには影響しません';
	@override String get tags => 'タグ';
	@override String get users => 'ユーザー';
	@override String get addTag => 'タグを追加';
	@override String get tagName => 'タグ名';
	@override String get tagPlaceholder => 'タグ名をそのまま入力';
	@override String get emptyTags => 'ブロックしているタグはありません';
	@override String get emptyUsers => 'ブロックしているユーザーはいません。作者ページや作品のメニューから追加できます';
	@override String remove({required Object name}) => '${name} のブロックを解除';
	@override String get tagExists => 'このタグはすでにブロックしています';
	@override String get add => '追加';
	@override String get tagRequired => 'タグを入力してください';
	@override String get blockUser => 'このユーザーをブロック';
	@override String get unblockUser => 'このユーザーのブロックを解除';
	@override String get blockTag => 'このタグをブロック';
	@override String confirmTitle({required Object name}) => '${name} をブロックしますか？';
	@override String confirmMessage({required Object name}) => '${name} の作品は、この端末のおすすめ・新着・ランキング・検索結果に表示されなくなります。設定からいつでも解除できます。';
	@override String get confirm => 'ブロック';
	@override String blocked({required Object name}) => '${name} をブロックしました';
	@override String unblocked({required Object name}) => '${name} のブロックを解除しました';
	@override String get undo => '元に戻す';
}

// Path: watchlist
class _Translations$watchlist$ja_JP extends Translations$watchlist$en_US {
	_Translations$watchlist$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '追いかけ中のシリーズ';
	@override String get manga => 'マンガ';
	@override String get novels => '小説';
	@override String get emptyManga => '追いかけ中のマンガはありません';
	@override String get emptyNovels => '追いかけ中の小説はありません';
	@override String get unavailable => 'このシリーズは表示できません';
	@override String updated({required Object date}) => '${date} 更新';
}

// Path: profileEdit
class _Translations$profileEdit$ja_JP extends Translations$profileEdit$en_US {
	_Translations$profileEdit$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'プロフィール編集';
	@override String get name => 'ニックネーム';
	@override String get nameRequired => 'ニックネームを入力してください';
	@override String get gender => '性別';
	@override String get genderUnknown => '未設定';
	@override String get genderMale => '男性';
	@override String get genderFemale => '女性';
	@override String get birthday => '誕生日';
	@override String get notSet => '未設定';
	@override String get region => '地域';
	@override String get country => '国';
	@override String get job => '職業';
	@override String get website => 'ウェブサイト';
	@override String get twitter => 'Twitter';
	@override String get bio => '自己紹介';
	@override String get save => '保存';
	@override String get saved => '保存しました';
	@override String get failed => '保存できませんでした';
	@override String get discardTitle => '変更を破棄しますか？';
	@override String get discardMessage => '変更はまだ保存されていません。';
	@override String get discard => '破棄';
	@override String get keepEditing => '編集を続ける';
	@override String get avatar => 'プロフィール画像';
	@override String get avatarChange => '画像を変更';
	@override String get avatarHint => 'JPEG / PNG / WebP、30 MB まで';
	@override String get avatarWorking => '画像を準備しています';
	@override String get avatarChanged => '変更済み。保存すると反映されます';
	@override String get avatarPickAgain => '選び直す';
	@override String get avatarUndo => '変更を取り消す';
	@override String get avatarTooLarge => '画像が 30 MB を超えています';
	@override String get avatarUnreadable => '画像を読み込めません';
	@override String get avatarPrepareFailed => '画像を処理できません';
	@override String get cropTitle => 'プロフィール画像を切り抜く';
	@override String get cropZoom => 'ズーム';
	@override String get cropDone => '完了';
}

// Path: workspaceEdit
class _Translations$workspaceEdit$ja_JP extends Translations$workspaceEdit$en_US {
	_Translations$workspaceEdit$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '作業環境';
	@override String get pc => 'コンピュータ';
	@override String get monitor => 'モニター';
	@override String get tool => 'ソフト';
	@override String get scanner => 'スキャナー';
	@override String get tablet => 'タブレット';
	@override String get mouse => 'マウス';
	@override String get printer => 'プリンター';
	@override String get desktop => '机の上にあるもの';
	@override String get music => '作業中の音楽';
	@override String get desk => '机';
	@override String get chair => '椅子';
	@override String get comment => 'その他';
}

// Path: settings.theme
class _Translations$settings$theme$ja_JP extends Translations$settings$theme$en_US {
	_Translations$settings$theme$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '外観';
	@override String get displayMode => '表示モード';
	@override String get tone => '色調';
	@override String get neutral => 'ニュートラル';
	@override String get cool => 'クール';
	@override String get warm => 'ウォーム';
	@override String get systemNeutralHint => 'システム設定ではニュートラルを使用します';
	@override String get lightAccent => 'ライトのアクセント色';
	@override String get darkAccent => 'ダークのアクセント色';
	@override String get systemEditingLight => '現在、システムのライト用アクセント色を編集しています';
	@override String get systemEditingDark => '現在、システムのダーク用アクセント色を編集しています';
	@override String get presetPink => '標準のピンク';
	@override String get presetBlue => 'ブルー';
	@override String get presetTeal => 'ティール';
	@override String get presetViolet => 'バイオレット';
	@override String get presetAmber => 'アンバー';
	@override String get presetOrange => 'オレンジ';
	@override String get custom => 'カスタム';
	@override String get defaultAccent => '標準のピンク';
	@override String get restoreDefault => '標準のピンクに戻す';
	@override String get editLightAccent => 'ライトのカスタム色';
	@override String get editDarkAccent => 'ダークのカスタム色';
	@override String get hue => '色相';
	@override String get saturation => '彩度';
	@override String get value => '明度';
	@override String get hex => 'HEX カラー';
	@override String get invalidHex => '6桁のHEXカラーを入力してください';
	@override String get preview => 'プレビュー';
	@override String get previewButton => 'ボタン';
	@override String get rejectedLight => 'この色はライト背景に近すぎます。別の色を選んでください。';
	@override String get rejectedDark => 'この色はダーク背景に近すぎます。別の色を選んでください。';
	@override String get weakContrast => '一部の背景ではこの色が見分けにくい場合があります。';
	@override String get applyAnyway => 'このまま適用';
	@override String get useDefault => '標準のピンクを使用';
	@override String get saving => '保存中';
	@override String get saveFailed => '外観を保存できませんでした。再試行してください。';
	@override String get unsaved => '外観の変更はまだ保存されていません。';
	@override String get system => '自動';
	@override String get light => 'ライト';
	@override String get dark => 'ダーク';
	@override String get background => '背景';
	@override String get ambientBlur => '環境ぼかし';
	@override String get mica => 'マイカ';
	@override String get backgroundOff => 'オフ';
	@override String get backgroundIntensity => '強さ';
	@override String get systemTransparencyReduced => 'システムで透明度を下げています';
}

// Path: settings.language
class _Translations$settings$language$ja_JP extends Translations$settings$language$en_US {
	_Translations$settings$language$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '言語';
	@override String get systemDefault => 'システム設定';
}

// Path: settings.images
class _Translations$settings$images$ja_JP extends Translations$settings$images$en_US {
	_Translations$settings$images$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '画像';
	@override String get previewQuality => 'プレビュー品質';
	@override String get viewerQuality => '表示品質';
	@override String get medium => '中';
	@override String get large => '大';
	@override String get original => 'オリジナル';
}

// Path: settings.downloads
class _Translations$settings$downloads$ja_JP extends Translations$settings$downloads$en_US {
	_Translations$settings$downloads$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'ダウンロード';
	@override String get savePath => '保存先';
	@override String get chooseFolder => 'フォルダーを選択';
	@override String get dialogTitle => 'ダウンロード保存先';
	@override String get defaultPath => '既定';
	@override String get customPath => 'カスタム';
	@override String get systemDownloadsFolder => 'システムのダウンロードフォルダー';
	@override String get noFolderSelected => 'フォルダーが選択されていません';
	@override String directorySet({required Object path}) => 'ダウンロード先を設定しました：${path}';
	@override String get directoryUnavailable => 'ダウンロード先を使用できません';
	@override String get maxConcurrentDownloads => '最大同時ダウンロード数';
	@override String maxConcurrentDownloadsSubtitle({required Object count}) => '同時に最大 ${count} 件をダウンロードします。後続のタスクはキューで待機します。';
	@override String get tasksTitle => 'ダウンロードタスク';
	@override String get openTasks => 'ダウンロードタスク';
	@override String get openTasksSubtitle => '進捗、失敗、保存済みファイルを確認';
	@override String get noTasks => 'ダウンロードタスクはありません';
	@override String get noTasksMessage => 'ダウンロードした画像がここに表示されます。';
	@override String get active => '進行中';
	@override String get saved => '保存済み';
	@override String get failed => '失敗';
	@override String get downloading => 'ダウンロード中';
	@override String get needsAttention => '確認が必要';
	@override String get completed => '完了';
	@override String get queued => '待機中';
	@override String get running => 'ダウンロード中';
	@override String get paused => '一時停止';
	@override String get downloaded => 'ダウンロード済み';
	@override String get cancelled => 'キャンセル済み';
	@override String get savePending => '保存待ち';
	@override String get saving => '保存中';
	@override String get saveFailed => '保存失敗';
	@override String get retrySave => '保存を再試行';
	@override String get cancel => 'キャンセル';
	@override String get deleteTask => 'タスクを削除';
	@override String get sync => '同期';
	@override String get retryFailed => '失敗したタスクをすべて再試行';
	@override String get clearCompleted => '完了したタスクを消去';
	@override String get syncFailed => 'ダウンロード状態の同期に失敗しました';
	@override String get actionFailed => 'ダウンロード操作に失敗しました';
	@override String get collapse => '折りたたむ';
	@override String get viewAll => 'すべてのダウンロードを見る';
	@override String badgeFailures({required Object count}) => '失敗したダウンロード：${count}';
	@override String badgeActive({required Object count}) => '進行中のダウンロード：${count}';
	@override String filesProgress({required Object done, required Object total}) => '${done} / ${total} ファイル';
	@override String filesFailed({required Object count}) => '${count} 件失敗';
	@override String get files => 'ファイル';
	@override String collectingPosts({required Object count}) => '投稿を収集中 · ${count} 件読み込み済み';
	@override String moreItems({required Object count}) => 'ほか ${count} 件';
	@override String showAll({required Object count}) => '${count} 件すべて表示';
	@override String get open => '開く';
	@override String get showInFolder => 'フォルダーで表示';
	@override String get openWork => '作品を開く';
	@override String filesCount({required Object count}) => '${count} 個のファイル';
	@override String get deleteItem => '記録を削除';
	@override String get expandItem => 'ファイルを表示';
	@override String get collapseItem => 'ファイルを隠す';
}

// Path: settings.proxy
class _Translations$settings$proxy$ja_JP extends Translations$settings$proxy$en_US {
	_Translations$settings$proxy$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'ネットワークプロキシ';
	@override String get shortTitle => 'プロキシ';
	@override String get subtitle => '保存後、Pixiv API と画像リクエストは選択したプロキシを使用します。';
	@override String get open => 'プロキシを設定';
	@override String get enabled => 'プロキシを使用';
	@override String get enabledStatus => 'プロキシはオンです';
	@override String get disabledStatus => '直接接続';
	@override String get protocol => 'プロキシプロトコル';
	@override String get protocolHttp => 'HTTP';
	@override String get protocolSocks => 'SOCKS';
	@override String get address => 'IP アドレス';
	@override String get addressHint => '127.0.0.1';
	@override String get port => 'ポート';
	@override String get portHint => '7890';
	@override String get helper => 'IP とポートを分けて入力してください。例: 127.0.0.1 と 7890。';
	@override String get save => '保存';
	@override String get saved => 'プロキシ設定を保存しました';
	@override String get saveFailed => 'プロキシ設定を保存できませんでした';
	@override String get required => 'オンにする前に IP とポートを入力してください。';
	@override String get invalid => '有効な IP とポートを入力してください。';
	@override String get hostRequired => 'IP を入力してください。';
	@override String get portRequired => 'ポートを入力してください。';
	@override String get invalidHost => '有効な IP またはホスト名を入力してください。';
	@override String get invalidPort => 'ポートは 1-65535 の範囲で入力してください。';
	@override String get loadSystem => 'システムプロキシを取得';
	@override String get systemLoaded => 'システムプロキシを取得しました';
	@override String get systemNotFound => 'システムプロキシが見つかりません';
	@override String get systemUnsupported => 'システムプロキシの取得はデスクトップのみ対応です';
	@override String get systemLoadFailed => 'システムプロキシの取得に失敗しました';
	@override String entrySubtitleOn({required Object url}) => 'オン：${url}';
	@override String get entrySubtitleOff => 'オフ';
}

// Path: settings.account
class _Translations$settings$account$ja_JP extends Translations$settings$account$en_US {
	_Translations$settings$account$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'アカウント';
	@override String get signedOutSubtitle => 'ログインすると Pixiv アカウントが表示されます';
	@override String get notSignedIn => '未ログイン';
	@override String get showAi => 'AI 生成作品を表示';
	@override String get showAiHelp => 'この設定は pixiv アカウントに保存されます';
	@override String get showAiFailed => '設定を変更できませんでした';
}

// Path: ranking.date
class _Translations$ranking$date$ja_JP extends Translations$ranking$date$en_US {
	_Translations$ranking$date$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get label => '日付';
	@override String get latest => '最新';
	@override String get empty => 'この日のランキングはありません';
}

// Path: ranking.types
class _Translations$ranking$types$ja_JP extends Translations$ranking$types$en_US {
	_Translations$ranking$types$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustrations => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novels => '小説';
}

// Path: ranking.modes
class _Translations$ranking$modes$ja_JP extends Translations$ranking$modes$en_US {
	_Translations$ranking$modes$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get day => 'デイリー';
	@override String get dayR18 => 'デイリー R-18';
	@override String get dayMale => '男性向けデイリー';
	@override String get dayMaleR18 => '男性向けデイリー R-18';
	@override String get dayFemale => '女性向けデイリー';
	@override String get dayFemaleR18 => '女性向けデイリー R-18';
	@override String get dayAi => 'AI生成';
	@override String get dayR18Ai => 'AI生成 R-18';
	@override String get week => 'ウィークリー';
	@override String get weekR18 => 'ウィークリー R-18';
	@override String get weekR18G => 'ウィークリー R-18G';
	@override String get weekOriginal => 'オリジナル';
	@override String get weekRookie => 'ルーキー';
	@override String get month => 'マンスリー';
}

// Path: search.filters
class _Translations$search$filters$ja_JP extends Translations$search$filters$en_US {
	_Translations$search$filters$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '検索フィルター';
	@override String get sort => '並び替え';
	@override String get target => '対象';
	@override String get date => '日付';
	@override String get bookmarks => 'users入りタグ';
	@override String get contentType => '作品の種類';
	@override String get ratio => '構図';
	@override String get size => '最小サイズ';
	@override String get tool => 'ツール';
	@override String get toolHint => '例: Photoshop';
	@override String get previewNote => '人気プレビューはブックマークの多い作品を最大 30 件まで一度だけ表示します。種類・構図・サイズ・ツールの絞り込みは使えません。';
	@override String suspended({required Object filters}) => '人気プレビューでは使われず、戻すと再び有効になります：${filters}';
	@override String get listSeparator => '、';
}

// Path: search.type
class _Translations$search$type$ja_JP extends Translations$search$type$en_US {
	_Translations$search$type$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustManga => 'イラスト・マンガ';
	@override String get novel => '小説';
	@override String get user => 'ユーザー';
}

// Path: search.sort
class _Translations$search$sort$ja_JP extends Translations$search$sort$en_US {
	_Translations$search$sort$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get newest => '新しい順';
	@override String get oldest => '古い順';
	@override String get popularPreview => '人気プレビュー';
}

// Path: search.target
class _Translations$search$target$ja_JP extends Translations$search$target$en_US {
	_Translations$search$target$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get tags => 'タグ';
	@override String get exactTags => '完全一致タグ';
	@override String get titleAndCaption => 'タイトル・説明文';
	@override String get text => '本文';
	@override String get keyword => 'キーワード';
}

// Path: search.contentType
class _Translations$search$contentType$ja_JP extends Translations$search$contentType$en_US {
	_Translations$search$contentType$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get any => '指定なし';
	@override String get illust => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get ugoira => 'うごイラ';
	@override String get illustAndUgoira => 'イラスト・うごイラ';
	@override String get all => 'イラスト・マンガ・うごイラ';
}

// Path: search.ratio
class _Translations$search$ratio$ja_JP extends Translations$search$ratio$en_US {
	_Translations$search$ratio$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get any => '指定なし';
	@override String get landscape => '横長';
	@override String get portrait => '縦長';
	@override String get square => '正方形';
}

// Path: search.size
class _Translations$search$size$ja_JP extends Translations$search$size$en_US {
	_Translations$search$size$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get any => '指定なし';
	@override String minWidth({required Object px}) => '幅 ≥ ${px} px';
	@override String minHeight({required Object px}) => '高さ ≥ ${px} px';
}

// Path: search.date
class _Translations$search$date$ja_JP extends Translations$search$date$en_US {
	_Translations$search$date$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get any => '指定なし';
	@override String get today => '今日';
	@override String get days7 => '7日';
	@override String get month1 => '1か月';
	@override String get months6 => '6か月';
	@override String get year1 => '1年';
	@override String get custom => 'カスタム';
	@override String get limitHint => '一度の検索は最大 1 年分です。長い期間は直近 1 年に切り詰められます。';
	@override String get pickerHelp => '期間を選択（最大 1 年）';
	@override String range({required Object start, required Object end}) => '${start} – ${end}';
	@override String get rangeRequired => '開始日と終了日を選んでください';
}

// Path: search.bookmarks
class _Translations$search$bookmarks$ja_JP extends Translations$search$bookmarks$en_US {
	_Translations$search$bookmarks$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get any => '指定なし';
	@override String tagged({required Object count}) => '${count} users入り';
}

// Path: search.direct
class _Translations$search$direct$ja_JP extends Translations$search$direct$en_US {
	_Translations$search$direct$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String illust({required Object id}) => 'イラスト #${id} を開く';
	@override String user({required Object id}) => 'ユーザー #${id} を開く';
	@override String novel({required Object id}) => '小説 #${id} を開く';
}

// Path: search.empty
class _Translations$search$empty$ja_JP extends Translations$search$empty$en_US {
	_Translations$search$empty$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustrations => 'イラストは見つかりません';
	@override String get novels => '小説は見つかりません';
	@override String get users => 'ユーザーは見つかりません';
}

// Path: user.tabs
class _Translations$user$tabs$ja_JP extends Translations$user$tabs$en_US {
	_Translations$user$tabs$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustrations => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novels => '小説';
	@override String get bookmarks => 'ブックマーク';
	@override String get following => 'フォロー';
	@override String get profile => '詳細';
}

// Path: user.related
class _Translations$user$related$ja_JP extends Translations$user$related$en_US {
	_Translations$user$related$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '関連ユーザー';
	@override String get viewAll => 'すべて見る';
	@override String get empty => '関連ユーザーはいません';
}

// Path: user.stats
class _Translations$user$stats$ja_JP extends Translations$user$stats$en_US {
	_Translations$user$stats$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustrations => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novels => '小説';
	@override String get following => 'フォロー';
}

// Path: user.bookmarks
class _Translations$user$bookmarks$ja_JP extends Translations$user$bookmarks$en_US {
	_Translations$user$bookmarks$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustManga => 'イラスト・マンガ';
	@override String get novels => '小説';
	@override String get tag => 'タグ';
	@override String get allTags => 'すべて';
	@override String get uncategorized => '未分類';
	@override String tagCount({required Object name, required Object count}) => '${name} (${count})';
}

// Path: user.empty
class _Translations$user$empty$ja_JP extends Translations$user$empty$en_US {
	_Translations$user$empty$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustrations => 'イラストはありません';
	@override String get manga => 'マンガはありません';
	@override String get novels => '小説はありません';
	@override String get bookmarkIllustrations => '公開イラスト・マンガブックマークはありません';
	@override String get bookmarkNovels => '公開小説ブックマークはありません';
	@override String get following => 'フォロー中のユーザーはいません';
	@override String get comment => 'コメントはありません';
	@override String get profile => '公開プロフィール詳細はありません';
}

// Path: user.profile
class _Translations$user$profile$ja_JP extends Translations$user$profile$en_US {
	_Translations$user$profile$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get comment => 'コメント';
	@override String get birthday => '誕生日';
	@override String get region => '地域';
	@override String get job => '職業';
	@override String get webpage => 'Web サイト';
	@override String get twitter => 'Twitter';
	@override String get pawoo => 'Pawoo';
	@override String get openLink => 'リンクを開く';
}

// Path: user.meta
class _Translations$user$meta$ja_JP extends Translations$user$meta$en_US {
	_Translations$user$meta$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String novelChars({required Object count}) => '${count} 文字';
	@override String novelPages({required Object count}) => '${count} ページ';
}

// Path: user.error
class _Translations$user$error$ja_JP extends Translations$user$error$en_US {
	_Translations$user$error$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get missingUser => 'ユーザー ID またはユーザー詳細がありません。';
}

// Path: newest.audience
class _Translations$newest$audience$ja_JP extends Translations$newest$audience$en_US {
	_Translations$newest$audience$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get following => 'フォロー中';
	@override String get mypixiv => 'マイピク';
	@override String get everyone => 'みんな';
}

// Path: newest.workType
class _Translations$newest$workType$ja_JP extends Translations$newest$workType$en_US {
	_Translations$newest$workType$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illustManga => 'イラスト・マンガ';
	@override String get illust => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get novel => '小説';
	@override String get compactArt => '作品';
	@override String get compactIllust => 'イラスト';
	@override String get compactManga => 'マンガ';
	@override String get compactNovel => '小説';
}

// Path: newest.followScope
class _Translations$newest$followScope$ja_JP extends Translations$newest$followScope$en_US {
	_Translations$newest$followScope$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => 'フォロー範囲';
	@override String get all => 'すべてのフォロー';
	@override String get private => '非公開フォロー';
	@override String get public => '公開フォロー';
	@override String get compactAll => 'すべて';
	@override String get compactPrivate => '非公開';
	@override String get compactPublic => '公開';
}

// Path: newest.empty
class _Translations$newest$empty$ja_JP extends Translations$newest$empty$en_US {
	_Translations$newest$empty$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get following => 'フォロー中のユーザーの新着はありません';
	@override String get privateFollows => '非公開フォローの新着はありません';
	@override String get mypixiv => 'マイピクの新着はありません';
	@override String get everyone => '新着作品はまだありません';
}

// Path: illust.contextMenu
class _Translations$illust$contextMenu$ja_JP extends Translations$illust$contextMenu$en_US {
	_Translations$illust$contextMenu$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get download => 'ダウンロード';
	@override String get downloadAll => 'すべてダウンロード';
	@override String get copyImage => '画像をコピーする';
	@override String get copyLink => '作品リンクをコピー';
	@override String get openOriginal => 'Pixiv で開く';
}

// Path: illust.imageLabels
class _Translations$illust$imageLabels$ja_JP extends Translations$illust$imageLabels$en_US {
	_Translations$illust$imageLabels$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get original => 'オリジナル画像';
	@override String get large => '大きい画像';
	@override String get image => '画像';
}

// Path: illust.toast
class _Translations$illust$toast$ja_JP extends Translations$illust$toast$en_US {
	_Translations$illust$toast$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String downloadAllQueued({required Object count}) => '${count} 枚の画像をダウンロードキューに追加しました';
	@override String downloadComplete({required Object name}) => '${name} を保存しました';
	@override String get downloadFailed => 'ダウンロードに失敗しました';
	@override String copying({required Object label}) => '${label}をコピーしています';
	@override String copied({required Object label}) => '${label}をコピーしました';
	@override String copiedValue({required Object label, required Object value}) => '${label}をコピーしました：${value}';
	@override String copyFailed({required Object label}) => '${label}のコピーに失敗しました';
	@override String get openFailed => 'Pixiv で作品を開けませんでした';
	@override String get linkCopied => 'リンクをコピーしました';
	@override String get linkCopyFailed => 'リンクをコピーできませんでした';
	@override String get alreadyDownloading => 'このページはすでにダウンロード待ちです';
}

// Path: illust.tooltip
class _Translations$illust$tooltip$ja_JP extends Translations$illust$tooltip$en_US {
	_Translations$illust$tooltip$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get play => 'アニメーションを再生';
	@override String get previousImage => '前の画像';
	@override String get nextImage => '次の画像';
	@override String get backToDetail => '画像詳細に戻る';
	@override String get removeBookmark => 'ブックマークを解除';
	@override String get addBookmark => 'ブックマークに追加';
}

// Path: illust.section
class _Translations$illust$section$ja_JP extends Translations$illust$section$en_US {
	_Translations$illust$section$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get tags => 'タグ';
	@override String get caption => 'キャプション';
	@override String get details => '詳細';
	@override String get creator => '作者';
	@override String get recentWorks => '最近の作品';
	@override String get comments => 'コメント';
	@override String commentsWithCount({required Object count}) => 'コメント（${count}）';
	@override String get relatedWorks => '関連作品';
}

// Path: illust.metadata
class _Translations$illust$metadata$ja_JP extends Translations$illust$metadata$en_US {
	_Translations$illust$metadata$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get type => '種類';
	@override late final _Translations$illust$metadata$kinds$ja_JP kinds = _Translations$illust$metadata$kinds$ja_JP._(_root);
	@override String get created => '作成日時';
}

// Path: illust.badge
class _Translations$illust$badge$ja_JP extends Translations$illust$badge$en_US {
	_Translations$illust$badge$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get aiArtwork => 'AI 作品';
	@override String get original => 'オリジナル';
}

// Path: illust.stats
class _Translations$illust$stats$ja_JP extends Translations$illust$stats$en_US {
	_Translations$illust$stats$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get size => 'サイズ';
	@override String get views => '閲覧';
	@override String get bookmarks => 'ブックマーク';
	@override String get pages => 'ページ';
}

// Path: illust.tags
class _Translations$illust$tags$ja_JP extends Translations$illust$tags$en_US {
	_Translations$illust$tags$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get none => 'タグはありません';
	@override String get tag => 'タグ';
	@override String showMore({required Object count}) => '残り ${count} 件のタグを表示';
	@override String get showLess => 'タグを閉じる';
}

// Path: illust.comments
class _Translations$illust$comments$ja_JP extends Translations$illust$comments$en_US {
	_Translations$illust$comments$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get failed => 'コメントを読み込めませんでした';
	@override String get empty => 'コメントはまだありません';
	@override String get moreAvailable => 'さらにコメントがあります';
	@override String get hasReplies => '返信があります';
	@override String get open => 'コメントを開く';
	@override String get write => 'コメントを書く';
	@override String get discardDraftTitle => 'コメントを閉じますか？';
	@override String get discardDraftMessage => '送信していないコメントは失われます。';
	@override String get continueEditing => '編集を続ける';
	@override String get discardDraft => '下書きを破棄';
	@override String get reply => '返信';
	@override String replyingTo({required Object name}) => '${name} に返信中';
	@override String get loadReplies => '返信を読み込む';
	@override String get loadMoreReplies => 'さらに返信を読み込む';
	@override String get repliesFailed => '返信を読み込めませんでした';
	@override String get sendFailed => 'コメントの送信に失敗しました';
	@override String get delete => '削除';
	@override String get deleteConfirm => 'このコメントを削除しますか？';
	@override String get deleteFailed => 'コメントの削除に失敗しました';
	@override String get inputHint => 'コメントを書く';
	@override String replyInputHint({required Object name}) => '${name} に返信';
	@override String get emoji => '絵文字';
	@override String get stamp => 'スタンプ';
}

// Path: illust.works
class _Translations$illust$works$ja_JP extends Translations$illust$works$en_US {
	_Translations$illust$works$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get failed => '作品を読み込めませんでした';
	@override String get empty => '表示できる作品はありません';
}

// Path: illust.related
class _Translations$illust$related$ja_JP extends Translations$illust$related$en_US {
	_Translations$illust$related$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get failed => '関連作品を読み込めませんでした';
	@override String get empty => '関連作品はありません';
	@override String get viewMore => '関連作品をもっと見る';
}

// Path: novel.detail
class _Translations$novel$detail$ja_JP extends Translations$novel$detail$en_US {
	_Translations$novel$detail$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get images => '画像';
	@override String get series => 'シリーズ';
	@override String get content => '本文';
	@override String get startReading => '読み始める';
	@override String continueReading({required Object percent}) => '続きを読む · ${percent}%';
	@override String totalChars({required Object count}) => '全 ${count} 文字';
	@override String paragraphCount({required Object count}) => '${count} 段落';
	@override String segmentCount({required Object count}) => '${count} ページ';
}

// Path: novel.reader
class _Translations$novel$reader$ja_JP extends Translations$novel$reader$en_US {
	_Translations$novel$reader$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get title => '読書';
	@override String get emptyBody => '本文がありません';
	@override String get embeddedImageUnavailable => '画像を表示できません';
	@override String get readingProgress => '読書進捗';
	@override String get fontSize => '文字サイズ';
	@override String get lineHeight => '行間';
	@override String get lineSpacingCompact => '狭め';
	@override String get lineSpacingRegular => '標準';
	@override String get lineSpacingRelaxed => '広め';
	@override String get pageMode => 'ページ送り';
	@override String get pageModeScroll => 'スクロール';
	@override String get pageModePaged => 'ページ';
	@override String get volumeKeys => '音量キーで読む';
	@override String get volumeKeysHelp => '音量下で先へ、音量上で前へ読み進めます。';
	@override String returnTo({required Object percent}) => '${percent}%に戻る';
	@override String get startAutoScroll => '自動スクロール開始';
	@override String get pauseAutoScroll => '自動スクロール一時停止';
	@override String get autoScrollSpeed => 'スクロール速度';
	@override String chapterNumber({required Object number}) => '第 ${number} 章';
	@override String pageJump({required Object page}) => '${page} ページへ';
	@override String get previousChapter => '前の章';
	@override String get nextChapter => '次の章';
	@override String progressValue({required Object percent}) => '${percent}%';
	@override String pageStatus({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%';
	@override String get markerSet => 'ここにしおりを挟む';
	@override String get markerMenu => 'しおり';
	@override String markerJump({required Object page}) => 'しおりへ移動（${page} ページ）';
	@override String get markerUpdate => '現在の位置に更新';
	@override String get markerRemove => 'しおりを外す';
	@override String get markerFailed => 'しおりを変更できませんでした';
	@override String get speedVerySlow => 'とてもゆっくり';
	@override String get speedSlow => 'ゆっくり';
	@override String get speedNormal => '標準';
	@override String get speedFast => '速い';
	@override String get speedVeryFast => 'とても速い';
	@override String get more => 'その他';
	@override String get openDetail => '小説の詳細';
	@override String get comments => 'コメント';
	@override String get copyLink => 'リンクをコピー';
	@override String get appearance => '表示設定';
	@override String get contents => '目次';
	@override String illustrationsCount({required Object count}) => '挿絵 · ${count}';
	@override String progressStatus({required Object percent, required Object minutes}) => '${percent}% · この章はあと約${minutes}分';
	@override String progressBubble({required Object chapter, required Object percent}) => '${chapter} · ${percent}%';
	@override String get illustrations => '挿絵';
	@override String get closeSidebar => '閉じる';
	@override String illustrationAt({required Object number}) => '挿絵 ${number}';
	@override String get linkedWork => '作品';
	@override String linkedWorkAt({required Object number}) => 'リンク作品 ${number}';
	@override String get openLinkedWork => '作品を開く';
	@override String get openIllustration => '画像を開く';
	@override String get theme => 'テーマ';
	@override String get themeApp => 'アプリ';
	@override String get themeWhite => '白';
	@override String get themePaper => 'ペーパー';
	@override String get themeGreen => 'グリーン';
	@override String get themeNight => 'ナイト';
	@override String get themeBlack => '黒';
	@override String get font => 'フォント';
	@override String get fontSans => 'ゴシック';
	@override String get fontSerif => '明朝';
	@override String get fontKai => '楷書';
	@override String get margins => '余白';
	@override String get marginsNarrow => '狭い';
	@override String get marginsRegular => '標準';
	@override String get marginsWide => '広い';
	@override String get pageAnimation => 'ページ送りの効果';
	@override String get pageAnimationSlide => 'スライド';
	@override String get pageAnimationCover => 'カバー';
	@override String get pageAnimationNone => 'なし';
	@override String get tapZones => 'タップ領域';
	@override String get tapZonesSides => '左右でめくる';
	@override String get tapZonesForward => '常に次へ';
	@override String get indent => '行頭の字下げ';
	@override String get shortcuts => 'キーボードショートカット';
	@override String get shortcutNextScreen => '次の画面・ページ';
	@override String get shortcutPreviousScreen => '前の画面・ページ';
	@override String get shortcutLines => '3行スクロール（ページ表示ではページ送り）';
	@override String get shortcutChapters => '前の章 / 次の章';
	@override String get shortcutEnds => '先頭 / 末尾';
	@override String get shortcutContents => '目次';
	@override String get shortcutEscape => '選択解除・パネルを閉じる・バーを隠す・終了';
	@override String get shortcutsHint => 'Space / ← → でページ送り · [ ] 章移動 · T 目次';
	@override String get theEnd => 'おわり';
	@override String get workUnavailable => 'この作品は利用できません';
	@override String get workHidden => 'この作品は表示できません';
	@override String workPage({required Object page}) => '${page} ページ目';
	@override String get seriesNext => 'シリーズの次の話';
	@override String get seriesNextUnavailable => 'まだ読めません';
	@override String seriesPrevious({required Object title}) => '前の話：${title}';
}

// Path: illustDetail.ugoira
class _Translations$illustDetail$ugoira$ja_JP extends Translations$illustDetail$ugoira$en_US {
	_Translations$illustDetail$ugoira$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get metadata => 'うごイラの情報を読み込み中';
	@override String get frames => 'フレームをダウンロード中';
	@override String get extracting => 'フレームを展開中';
	@override String get preparing => '再生を準備中';
	@override String get composing => 'GIF を作成中';
	@override String get saving => 'GIF を保存中';
}

// Path: fanboxPage.shortTitles
class _Translations$fanboxPage$shortTitles$ja_JP extends Translations$fanboxPage$shortTitles$en_US {
	_Translations$fanboxPage$shortTitles$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get home => 'フィード';
	@override String get supporting => '支援中';
}

// Path: illust.metadata.kinds
class _Translations$illust$metadata$kinds$ja_JP extends Translations$illust$metadata$kinds$en_US {
	_Translations$illust$metadata$kinds$ja_JP._(TranslationsJaJp root) : this._root = root, super.internal(root);

	final TranslationsJaJp _root; // ignore: unused_field

	// Translations
	@override String get illust => 'イラスト';
	@override String get manga => 'マンガ';
	@override String get ugoira => 'うごイラ';
}

/// The flat map containing all translations for locale <ja-JP>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsJaJp {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'downloadEntry.retryFailed' => '失敗を再試行',
			'downloadEntry.clearCompleted' => '完了を消去',
			'downloadEntry.viewAll' => 'すべて表示',
			'downloadEntry.viewDownloads' => 'ダウンロードを表示',
			'novelText.loadFailed' => '本文を読み込めませんでした',
			'signOut.title' => 'pixiv からログアウトしますか？',
			'signOut.message' => '閲覧するには再度ログインが必要です。ダウンロードと設定はこの端末に残ります。',
			'signOut.confirm' => 'ログアウト',
			'accounts.switchAccount' => 'アカウントを切り替え',
			'accounts.current' => '現在',
			'accounts.switchTo' => ({required Object name}) => '${name} に切り替え',
			'accounts.needsSignIn' => '再ログインが必要',
			'accounts.add' => 'アカウントを追加',
			'accounts.manage' => 'アカウントを管理',
			'accounts.signOutOne' => 'このアカウントからログアウト',
			'accounts.signOutTitle' => ({required Object name}) => '${name} からログアウトしますか？',
			'accounts.signOutMessage' => 'このアカウントはアプリから削除されます。ダウンロードと設定はこの端末に残ります。',
			'accounts.switched' => ({required Object name}) => '${name} に切り替えました',
			'accounts.switchFailed' => 'アカウントを切り替えられませんでした',
			'accounts.addTitle' => 'アカウントを追加',
			'accounts.addIntro' => 'ブラウザで別の pixiv アカウントにログインします。現在のアカウントはログインしたままです。',
			'appSearch.placeholder' => 'Pixiv を検索',
			'appSearch.allHistory' => 'すべての履歴',
			'appSearch.allTrendingTags' => 'すべての人気タグ',
			'appSearch.searchIllust' => ({required Object query}) => '「${query}」をイラスト・マンガで検索',
			'appSearch.searchNovel' => ({required Object query}) => '「${query}」を小説で検索',
			'appSearch.searchUser' => ({required Object query}) => '「${query}」をユーザーで検索',
			'appSearch.openGroup' => '開く',
			'appSearch.tagGroup' => 'タグ',
			'appSearch.noSuggestions' => '候補はありません',
			'appSearch.suggestionsFailed' => '候補を読み込めませんでした',
			'frost.retry' => '再試行',
			'frost.error' => 'エラー',
			'frost.errorDetails' => 'エラーの詳細',
			'frost.copyDetails' => '詳細をコピー',
			'frost.copied' => 'コピーしました',
			'frost.loading' => '読み込み中',
			'frost.actionSucceeded' => '完了しました',
			'frost.actionFailed' => '失敗しました',
			'frost.loadFailed' => '読み込めませんでした',
			'frost.noItems' => 'まだ項目がありません',
			'frost.noMoreItems' => 'すべて表示しました',
			'frost.pullToRefresh' => '引っ張って更新',
			'frost.releaseToRefresh' => '離して更新',
			'frost.refreshing' => '更新中',
			'frost.refreshComplete' => '更新しました',
			'frost.refreshFailed' => '更新できませんでした',
			'frost.previous' => '前へ',
			'frost.next' => '次へ',
			'frost.back' => '戻る',
			'frost.more' => 'その他',
			'frost.expandNavigation' => 'サイドバーを開く',
			'frost.collapseNavigation' => 'サイドバーを閉じる',
			'frost.clearText' => '入力を消去',
			'frost.search' => '検索',
			'frost.noResults' => ({required Object query}) => '「${query}」の結果はありません',
			'frost.clearSearch' => '検索を消去',
			'frost.dismiss' => '閉じる',
			'frost.expandText' => 'もっと見る',
			'frost.collapseText' => '折りたたむ',
			'frost.showAll' => 'すべて表示',
			'frost.copy' => 'コピー',
			'frost.clearAll' => 'すべて消去',
			'frost.showPassword' => 'パスワードを表示',
			'frost.hidePassword' => 'パスワードを隠す',
			'frost.chooseDate' => '日付を選択',
			'frost.chooseTime' => '時刻を選択',
			'frost.increment' => '増やす',
			'frost.decrement' => '減らす',
			'frost.reorderHandle' => '並べ替え',
			'frost.sortAscending' => '昇順',
			'frost.sortDescending' => '降順',
			'frost.play' => '再生',
			'frost.pause' => '一時停止',
			'frost.loop' => 'ループ再生',
			'frost.live' => 'ライブ',
			'frost.mute' => 'ミュート',
			'frost.unmute' => 'ミュートを解除',
			'frost.fullscreen' => '全画面表示',
			'frost.exitFullscreen' => '全画面表示を終了',
			'frost.minimize' => '最小化',
			'frost.maximize' => '最大化',
			'frost.restore' => '元のサイズに戻す',
			'frost.close' => '閉じる',
			'frost.cancel' => 'キャンセル',
			'frost.apply' => '適用',
			'frost.clear' => '消去',
			'frost.choose' => '選択',
			'frost.showInFolder' => 'フォルダーで表示',
			'frost.selectedCount' => ({required Object count}) => '${count}件を選択中',
			'frost.pageOf' => ({required Object total, required Object page}) => '${total}ページ中${page}ページ',
			'frost.selectAll' => 'すべて選択',
			'frost.done' => '完了',
			'frost.itemPosition' => ({required Object total, required Object position}) => '${total}件中${position}件目',
			'frost.tableDimensions' => ({required Object rows, required Object columns}) => '${rows}行、${columns}列',
			'frost.taskQueued' => '待機中',
			'frost.taskRunning' => 'ダウンロード中',
			'frost.taskPaused' => '一時停止中',
			'frost.taskCompleted' => '完了',
			'frost.taskFailed' => '失敗',
			'frost.taskCancelled' => 'キャンセル済み',
			'frost.remove' => '削除',
			'frost.seek' => '再生位置',
			'frost.showReplies' => ({required Object count}) => '${count}件の返信を表示',
			'frost.moreMedia' => ({required Object count}) => 'ほか${count}枚',
			'frost.navigationCount' => ({required Object count}) => '${count}件',
			'frost.navigationCountOne' => ({required Object count}) => '${count}件',
			'frost.navigationProgress' => ({required Object progress}) => '進捗${progress}%',
			'frost.listSeparator' => '、',
			'frost.retryAfter' => ({required Object seconds}) => '${seconds} 秒後に再試行',
			'nativeWindow.minimize' => '最小化',
			'nativeWindow.maximize' => '最大化',
			'nativeWindow.restore' => '元に戻す',
			'nativeWindow.close' => '閉じる',
			'nativeWindow.illust' => 'イラスト',
			'nativeWindow.manga' => 'マンガ',
			'nativeWindow.novel' => '小説',
			'nativeWindow.workFallback' => ({required Object type, required Object id}) => '${type}：${id}',
			'nativeWindow.workTitle' => ({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}',
			'nativeWindow.relatedTitle' => ({required Object title}) => '関連作品 · ${title}',
			'nativeWindow.user' => 'ユーザー',
			'nativeWindow.userFallback' => ({required Object id}) => 'ユーザー：${id}',
			'nativeWindow.viewerTitle' => ({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}',
			'discover.searchHint' => 'Pixiv を検索',
			'discover.history' => '検索履歴',
			'discover.viewAll' => 'すべて見る',
			'discover.clearHistory' => '履歴を削除',
			'discover.deleteHistoryItem' => 'この検索履歴を削除',
			'discover.emptyHistory' => '検索履歴がここに表示されます',
			'app.title' => 'freepiv',
			'navigation.backToFirst' => '最初のページに戻る',
			'navigation.home' => 'ホーム',
			'navigation.search' => '検索',
			'navigation.newest' => '最新',
			'navigation.ranking' => 'ランキング',
			'navigation.me' => '自分',
			'navigation.settings' => '設定',
			'navigation.more' => 'その他',
			'navigation.expand' => 'ナビゲーションを展開',
			'navigation.collapse' => 'ナビゲーションを折りたたむ',
			'navigation.downloads' => 'ダウンロード',
			'navigation.about' => 'アプリ情報',
			'errors.generic' => '読み込めませんでした。もう一度お試しください。',
			'errors.connection' => '接続を確認して、もう一度お試しください。',
			'errors.session' => 'セッションが切れました。再度ログインしてください。',
			'errors.forbidden' => 'このコンテンツへのアクセス権がありません。',
			'errors.missing' => 'このコンテンツは利用できません。',
			'common.viewLog' => 'ログを表示',
			'common.apply' => '適用',
			'common.reset' => 'リセット',
			'common.discover' => '見つける',
			'common.back' => '戻る',
			'common.cancel' => 'キャンセル',
			'common.retry' => '再試行',
			'common.send' => '送信',
			'common.filter' => '絞り込み',
			'common.type' => '種類',
			'common.id' => 'ID',
			'common.error' => 'エラー',
			'common.notFound' => '見つかりません',
			'common.copy' => ({required Object label}) => '${label}をコピー',
			'common.labelValue' => ({required Object label, required Object value}) => '${label}：${value}',
			'common.errorWithCause' => ({required Object message, required Object cause}) => '${message}：${cause}',
			'common.errorDetails' => 'エラーの詳細',
			'common.copyDetails' => '詳細をコピー',
			'common.detailsCopied' => 'エラーの詳細をコピーしました',
			'common.refresh' => '更新',
			'refresh.pullToRefresh' => '引っ張って更新',
			'refresh.releaseToRefresh' => '離して更新',
			'refresh.refreshing' => '更新中',
			'refresh.refreshComplete' => '更新しました',
			'refresh.refreshFailed' => '更新に失敗しました',
			'refresh.pullToLoadMore' => '引っ張ってさらに読み込む',
			'refresh.releaseToLoad' => '離して読み込む',
			'refresh.loading' => '読み込み中',
			'refresh.loadComplete' => '読み込みました',
			'refresh.noMoreItems' => 'これ以上ありません',
			'refresh.loadFailed' => '読み込みに失敗しました',
			'refresh.lastUpdated' => '最終更新 %T',
			'toast.bookmarkFailed' => 'ブックマークに失敗しました',
			'toast.followFailed' => 'フォローに失敗しました',
			'login.title' => 'ログイン',
			'login.notSignedIn' => 'Pixiv にログインしていません',
			'login.signedInAs' => ({required Object name}) => '${name} としてログイン中',
			'login.signInToPixiv' => 'Pixiv にログイン',
			'login.signInAgain' => '再ログイン',
			'login.openingBrowser' => 'ブラウザを開いています',
			'login.apiNotInitialized' => 'Pixiv API が初期化されていません。',
			'login.desktopOnly' => 'システムブラウザでのログインは現在 Linux、macOS、Windows のみ対応しています。',
			'login.openedInBrowser' => 'システムブラウザで Pixiv ログインを開きました。ログイン後にアプリへ戻ってください。',
			'login.callbackMissingCode' => ({required Object uri}) => 'Pixiv コールバックに code がありません：${uri}',
			'login.callbackReceived' => 'Pixiv コールバックを受信しました。トークンを取得しています。',
			'login.browserOpenUnsupported' => 'この環境ではシステムブラウザを開く処理が実装されていません。',
			'login.browserOpenFailed' => ({required Object browser, required Object output}) => '${browser} でログインリンクを開けませんでした：${output}',
			'login.proxyHint' => 'ネットワークプロキシを使用している場合は、ログイン前にここでプロキシアドレスを設定してください。',
			'settings.theme.title' => '外観',
			'settings.theme.displayMode' => '表示モード',
			'settings.theme.tone' => '色調',
			'settings.theme.neutral' => 'ニュートラル',
			'settings.theme.cool' => 'クール',
			'settings.theme.warm' => 'ウォーム',
			'settings.theme.systemNeutralHint' => 'システム設定ではニュートラルを使用します',
			'settings.theme.lightAccent' => 'ライトのアクセント色',
			'settings.theme.darkAccent' => 'ダークのアクセント色',
			'settings.theme.systemEditingLight' => '現在、システムのライト用アクセント色を編集しています',
			'settings.theme.systemEditingDark' => '現在、システムのダーク用アクセント色を編集しています',
			'settings.theme.presetPink' => '標準のピンク',
			'settings.theme.presetBlue' => 'ブルー',
			'settings.theme.presetTeal' => 'ティール',
			'settings.theme.presetViolet' => 'バイオレット',
			'settings.theme.presetAmber' => 'アンバー',
			'settings.theme.presetOrange' => 'オレンジ',
			'settings.theme.custom' => 'カスタム',
			'settings.theme.defaultAccent' => '標準のピンク',
			'settings.theme.restoreDefault' => '標準のピンクに戻す',
			'settings.theme.editLightAccent' => 'ライトのカスタム色',
			'settings.theme.editDarkAccent' => 'ダークのカスタム色',
			'settings.theme.hue' => '色相',
			'settings.theme.saturation' => '彩度',
			'settings.theme.value' => '明度',
			'settings.theme.hex' => 'HEX カラー',
			'settings.theme.invalidHex' => '6桁のHEXカラーを入力してください',
			'settings.theme.preview' => 'プレビュー',
			'settings.theme.previewButton' => 'ボタン',
			'settings.theme.rejectedLight' => 'この色はライト背景に近すぎます。別の色を選んでください。',
			'settings.theme.rejectedDark' => 'この色はダーク背景に近すぎます。別の色を選んでください。',
			'settings.theme.weakContrast' => '一部の背景ではこの色が見分けにくい場合があります。',
			'settings.theme.applyAnyway' => 'このまま適用',
			'settings.theme.useDefault' => '標準のピンクを使用',
			'settings.theme.saving' => '保存中',
			'settings.theme.saveFailed' => '外観を保存できませんでした。再試行してください。',
			'settings.theme.unsaved' => '外観の変更はまだ保存されていません。',
			'settings.theme.system' => '自動',
			'settings.theme.light' => 'ライト',
			'settings.theme.dark' => 'ダーク',
			'settings.theme.background' => '背景',
			'settings.theme.ambientBlur' => '環境ぼかし',
			'settings.theme.mica' => 'マイカ',
			'settings.theme.backgroundOff' => 'オフ',
			'settings.theme.backgroundIntensity' => '強さ',
			'settings.theme.systemTransparencyReduced' => 'システムで透明度を下げています',
			'settings.language.title' => '言語',
			'settings.language.systemDefault' => 'システム設定',
			'settings.images.title' => '画像',
			'settings.images.previewQuality' => 'プレビュー品質',
			'settings.images.viewerQuality' => '表示品質',
			'settings.images.medium' => '中',
			'settings.images.large' => '大',
			'settings.images.original' => 'オリジナル',
			'settings.downloads.title' => 'ダウンロード',
			'settings.downloads.savePath' => '保存先',
			'settings.downloads.chooseFolder' => 'フォルダーを選択',
			'settings.downloads.dialogTitle' => 'ダウンロード保存先',
			'settings.downloads.defaultPath' => '既定',
			'settings.downloads.customPath' => 'カスタム',
			'settings.downloads.systemDownloadsFolder' => 'システムのダウンロードフォルダー',
			'settings.downloads.noFolderSelected' => 'フォルダーが選択されていません',
			'settings.downloads.directorySet' => ({required Object path}) => 'ダウンロード先を設定しました：${path}',
			'settings.downloads.directoryUnavailable' => 'ダウンロード先を使用できません',
			'settings.downloads.maxConcurrentDownloads' => '最大同時ダウンロード数',
			'settings.downloads.maxConcurrentDownloadsSubtitle' => ({required Object count}) => '同時に最大 ${count} 件をダウンロードします。後続のタスクはキューで待機します。',
			'settings.downloads.tasksTitle' => 'ダウンロードタスク',
			'settings.downloads.openTasks' => 'ダウンロードタスク',
			'settings.downloads.openTasksSubtitle' => '進捗、失敗、保存済みファイルを確認',
			'settings.downloads.noTasks' => 'ダウンロードタスクはありません',
			'settings.downloads.noTasksMessage' => 'ダウンロードした画像がここに表示されます。',
			'settings.downloads.active' => '進行中',
			'settings.downloads.saved' => '保存済み',
			'settings.downloads.failed' => '失敗',
			'settings.downloads.downloading' => 'ダウンロード中',
			'settings.downloads.needsAttention' => '確認が必要',
			'settings.downloads.completed' => '完了',
			'settings.downloads.queued' => '待機中',
			'settings.downloads.running' => 'ダウンロード中',
			'settings.downloads.paused' => '一時停止',
			'settings.downloads.downloaded' => 'ダウンロード済み',
			'settings.downloads.cancelled' => 'キャンセル済み',
			'settings.downloads.savePending' => '保存待ち',
			'settings.downloads.saving' => '保存中',
			'settings.downloads.saveFailed' => '保存失敗',
			'settings.downloads.retrySave' => '保存を再試行',
			'settings.downloads.cancel' => 'キャンセル',
			'settings.downloads.deleteTask' => 'タスクを削除',
			'settings.downloads.sync' => '同期',
			'settings.downloads.retryFailed' => '失敗したタスクをすべて再試行',
			'settings.downloads.clearCompleted' => '完了したタスクを消去',
			'settings.downloads.syncFailed' => 'ダウンロード状態の同期に失敗しました',
			'settings.downloads.actionFailed' => 'ダウンロード操作に失敗しました',
			'settings.downloads.collapse' => '折りたたむ',
			'settings.downloads.viewAll' => 'すべてのダウンロードを見る',
			'settings.downloads.badgeFailures' => ({required Object count}) => '失敗したダウンロード：${count}',
			'settings.downloads.badgeActive' => ({required Object count}) => '進行中のダウンロード：${count}',
			'settings.downloads.filesProgress' => ({required Object done, required Object total}) => '${done} / ${total} ファイル',
			'settings.downloads.filesFailed' => ({required Object count}) => '${count} 件失敗',
			'settings.downloads.files' => 'ファイル',
			'settings.downloads.collectingPosts' => ({required Object count}) => '投稿を収集中 · ${count} 件読み込み済み',
			'settings.downloads.moreItems' => ({required Object count}) => 'ほか ${count} 件',
			'settings.downloads.showAll' => ({required Object count}) => '${count} 件すべて表示',
			'settings.downloads.open' => '開く',
			'settings.downloads.showInFolder' => 'フォルダーで表示',
			'settings.downloads.openWork' => '作品を開く',
			'settings.downloads.filesCount' => ({required Object count}) => '${count} 個のファイル',
			'settings.downloads.deleteItem' => '記録を削除',
			'settings.downloads.expandItem' => 'ファイルを表示',
			'settings.downloads.collapseItem' => 'ファイルを隠す',
			'settings.proxy.title' => 'ネットワークプロキシ',
			'settings.proxy.shortTitle' => 'プロキシ',
			'settings.proxy.subtitle' => '保存後、Pixiv API と画像リクエストは選択したプロキシを使用します。',
			'settings.proxy.open' => 'プロキシを設定',
			'settings.proxy.enabled' => 'プロキシを使用',
			'settings.proxy.enabledStatus' => 'プロキシはオンです',
			'settings.proxy.disabledStatus' => '直接接続',
			'settings.proxy.protocol' => 'プロキシプロトコル',
			'settings.proxy.protocolHttp' => 'HTTP',
			'settings.proxy.protocolSocks' => 'SOCKS',
			'settings.proxy.address' => 'IP アドレス',
			'settings.proxy.addressHint' => '127.0.0.1',
			'settings.proxy.port' => 'ポート',
			'settings.proxy.portHint' => '7890',
			'settings.proxy.helper' => 'IP とポートを分けて入力してください。例: 127.0.0.1 と 7890。',
			'settings.proxy.save' => '保存',
			'settings.proxy.saved' => 'プロキシ設定を保存しました',
			'settings.proxy.saveFailed' => 'プロキシ設定を保存できませんでした',
			'settings.proxy.required' => 'オンにする前に IP とポートを入力してください。',
			'settings.proxy.invalid' => '有効な IP とポートを入力してください。',
			'settings.proxy.hostRequired' => 'IP を入力してください。',
			'settings.proxy.portRequired' => 'ポートを入力してください。',
			'settings.proxy.invalidHost' => '有効な IP またはホスト名を入力してください。',
			'settings.proxy.invalidPort' => 'ポートは 1-65535 の範囲で入力してください。',
			'settings.proxy.loadSystem' => 'システムプロキシを取得',
			'settings.proxy.systemLoaded' => 'システムプロキシを取得しました',
			'settings.proxy.systemNotFound' => 'システムプロキシが見つかりません',
			'settings.proxy.systemUnsupported' => 'システムプロキシの取得はデスクトップのみ対応です',
			'settings.proxy.systemLoadFailed' => 'システムプロキシの取得に失敗しました',
			'settings.proxy.entrySubtitleOn' => ({required Object url}) => 'オン：${url}',
			'settings.proxy.entrySubtitleOff' => 'オフ',
			'settings.account.title' => 'アカウント',
			'settings.account.signedOutSubtitle' => 'ログインすると Pixiv アカウントが表示されます',
			'settings.account.notSignedIn' => '未ログイン',
			'settings.account.showAi' => 'AI 生成作品を表示',
			'settings.account.showAiHelp' => 'この設定は pixiv アカウントに保存されます',
			'settings.account.showAiFailed' => '設定を変更できませんでした',
			'me.profile' => 'プロフィール',
			'me.openProfile' => 'プロフィールを開く',
			'me.following' => 'フォロー中',
			'me.followers' => 'フォロワー',
			'me.mypixiv' => 'マイピク',
			'me.emptyFollowing' => 'フォロー中のユーザーはいません',
			'me.emptyFollowers' => 'フォロワーはいません',
			'me.emptyMypixiv' => 'マイピクはいません',
			'me.about' => 'このアプリについて',
			'me.settings' => '設定',
			'me.watchlist' => '追いかけ中のシリーズ',
			'me.history' => '閲覧履歴',
			'me.editProfile' => 'プロフィール編集',
			'me.workspace' => '作業環境',
			'about.title' => 'このアプリについて',
			'about.appName' => 'freepiv',
			'about.subtitle' => 'Pixiv コンテンツを閲覧するための軽量クライアントです。現在のバージョン確認、更新チェック、プロジェクトのダウンロードページへの移動ができます。',
			'about.project' => 'プロジェクト',
			'about.projectPage' => 'プロジェクトページ',
			'about.releasePage' => 'リリースページ',
			'about.versionInfo' => 'バージョン情報',
			'about.appVersion' => 'アプリバージョン',
			'about.latestVersion' => '最新バージョン',
			'about.currentVersion' => ({required Object version, required Object buildNumber}) => '現在のバージョン ${version}+${buildNumber}',
			'about.noCachedUpdate' => '利用可能な更新はありません',
			'about.loading' => '読み込み中',
			'about.community' => 'コミュニティ',
			'about.telegram' => 'Telegram',
			'about.discord' => 'Discord',
			'about.checkUpdate' => '更新を確認',
			'about.checkingUpdateShort' => '確認中',
			'about.checkingUpdate' => '更新を確認しています',
			'about.noUpdate' => '現在のバージョンは最新です',
			'about.updateAvailable' => ({required Object version, required Object buildNumber}) => '新しいバージョンがあります: ${version}+${buildNumber}',
			'about.checkUpdateFailed' => '更新の確認に失敗しました',
			'about.downloadPage' => 'ダウンロードページ',
			'about.downloadAssetUnavailable' => 'このプラットフォームに合うダウンロード項目が見つかりません。リリースページを開きます。',
			'about.openDownloadFailed' => 'ダウンロードページを開けませんでした',
			'about.openLinkFailed' => 'リンクを開けませんでした',
			'about.latestValue' => ({required Object version, required Object buildNumber}) => '最新: ${version}+${buildNumber}',
			'about.downloadUpdate' => 'ダウンロード',
			'about.downloadingUpdate' => ({required Object version, required Object buildNumber}) => '${version}+${buildNumber} をダウンロード中',
			'about.reconnectingUpdate' => '接続が切れたため再接続中',
			'about.updateReady' => ({required Object version, required Object buildNumber}) => '${version}+${buildNumber} をインストールできます',
			'about.restartToUpdate' => '再起動して更新',
			'about.restartingToUpdate' => '更新のため再起動しています',
			'about.downloadUpdateFailed' => '更新をダウンロードできませんでした',
			'about.installUpdateFailed' => '更新をインストールできませんでした',
			'about.updateUntrusted' => '更新を検証できなかったため、更新を拒否しました',
			'about.viewUpdate' => '表示',
			'about.restartWithDownloadsTitle' => 'ダウンロードが完了していません。再起動しますか？',
			'about.restartWithDownloadsMessage' => ({required Object count}) => '未完了のダウンロード: ${count} 件。再起動すると中断されますが、ダウンロードページで再試行できます。',
			'about.restartAnyway' => '再起動する',
			'about.installUpdate' => 'インストール',
			'about.confirmInstall' => 'システムの画面でインストールを確認してください',
			'about.allowInstalls' => 'システムの設定で freepiv にアプリのインストールを許可してから、もう一度「インストール」をタップしてください',
			'about.installWithDownloadsTitle' => 'ダウンロードが完了していません。インストールしますか？',
			'about.installWithDownloadsMessage' => ({required Object count}) => '未完了のダウンロード: ${count} 件。インストールするとアプリが終了し、ダウンロードは中断されますが、ダウンロードページで再試行できます。',
			'about.installAnyway' => 'インストールする',
			'about.getInstaller' => '自動更新に対応した版を入手',
			'about.getInstallerHint' => 'インストールするとアプリ内で更新できます。アカウント、設定、履歴は引き継がれます。',
			'home.emptyTitle' => 'おすすめはまだありません',
			'home.emptyMessage' => '下に引っ張るとおすすめを再取得できます。',
			'home.rankings' => 'ランキング',
			'home.seeMore' => 'もっと見る',
			'home.recommended' => 'おすすめ',
			'home.illustrations' => 'イラスト',
			'home.manga' => 'マンガ',
			'home.novels' => '小説',
			'home.users' => 'ユーザー',
			'ranking.emptyTitle' => 'ランキング作品はまだありません',
			'ranking.emptyMessage' => '下に引っ張るとランキングを再取得できます。',
			'ranking.date.label' => '日付',
			'ranking.date.latest' => '最新',
			'ranking.date.empty' => 'この日のランキングはありません',
			'ranking.types.illustrations' => 'イラスト',
			'ranking.types.manga' => 'マンガ',
			'ranking.types.novels' => '小説',
			'ranking.modes.day' => 'デイリー',
			'ranking.modes.dayR18' => 'デイリー R-18',
			'ranking.modes.dayMale' => '男性向けデイリー',
			'ranking.modes.dayMaleR18' => '男性向けデイリー R-18',
			'ranking.modes.dayFemale' => '女性向けデイリー',
			'ranking.modes.dayFemaleR18' => '女性向けデイリー R-18',
			'ranking.modes.dayAi' => 'AI生成',
			'ranking.modes.dayR18Ai' => 'AI生成 R-18',
			'ranking.modes.week' => 'ウィークリー',
			'ranking.modes.weekR18' => 'ウィークリー R-18',
			'ranking.modes.weekR18G' => 'ウィークリー R-18G',
			'ranking.modes.weekOriginal' => 'オリジナル',
			'ranking.modes.weekRookie' => 'ルーキー',
			'ranking.modes.month' => 'マンスリー',
			'ranking.r18Section' => 'R-18',
			'search.placeholder' => 'タグ、作品 ID、ユーザー ID を検索',
			'search.submit' => '検索',
			'search.trendingTags' => '人気タグ',
			'search.emptyTrendingTitle' => '人気タグはありません',
			'search.emptyTrendingMessage' => '下に引っ張ると人気タグを再取得できます。',
			'search.noSuggestions' => '候補はありません',
			'search.filters.title' => '検索フィルター',
			'search.filters.sort' => '並び替え',
			'search.filters.target' => '対象',
			'search.filters.date' => '日付',
			'search.filters.bookmarks' => 'users入りタグ',
			'search.filters.contentType' => '作品の種類',
			'search.filters.ratio' => '構図',
			'search.filters.size' => '最小サイズ',
			'search.filters.tool' => 'ツール',
			'search.filters.toolHint' => '例: Photoshop',
			'search.filters.previewNote' => '人気プレビューはブックマークの多い作品を最大 30 件まで一度だけ表示します。種類・構図・サイズ・ツールの絞り込みは使えません。',
			'search.filters.suspended' => ({required Object filters}) => '人気プレビューでは使われず、戻すと再び有効になります：${filters}',
			'search.filters.listSeparator' => '、',
			'search.type.illustManga' => 'イラスト・マンガ',
			'search.type.novel' => '小説',
			'search.type.user' => 'ユーザー',
			'search.sort.newest' => '新しい順',
			'search.sort.oldest' => '古い順',
			'search.sort.popularPreview' => '人気プレビュー',
			'search.target.tags' => 'タグ',
			'search.target.exactTags' => '完全一致タグ',
			'search.target.titleAndCaption' => 'タイトル・説明文',
			'search.target.text' => '本文',
			'search.target.keyword' => 'キーワード',
			'search.contentType.any' => '指定なし',
			'search.contentType.illust' => 'イラスト',
			'search.contentType.manga' => 'マンガ',
			'search.contentType.ugoira' => 'うごイラ',
			'search.contentType.illustAndUgoira' => 'イラスト・うごイラ',
			'search.contentType.all' => 'イラスト・マンガ・うごイラ',
			'search.ratio.any' => '指定なし',
			'search.ratio.landscape' => '横長',
			'search.ratio.portrait' => '縦長',
			'search.ratio.square' => '正方形',
			'search.size.any' => '指定なし',
			'search.size.minWidth' => ({required Object px}) => '幅 ≥ ${px} px',
			'search.size.minHeight' => ({required Object px}) => '高さ ≥ ${px} px',
			'search.date.any' => '指定なし',
			'search.date.today' => '今日',
			'search.date.days7' => '7日',
			'search.date.month1' => '1か月',
			'search.date.months6' => '6か月',
			'search.date.year1' => '1年',
			'search.date.custom' => 'カスタム',
			'search.date.limitHint' => '一度の検索は最大 1 年分です。長い期間は直近 1 年に切り詰められます。',
			'search.date.pickerHelp' => '期間を選択（最大 1 年）',
			'search.date.range' => ({required Object start, required Object end}) => '${start} – ${end}',
			'search.date.rangeRequired' => '開始日と終了日を選んでください',
			'search.bookmarks.any' => '指定なし',
			'search.bookmarks.tagged' => ({required Object count}) => '${count} users入り',
			'search.direct.illust' => ({required Object id}) => 'イラスト #${id} を開く',
			'search.direct.user' => ({required Object id}) => 'ユーザー #${id} を開く',
			'search.direct.novel' => ({required Object id}) => '小説 #${id} を開く',
			'search.empty.illustrations' => 'イラストは見つかりません',
			'search.empty.novels' => '小説は見つかりません',
			'search.empty.users' => 'ユーザーは見つかりません',
			'user.noPublicWorks' => '公開作品はありません',
			'user.tabs.illustrations' => 'イラスト',
			'user.tabs.manga' => 'マンガ',
			'user.tabs.novels' => '小説',
			'user.tabs.bookmarks' => 'ブックマーク',
			'user.tabs.following' => 'フォロー',
			'user.tabs.profile' => '詳細',
			'user.related.title' => '関連ユーザー',
			'user.related.viewAll' => 'すべて見る',
			'user.related.empty' => '関連ユーザーはいません',
			'user.stats.illustrations' => 'イラスト',
			'user.stats.manga' => 'マンガ',
			'user.stats.novels' => '小説',
			'user.stats.following' => 'フォロー',
			'user.bookmarks.illustManga' => 'イラスト・マンガ',
			_ => null,
		} ?? switch (path) {
			'user.bookmarks.novels' => '小説',
			'user.bookmarks.tag' => 'タグ',
			'user.bookmarks.allTags' => 'すべて',
			'user.bookmarks.uncategorized' => '未分類',
			'user.bookmarks.tagCount' => ({required Object name, required Object count}) => '${name} (${count})',
			'user.empty.illustrations' => 'イラストはありません',
			'user.empty.manga' => 'マンガはありません',
			'user.empty.novels' => '小説はありません',
			'user.empty.bookmarkIllustrations' => '公開イラスト・マンガブックマークはありません',
			'user.empty.bookmarkNovels' => '公開小説ブックマークはありません',
			'user.empty.following' => 'フォロー中のユーザーはいません',
			'user.empty.comment' => 'コメントはありません',
			'user.empty.profile' => '公開プロフィール詳細はありません',
			'user.profile.comment' => 'コメント',
			'user.profile.birthday' => '誕生日',
			'user.profile.region' => '地域',
			'user.profile.job' => '職業',
			'user.profile.webpage' => 'Web サイト',
			'user.profile.twitter' => 'Twitter',
			'user.profile.pawoo' => 'Pawoo',
			'user.profile.openLink' => 'リンクを開く',
			'user.meta.novelChars' => ({required Object count}) => '${count} 文字',
			'user.meta.novelPages' => ({required Object count}) => '${count} ページ',
			'user.error.missingUser' => 'ユーザー ID またはユーザー詳細がありません。',
			'newest.audience.following' => 'フォロー中',
			'newest.audience.mypixiv' => 'マイピク',
			'newest.audience.everyone' => 'みんな',
			'newest.workType.illustManga' => 'イラスト・マンガ',
			'newest.workType.illust' => 'イラスト',
			'newest.workType.manga' => 'マンガ',
			'newest.workType.novel' => '小説',
			'newest.workType.compactArt' => '作品',
			'newest.workType.compactIllust' => 'イラスト',
			'newest.workType.compactManga' => 'マンガ',
			'newest.workType.compactNovel' => '小説',
			'newest.followScope.title' => 'フォロー範囲',
			'newest.followScope.all' => 'すべてのフォロー',
			'newest.followScope.private' => '非公開フォロー',
			'newest.followScope.public' => '公開フォロー',
			'newest.followScope.compactAll' => 'すべて',
			'newest.followScope.compactPrivate' => '非公開',
			'newest.followScope.compactPublic' => '公開',
			'newest.emptyTitle' => '最新作品はありません',
			'newest.compactFilter' => ({required Object workType, required Object scope}) => '${workType} · ${scope}',
			'newest.novelChars' => ({required Object count}) => '${count} 文字',
			'newest.novelPages' => ({required Object count}) => '${count} ページ',
			'newest.empty.following' => 'フォロー中のユーザーの新着はありません',
			'newest.empty.privateFollows' => '非公開フォローの新着はありません',
			'newest.empty.mypixiv' => 'マイピクの新着はありません',
			'newest.empty.everyone' => '新着作品はまだありません',
			'illust.pageJump' => 'ページへ移動',
			'illust.contextMenu.download' => 'ダウンロード',
			'illust.contextMenu.downloadAll' => 'すべてダウンロード',
			'illust.contextMenu.copyImage' => '画像をコピーする',
			'illust.contextMenu.copyLink' => '作品リンクをコピー',
			'illust.contextMenu.openOriginal' => 'Pixiv で開く',
			'illust.imageLabels.original' => 'オリジナル画像',
			'illust.imageLabels.large' => '大きい画像',
			'illust.imageLabels.image' => '画像',
			'illust.toast.downloadAllQueued' => ({required Object count}) => '${count} 枚の画像をダウンロードキューに追加しました',
			'illust.toast.downloadComplete' => ({required Object name}) => '${name} を保存しました',
			'illust.toast.downloadFailed' => 'ダウンロードに失敗しました',
			'illust.toast.copying' => ({required Object label}) => '${label}をコピーしています',
			'illust.toast.copied' => ({required Object label}) => '${label}をコピーしました',
			'illust.toast.copiedValue' => ({required Object label, required Object value}) => '${label}をコピーしました：${value}',
			'illust.toast.copyFailed' => ({required Object label}) => '${label}のコピーに失敗しました',
			'illust.toast.openFailed' => 'Pixiv で作品を開けませんでした',
			'illust.toast.linkCopied' => 'リンクをコピーしました',
			'illust.toast.linkCopyFailed' => 'リンクをコピーできませんでした',
			'illust.toast.alreadyDownloading' => 'このページはすでにダウンロード待ちです',
			'illust.tooltip.play' => 'アニメーションを再生',
			'illust.tooltip.previousImage' => '前の画像',
			'illust.tooltip.nextImage' => '次の画像',
			'illust.tooltip.backToDetail' => '画像詳細に戻る',
			'illust.tooltip.removeBookmark' => 'ブックマークを解除',
			'illust.tooltip.addBookmark' => 'ブックマークに追加',
			'illust.section.tags' => 'タグ',
			'illust.section.caption' => 'キャプション',
			'illust.section.details' => '詳細',
			'illust.section.creator' => '作者',
			'illust.section.recentWorks' => '最近の作品',
			'illust.section.comments' => 'コメント',
			'illust.section.commentsWithCount' => ({required Object count}) => 'コメント（${count}）',
			'illust.section.relatedWorks' => '関連作品',
			'illust.metadata.type' => '種類',
			'illust.metadata.kinds.illust' => 'イラスト',
			'illust.metadata.kinds.manga' => 'マンガ',
			'illust.metadata.kinds.ugoira' => 'うごイラ',
			'illust.metadata.created' => '作成日時',
			'illust.badge.aiArtwork' => 'AI 作品',
			'illust.badge.original' => 'オリジナル',
			'illust.stats.size' => 'サイズ',
			'illust.stats.views' => '閲覧',
			'illust.stats.bookmarks' => 'ブックマーク',
			'illust.stats.pages' => 'ページ',
			'illust.tags.none' => 'タグはありません',
			'illust.tags.tag' => 'タグ',
			'illust.tags.showMore' => ({required Object count}) => '残り ${count} 件のタグを表示',
			'illust.tags.showLess' => 'タグを閉じる',
			'illust.comments.failed' => 'コメントを読み込めませんでした',
			'illust.comments.empty' => 'コメントはまだありません',
			'illust.comments.moreAvailable' => 'さらにコメントがあります',
			'illust.comments.hasReplies' => '返信があります',
			'illust.comments.open' => 'コメントを開く',
			'illust.comments.write' => 'コメントを書く',
			'illust.comments.discardDraftTitle' => 'コメントを閉じますか？',
			'illust.comments.discardDraftMessage' => '送信していないコメントは失われます。',
			'illust.comments.continueEditing' => '編集を続ける',
			'illust.comments.discardDraft' => '下書きを破棄',
			'illust.comments.reply' => '返信',
			'illust.comments.replyingTo' => ({required Object name}) => '${name} に返信中',
			'illust.comments.loadReplies' => '返信を読み込む',
			'illust.comments.loadMoreReplies' => 'さらに返信を読み込む',
			'illust.comments.repliesFailed' => '返信を読み込めませんでした',
			'illust.comments.sendFailed' => 'コメントの送信に失敗しました',
			'illust.comments.delete' => '削除',
			'illust.comments.deleteConfirm' => 'このコメントを削除しますか？',
			'illust.comments.deleteFailed' => 'コメントの削除に失敗しました',
			'illust.comments.inputHint' => 'コメントを書く',
			'illust.comments.replyInputHint' => ({required Object name}) => '${name} に返信',
			'illust.comments.emoji' => '絵文字',
			'illust.comments.stamp' => 'スタンプ',
			'illust.works.failed' => '作品を読み込めませんでした',
			'illust.works.empty' => '表示できる作品はありません',
			'illust.related.failed' => '関連作品を読み込めませんでした',
			'illust.related.empty' => '関連作品はありません',
			'illust.related.viewMore' => '関連作品をもっと見る',
			'novel.detail.images' => '画像',
			'novel.detail.series' => 'シリーズ',
			'novel.detail.content' => '本文',
			'novel.detail.startReading' => '読み始める',
			'novel.detail.continueReading' => ({required Object percent}) => '続きを読む · ${percent}%',
			'novel.detail.totalChars' => ({required Object count}) => '全 ${count} 文字',
			'novel.detail.paragraphCount' => ({required Object count}) => '${count} 段落',
			'novel.detail.segmentCount' => ({required Object count}) => '${count} ページ',
			'novel.reader.title' => '読書',
			'novel.reader.emptyBody' => '本文がありません',
			'novel.reader.embeddedImageUnavailable' => '画像を表示できません',
			'novel.reader.readingProgress' => '読書進捗',
			'novel.reader.fontSize' => '文字サイズ',
			'novel.reader.lineHeight' => '行間',
			'novel.reader.lineSpacingCompact' => '狭め',
			'novel.reader.lineSpacingRegular' => '標準',
			'novel.reader.lineSpacingRelaxed' => '広め',
			'novel.reader.pageMode' => 'ページ送り',
			'novel.reader.pageModeScroll' => 'スクロール',
			'novel.reader.pageModePaged' => 'ページ',
			'novel.reader.volumeKeys' => '音量キーで読む',
			'novel.reader.volumeKeysHelp' => '音量下で先へ、音量上で前へ読み進めます。',
			'novel.reader.returnTo' => ({required Object percent}) => '${percent}%に戻る',
			'novel.reader.startAutoScroll' => '自動スクロール開始',
			'novel.reader.pauseAutoScroll' => '自動スクロール一時停止',
			'novel.reader.autoScrollSpeed' => 'スクロール速度',
			'novel.reader.chapterNumber' => ({required Object number}) => '第 ${number} 章',
			'novel.reader.pageJump' => ({required Object page}) => '${page} ページへ',
			'novel.reader.previousChapter' => '前の章',
			'novel.reader.nextChapter' => '次の章',
			'novel.reader.progressValue' => ({required Object percent}) => '${percent}%',
			'novel.reader.pageStatus' => ({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%',
			'novel.reader.markerSet' => 'ここにしおりを挟む',
			'novel.reader.markerMenu' => 'しおり',
			'novel.reader.markerJump' => ({required Object page}) => 'しおりへ移動（${page} ページ）',
			'novel.reader.markerUpdate' => '現在の位置に更新',
			'novel.reader.markerRemove' => 'しおりを外す',
			'novel.reader.markerFailed' => 'しおりを変更できませんでした',
			'novel.reader.speedVerySlow' => 'とてもゆっくり',
			'novel.reader.speedSlow' => 'ゆっくり',
			'novel.reader.speedNormal' => '標準',
			'novel.reader.speedFast' => '速い',
			'novel.reader.speedVeryFast' => 'とても速い',
			'novel.reader.more' => 'その他',
			'novel.reader.openDetail' => '小説の詳細',
			'novel.reader.comments' => 'コメント',
			'novel.reader.copyLink' => 'リンクをコピー',
			'novel.reader.appearance' => '表示設定',
			'novel.reader.contents' => '目次',
			'novel.reader.illustrationsCount' => ({required Object count}) => '挿絵 · ${count}',
			'novel.reader.progressStatus' => ({required Object percent, required Object minutes}) => '${percent}% · この章はあと約${minutes}分',
			'novel.reader.progressBubble' => ({required Object chapter, required Object percent}) => '${chapter} · ${percent}%',
			'novel.reader.illustrations' => '挿絵',
			'novel.reader.closeSidebar' => '閉じる',
			'novel.reader.illustrationAt' => ({required Object number}) => '挿絵 ${number}',
			'novel.reader.linkedWork' => '作品',
			'novel.reader.linkedWorkAt' => ({required Object number}) => 'リンク作品 ${number}',
			'novel.reader.openLinkedWork' => '作品を開く',
			'novel.reader.openIllustration' => '画像を開く',
			'novel.reader.theme' => 'テーマ',
			'novel.reader.themeApp' => 'アプリ',
			'novel.reader.themeWhite' => '白',
			'novel.reader.themePaper' => 'ペーパー',
			'novel.reader.themeGreen' => 'グリーン',
			'novel.reader.themeNight' => 'ナイト',
			'novel.reader.themeBlack' => '黒',
			'novel.reader.font' => 'フォント',
			'novel.reader.fontSans' => 'ゴシック',
			'novel.reader.fontSerif' => '明朝',
			'novel.reader.fontKai' => '楷書',
			'novel.reader.margins' => '余白',
			'novel.reader.marginsNarrow' => '狭い',
			'novel.reader.marginsRegular' => '標準',
			'novel.reader.marginsWide' => '広い',
			'novel.reader.pageAnimation' => 'ページ送りの効果',
			'novel.reader.pageAnimationSlide' => 'スライド',
			'novel.reader.pageAnimationCover' => 'カバー',
			'novel.reader.pageAnimationNone' => 'なし',
			'novel.reader.tapZones' => 'タップ領域',
			'novel.reader.tapZonesSides' => '左右でめくる',
			'novel.reader.tapZonesForward' => '常に次へ',
			'novel.reader.indent' => '行頭の字下げ',
			'novel.reader.shortcuts' => 'キーボードショートカット',
			'novel.reader.shortcutNextScreen' => '次の画面・ページ',
			'novel.reader.shortcutPreviousScreen' => '前の画面・ページ',
			'novel.reader.shortcutLines' => '3行スクロール（ページ表示ではページ送り）',
			'novel.reader.shortcutChapters' => '前の章 / 次の章',
			'novel.reader.shortcutEnds' => '先頭 / 末尾',
			'novel.reader.shortcutContents' => '目次',
			'novel.reader.shortcutEscape' => '選択解除・パネルを閉じる・バーを隠す・終了',
			'novel.reader.shortcutsHint' => 'Space / ← → でページ送り · [ ] 章移動 · T 目次',
			'novel.reader.theEnd' => 'おわり',
			'novel.reader.workUnavailable' => 'この作品は利用できません',
			'novel.reader.workHidden' => 'この作品は表示できません',
			'novel.reader.workPage' => ({required Object page}) => '${page} ページ目',
			'novel.reader.seriesNext' => 'シリーズの次の話',
			'novel.reader.seriesNextUnavailable' => 'まだ読めません',
			'novel.reader.seriesPrevious' => ({required Object title}) => '前の話：${title}',
			'follow.tooltipFollow' => 'ユーザーをフォロー',
			'follow.tooltipUnfollow' => 'フォロー解除',
			'follow.followed' => 'フォロー中',
			'follow.follow' => 'フォロー',
			'follow.restrictTitle' => 'フォローの公開範囲',
			'richText.twitterUser' => ({required Object username}) => 'Twitter：${username}',
			'richText.illustId' => ({required Object id}) => 'イラスト ID：${id}',
			'richText.userId' => ({required Object id}) => 'ユーザー ID：${id}',
			'fanbox.accountConnected' => 'ログイン済み',
			'fanbox.updateSession' => 'Cookie を更新',
			'fanbox.title' => 'FANBOX',
			'fanbox.home' => 'フォロー中の投稿',
			'fanbox.feedGroup' => 'フィード',
			'fanbox.supporting' => '支援中の投稿',
			'fanbox.following' => 'フォロー中',
			'fanbox.recommended' => 'クリエイターを探す',
			'fanbox.pixiv' => 'Pixiv のフォロー',
			'fanbox.plans' => '支援中のプラン',
			'fanbox.searchCreators' => 'クリエイター',
			'fanbox.searchTags' => 'タグ',
			'fanbox.notices' => '通知',
			'fanbox.messages' => 'メッセージ',
			'fanbox.bookmarks' => '保存した投稿',
			'fanbox.login' => 'FANBOX にログイン',
			'fanbox.cookieHint' => 'FANBOXSESSID の値または FANBOXSESSID=値を貼り付け',
			'fanbox.importSession' => 'ログインファイルを読み込む',
			'fanbox.openWebsite' => 'FANBOX を開く',
			'fanbox.loginHelp' => 'ブラウザでログインし、開発者ツール → Application → Cookies から FANBOXSESSID をコピーしてください。Pixiv とは別のログインです。',
			'fanbox.logout' => 'ログアウト',
			'fanbox.empty' => 'まだありません',
			'fanbox.loadMore' => 'もっと見る',
			'fanbox.searchHint' => 'クリエイター名、ID またはタグ',
			'fanbox.creatorId' => 'ID でクリエイターを開く',
			'fanbox.posts' => '投稿',
			'fanbox.creatorPlans' => 'クリエイターのプラン',
			'fanbox.restricted' => ({required Object fee}) => '月額 ¥${fee} 以上の支援で閲覧可能',
			'fanbox.free' => '全体公開',
			'fanbox.readable' => '閲覧できます',
			'fanbox.viewPlans' => '支援プランを見る',
			'fanbox.monthlyFee' => ({required Object fee}) => '月額 ¥${fee}',
			'fanbox.supportOnWebsite' => 'FANBOX でプランを見る',
			'fanbox.follow' => 'フォロー',
			'fanbox.unfollow' => 'フォロー解除',
			'fanbox.like' => 'いいね',
			'fanbox.liked' => 'いいね済み',
			'fanbox.comments' => 'コメント',
			'fanbox.reply' => '返信',
			'fanbox.commentHint' => 'コメントを入力',
			'fanbox.deleteComment' => 'コメントを削除',
			'fanbox.deleteConfirm' => 'このコメントを削除しますか？',
			'fanbox.send' => '送信',
			'fanbox.save' => '投稿を保存',
			'fanbox.saved' => '保存済み',
			'fanbox.download' => 'ダウンロード',
			'fanbox.downloadAll' => 'メディアをすべて保存',
			'fanbox.downloadCreator' => '投稿を一括ダウンロード',
			'fanbox.fanCard' => 'ファンカード',
			'fanbox.previous' => '前の投稿',
			'fanbox.next' => '次の投稿',
			'fanbox.unknown' => '未対応の形式です。元の投稿を開いてください。',
			'fanbox.openOriginal' => '元の投稿を開く',
			'fanbox.openLink' => 'リンクを開く',
			'fanbox.sessionExpired' => 'FANBOX セッションが無効か期限切れです。再ログインしてください。',
			'fanbox.requestFailed' => 'FANBOX を読み込めません。接続を確認して再試行してください。',
			'fanbox.accessDenied' => 'FANBOX がリクエストを拒否しました。閲覧権限を確認するかサイトを開いてください。',
			'fanbox.environmentBlocked' => 'FANBOX が現在の環境からのリクエストを拒否しました。ネットワークやプロキシが原因の可能性があります。',
			'fanbox.signInAgainRequired' => 'この投稿を開くには、アプリでもう一度 FANBOX にログインする必要があります。FANBOX の公式ページでも読めます。閲覧権限がないという意味ではありません。',
			'fanbox.signInAgain' => 'もう一度ログイン',
			'fanbox.readOnWebsite' => 'FANBOX のページで読む',
			'fanbox.readOnWebsiteHelp' => 'FANBOX の公式ページです。ページ側のログイン状態を使い、このブラウザの確認を求められることがあります。',
			'fanbox.postRefused' => 'この投稿を開けませんでした',
			'fanbox.plansUnlocking' => 'この投稿を閲覧できるプラン',
			'fanbox.plansLower' => 'この投稿を閲覧できないプラン',
			'fanbox.noPlanUnlocks' => ({required Object fee}) => '現在、月額 ¥${fee} 以上のプランはありません',
			'fanbox.postId' => ({required Object id}) => '投稿 ${id}',
			'fanbox.removeSaved' => '保存から削除',
			'fanbox.removeSavedConfirm' => 'この投稿を保存した投稿から削除しますか？',
			'fanbox.rateLimited' => 'リクエストが多すぎます。しばらくお待ちください。',
			'fanbox.loginFailed' => 'セッションを確認できません。Cookie とプロキシ設定を確認してください。',
			'fanbox.working' => '処理中',
			'fanbox.cancel' => 'キャンセル',
			'fanbox.retry' => '再試行',
			'fanbox.done' => '完了',
			'fanbox.newNotice' => '未読',
			'fanbox.unknownNotice' => 'FANBOX のお知らせ',
			'fanbox.chooseFolder' => '保存先を選択',
			'fanbox.unsupportedUrl' => 'このリンクは開けません。',
			'fanbox.restrictedInfo' => '投稿カードは表示されますが、本文の閲覧には条件を満たす支援が必要です。',
			'fanbox.noPlans' => 'プランがありません',
			'fanbox.downloadPreparing' => '閲覧可能な投稿を収集中',
			'fanbox.downloadQueued' => ({required Object count}) => '${count} 件のファイルをダウンロードキューに追加しました',
			'fanbox.downloadNothingNew' => 'これらのファイルはすべてダウンロード待ちです',
			'fanbox.browserLogin' => 'ブラウザーでログイン',
			'fanbox.manualLogin' => 'Cookie を手動で入力',
			'fanbox.browserHelp' => '公式ページでログインしてください。セッションの確認後、このウィンドウは自動的に閉じます。',
			'fanbox.browserCheck' => 'ログインしました',
			'fanbox.browserCheckFailed' => '確認に失敗しました。「ログインしました」で再試行してください。',
			'fanbox.browserUnavailable' => 'ログインページを開くか読み取ることができません。再試行するか Cookie を手動入力してください。',
			'fanbox.browserProxyUnsupported' => 'このブラウザーは設定されたプロキシを使用できません。対応する HTTP/SOCKS5 プロキシ、システムプロキシ、または Cookie の手動入力を使用してください。',
			'fanbox.browserCleanupFailed' => 'ログアウトしましたが、ブラウザーデータを削除できませんでした。次回のログイン前に再試行します。',
			'fanbox.browserTimedOut' => 'ログインがタイムアウトしました。ウィンドウを閉じてやり直してください。',
			'fanbox.browserBusy' => '別のログインウィンドウを終了中です。しばらくしてから再試行してください。',
			'fanbox.runtimeTitle' => 'ログイン用コンポーネントのインストール',
			'fanbox.runtimeMissing' => 'WebView2 Runtime がないか、利用できません。インストール後、再確認してください。',
			'fanbox.runtimeInstall' => 'Microsoft から WebView2 を入手',
			'fanbox.runtimeHelp' => 'Microsoft のサイトで Evergreen Runtime を選択してください。オンラインインストールに失敗した場合はスタンドアロン版を利用できます。他のアプリ機能には影響しません。',
			'fanbox.runtimeRecheck' => '再確認',
			'pixivision.title' => 'pixivision',
			'pixivision.searchHint' => 'pixivision を検索',
			'pixivision.latest' => '新着',
			'pixivision.ranking' => '月間ランキング',
			'pixivision.recommended' => 'おすすめ',
			'pixivision.tags' => 'タグ',
			'pixivision.allCategories' => 'すべてのカテゴリ',
			'pixivision.empty' => '記事がありません',
			'pixivision.requestFailed' => '読み込みに失敗しました。再試行してください。',
			'pixivision.loadMore' => 'もっと見る',
			'pixivision.openOriginal' => '元の記事を開く',
			'pixivision.openFailed' => 'リンクを開けません',
			'pixivision.translations' => '他の言語',
			'pixivision.previous' => '前の記事',
			'pixivision.next' => '次の記事',
			'pixivision.unsupported' => 'このコンテンツは元の記事でご覧いただけます。',
			'pixivision.userId' => ({required Object id}) => 'User ID: ${id}',
			'pixivision.userName' => ({required Object name}) => 'ユーザー: ${name}',
			'artworkCard.ai' => 'AI',
			'artworkCard.ugoira' => 'うごイラ',
			'artworkCard.semantics' => ({required Object title, required Object author}) => '${title}（${author}）',
			'artworkCard.menuHeader' => ({required Object title, required Object author}) => '${title} · ${author}',
			'artworkCard.openAuthor' => '作者を開く',
			'illustDetail.downloadGif' => 'GIF をダウンロード',
			'illustDetail.copyGif' => 'GIF をコピー',
			'illustDetail.pause' => '一時停止',
			'illustDetail.ugoira.metadata' => 'うごイラの情報を読み込み中',
			'illustDetail.ugoira.frames' => 'フレームをダウンロード中',
			'illustDetail.ugoira.extracting' => 'フレームを展開中',
			'illustDetail.ugoira.preparing' => '再生を準備中',
			'illustDetail.ugoira.composing' => 'GIF を作成中',
			'illustDetail.ugoira.saving' => 'GIF を保存中',
			'illustDetail.bookmarkCount' => ({required Object count}) => 'ブックマーク ${count}',
			'illustDetail.copyId' => 'ID をコピー',
			'illustDetail.views' => ({required Object count}) => '閲覧 ${count}',
			'illustDetail.pages' => ({required Object count}) => '${count} ページ',
			'illustDetail.copyTag' => 'タグをコピー',
			'illustDetail.allComments' => ({required Object count}) => 'コメント ${count} 件をすべて見る',
			'illustDetail.moreRelated' => 'もっと見る',
			'illustDetail.missing' => '作品が存在しないか、閲覧できません',
			'viewer.counter' => ({required Object page, required Object total}) => '${page} / ${total}',
			'viewer.counterLabel' => ({required Object total, required Object page}) => '${total} 枚中 ${page} 枚目',
			'viewer.loading' => '元画像を読み込み中',
			'userPage.copyLink' => 'プロフィールのリンクをコピー',
			'userPage.linkCopied' => 'リンクをコピーしました',
			'userPage.openInBrowser' => 'ブラウザで開く',
			'userPage.copyBio' => '自己紹介をコピー',
			'userPage.bioCopied' => '自己紹介をコピーしました',
			'userPage.copyFailed' => 'コピーできませんでした',
			'userPage.openFailed' => 'リンクを開けませんでした',
			'novelDetail.missing' => '小説が存在しないか、閲覧できません',
			'novelDetail.bookmark' => 'ブックマーク',
			'novelDetail.bookmarked' => 'ブックマーク済み',
			'novelDetail.bookmarks' => ({required Object count}) => 'ブックマーク ${count}',
			'novelDetail.related' => '関連小説',
			'novelDetail.noRelated' => '関連小説はありません',
			'novelDetail.authorNovels' => '作者のほかの小説',
			'novelDetail.original' => 'オリジナル',
			'novelDetail.readingTime' => ({required Object minutes}) => '約 ${minutes} 分',
			'novelDetail.readingTimeHours' => ({required Object hours, required Object minutes}) => '約 ${hours} 時間 ${minutes} 分',
			'novelDetail.readingTimeWholeHours' => ({required Object hours}) => '約 ${hours} 時間',
			'novelDetail.factPublished' => '公開日',
			'novelDetail.chapterCount' => ({required Object count}) => '${count} 章',
			'novelDetail.sectionCount' => ({required Object count}) => '${count} セクション',
			'novelDetail.views' => ({required Object count}) => '閲覧 ${count}',
			'novelDetail.partOf' => ({required Object part, required Object total}) => '第 ${part} 話 / 全 ${total} 話',
			'novelDetail.previousPart' => '前の話',
			'novelDetail.nextPart' => '次の話',
			'novelDetail.partsBetween' => '間の話',
			'novelDetail.allParts' => ({required Object count}) => '全 ${count} 話を見る',
			'novelDetail.seriesFailed' => 'シリーズを読み込めませんでした',
			'commentsPage.empty' => 'まだコメントはありません。最初のコメントを書きましょう',
			'searchPage.minWidth' => '最小の幅',
			'searchPage.minHeight' => '最小の高さ',
			'searchPage.clearFilters' => '絞り込みを解除',
			'searchPage.noUserFilters' => 'ユーザー検索には絞り込みがありません',
			'downloadsPage.all' => 'すべて',
			'downloadsPage.unfinished' => '未完了',
			'downloadsPage.nothingUnfinished' => '未完了のダウンロードはありません',
			'downloadsPage.nothingDone' => 'まだダウンロードしていません',
			'downloadsPage.failedGroup' => ({required Object count}) => '失敗 ${count} 件',
			'loginPage.intro' => 'ブラウザで pixiv アカウントにログインしてから、ここに戻ってください',
			'loginPage.signIn' => 'ブラウザでログイン',
			'loginPage.waiting' => 'ブラウザでログインを完了してください',
			'loginPage.reopen' => 'ブラウザをもう一度開く',
			'fanboxPage.groupFeed' => 'フィード',
			'fanboxPage.groupDiscover' => '見つける',
			'fanboxPage.groupMine' => 'マイページ',
			'fanboxPage.shortTitles.home' => 'フィード',
			'fanboxPage.shortTitles.supporting' => '支援中',
			'fanboxPage.searchPlaceholder' => 'FANBOX を検索',
			'fanboxPage.openPost' => ({required Object id}) => '投稿 ${id} を開く',
			'fanboxPage.openCreator' => ({required Object id}) => 'クリエイター @${id} を開く',
			'fanboxPage.creatorMissing' => 'このクリエイターは存在しません',
			'fanboxPage.postMissing' => '投稿が存在しないか、削除されています',
			'fanboxPage.searchCreators' => ({required Object query}) => 'クリエイターを「${query}」で検索',
			'fanboxPage.searchTags' => ({required Object query}) => 'タグを「${query}」で検索',
			'fanboxPage.accountSettings' => 'FANBOX アカウント設定',
			'fanboxPage.localOnly' => '保存した投稿はこの端末にのみ残ります',
			'fanboxPage.creatorPage' => 'クリエイターを開く',
			'fanboxPage.noComments' => 'コメントはまだありません',
			'fanboxPage.collecting' => '投稿を収集中',
			'discoverPage.noArticles' => '現在記事はありません',
			'privacy.label' => '公開範囲',
			'privacy.public' => '公開',
			'privacy.private' => '非公開',
			'bookmarkOptions.title' => 'ブックマーク設定',
			'bookmarkOptions.tags' => 'タグ',
			'bookmarkOptions.addTag' => 'タグを入力して Enter',
			'bookmarkOptions.noTags' => '選べるタグはまだありません',
			'bookmarkOptions.remove' => 'ブックマークを解除',
			'bookmarkOptions.save' => '保存',
			'bookmarkOptions.failed' => 'ブックマークを保存できませんでした',
			'bookmarkOptions.loadFailed' => 'ブックマーク情報を読み込めませんでした',
			'series.title' => 'シリーズ',
			'series.link' => ({required Object title}) => 'シリーズ · ${title}',
			'series.episodes' => ({required Object count}) => '全${count}話',
			'series.concluded' => '完結',
			'series.ongoing' => '連載中',
			'series.watch' => '追いかける',
			'series.watching' => '追いかけ中',
			'series.watchFailed' => '追いかけ設定を変更できませんでした',
			'series.startFromFirst' => '第1話から読む',
			'series.empty' => 'このシリーズにはまだ作品がありません',
			'history.title' => '閲覧履歴',
			'history.record' => '閲覧履歴を記録',
			'history.limit' => '保存件数の上限',
			'history.illustrations' => 'イラスト・マンガ',
			'history.novels' => '小説',
			'history.localOnly' => 'この端末にのみ保存されます',
			'history.empty' => '閲覧履歴はまだありません',
			'history.open' => '開く',
			'history.remove' => '閲覧履歴から削除',
			'history.clear' => '閲覧履歴を消去',
			'history.clearMessage' => 'この端末にあるこのアカウントの閲覧履歴を消去します。小説の読書位置は残ります。元に戻せません。',
			'history.clearConfirm' => '消去',
			'history.lowerLimitTitle' => '上限を下げますか？',
			'history.lowerLimitMessage' => ({required Object count}) => 'このアカウントの閲覧履歴の古い順に ${count} 件を削除します。元に戻せません。',
			'history.lowerLimitConfirm' => '削除',
			'history.limitScope' => 'このアカウントのみ',
			'history.resetProgress' => '読書位置をリセット',
			'history.resetProgressMessage' => 'この端末にあるこのアカウントの、各小説の読書位置を消去します。閲覧履歴は残ります。元に戻せません。',
			'history.resetProgressConfirm' => 'リセット',
			'block.title' => 'ブロック',
			'block.localOnly' => 'この端末だけに適用され、pixiv アカウントには影響しません',
			'block.tags' => 'タグ',
			'block.users' => 'ユーザー',
			'block.addTag' => 'タグを追加',
			'block.tagName' => 'タグ名',
			'block.tagPlaceholder' => 'タグ名をそのまま入力',
			'block.emptyTags' => 'ブロックしているタグはありません',
			'block.emptyUsers' => 'ブロックしているユーザーはいません。作者ページや作品のメニューから追加できます',
			'block.remove' => ({required Object name}) => '${name} のブロックを解除',
			'block.tagExists' => 'このタグはすでにブロックしています',
			'block.add' => '追加',
			'block.tagRequired' => 'タグを入力してください',
			'block.blockUser' => 'このユーザーをブロック',
			'block.unblockUser' => 'このユーザーのブロックを解除',
			'block.blockTag' => 'このタグをブロック',
			'block.confirmTitle' => ({required Object name}) => '${name} をブロックしますか？',
			'block.confirmMessage' => ({required Object name}) => '${name} の作品は、この端末のおすすめ・新着・ランキング・検索結果に表示されなくなります。設定からいつでも解除できます。',
			'block.confirm' => 'ブロック',
			'block.blocked' => ({required Object name}) => '${name} をブロックしました',
			'block.unblocked' => ({required Object name}) => '${name} のブロックを解除しました',
			'block.undo' => '元に戻す',
			'watchlist.title' => '追いかけ中のシリーズ',
			'watchlist.manga' => 'マンガ',
			'watchlist.novels' => '小説',
			'watchlist.emptyManga' => '追いかけ中のマンガはありません',
			'watchlist.emptyNovels' => '追いかけ中の小説はありません',
			'watchlist.unavailable' => 'このシリーズは表示できません',
			'watchlist.updated' => ({required Object date}) => '${date} 更新',
			'profileEdit.title' => 'プロフィール編集',
			'profileEdit.name' => 'ニックネーム',
			'profileEdit.nameRequired' => 'ニックネームを入力してください',
			'profileEdit.gender' => '性別',
			'profileEdit.genderUnknown' => '未設定',
			'profileEdit.genderMale' => '男性',
			'profileEdit.genderFemale' => '女性',
			'profileEdit.birthday' => '誕生日',
			_ => null,
		} ?? switch (path) {
			'profileEdit.notSet' => '未設定',
			'profileEdit.region' => '地域',
			'profileEdit.country' => '国',
			'profileEdit.job' => '職業',
			'profileEdit.website' => 'ウェブサイト',
			'profileEdit.twitter' => 'Twitter',
			'profileEdit.bio' => '自己紹介',
			'profileEdit.save' => '保存',
			'profileEdit.saved' => '保存しました',
			'profileEdit.failed' => '保存できませんでした',
			'profileEdit.discardTitle' => '変更を破棄しますか？',
			'profileEdit.discardMessage' => '変更はまだ保存されていません。',
			'profileEdit.discard' => '破棄',
			'profileEdit.keepEditing' => '編集を続ける',
			'profileEdit.avatar' => 'プロフィール画像',
			'profileEdit.avatarChange' => '画像を変更',
			'profileEdit.avatarHint' => 'JPEG / PNG / WebP、30 MB まで',
			'profileEdit.avatarWorking' => '画像を準備しています',
			'profileEdit.avatarChanged' => '変更済み。保存すると反映されます',
			'profileEdit.avatarPickAgain' => '選び直す',
			'profileEdit.avatarUndo' => '変更を取り消す',
			'profileEdit.avatarTooLarge' => '画像が 30 MB を超えています',
			'profileEdit.avatarUnreadable' => '画像を読み込めません',
			'profileEdit.avatarPrepareFailed' => '画像を処理できません',
			'profileEdit.cropTitle' => 'プロフィール画像を切り抜く',
			'profileEdit.cropZoom' => 'ズーム',
			'profileEdit.cropDone' => '完了',
			'workspaceEdit.title' => '作業環境',
			'workspaceEdit.pc' => 'コンピュータ',
			'workspaceEdit.monitor' => 'モニター',
			'workspaceEdit.tool' => 'ソフト',
			'workspaceEdit.scanner' => 'スキャナー',
			'workspaceEdit.tablet' => 'タブレット',
			'workspaceEdit.mouse' => 'マウス',
			'workspaceEdit.printer' => 'プリンター',
			'workspaceEdit.desktop' => '机の上にあるもの',
			'workspaceEdit.music' => '作業中の音楽',
			'workspaceEdit.desk' => '机',
			'workspaceEdit.chair' => '椅子',
			'workspaceEdit.comment' => 'その他',
			_ => null,
		};
	}
}
