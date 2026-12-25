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
class TranslationsZhHantTw extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsZhHantTw({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhHantTw,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-Hant-TW>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsZhHantTw _root = this; // ignore: unused_field

	@override 
	TranslationsZhHantTw $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsZhHantTw(meta: meta ?? this.$meta);

	// Translations
	@override late final Translations$downloadEntry$zh_Hant_TW downloadEntry = Translations$downloadEntry$zh_Hant_TW.internal(_root);
	@override late final Translations$novelText$zh_Hant_TW novelText = Translations$novelText$zh_Hant_TW.internal(_root);
	@override late final Translations$signOut$zh_Hant_TW signOut = Translations$signOut$zh_Hant_TW.internal(_root);
	@override late final Translations$accounts$zh_Hant_TW accounts = Translations$accounts$zh_Hant_TW.internal(_root);
	@override late final Translations$appSearch$zh_Hant_TW appSearch = Translations$appSearch$zh_Hant_TW.internal(_root);
	@override late final Translations$frost$zh_Hant_TW frost = Translations$frost$zh_Hant_TW.internal(_root);
	@override late final Translations$nativeWindow$zh_Hant_TW nativeWindow = Translations$nativeWindow$zh_Hant_TW.internal(_root);
	@override late final Translations$discover$zh_Hant_TW discover = Translations$discover$zh_Hant_TW.internal(_root);
	@override late final Translations$app$zh_Hant_TW app = Translations$app$zh_Hant_TW.internal(_root);
	@override late final Translations$navigation$zh_Hant_TW navigation = Translations$navigation$zh_Hant_TW.internal(_root);
	@override late final Translations$errors$zh_Hant_TW errors = Translations$errors$zh_Hant_TW.internal(_root);
	@override late final Translations$common$zh_Hant_TW common = Translations$common$zh_Hant_TW.internal(_root);
	@override late final Translations$refresh$zh_Hant_TW refresh = Translations$refresh$zh_Hant_TW.internal(_root);
	@override late final Translations$toast$zh_Hant_TW toast = Translations$toast$zh_Hant_TW.internal(_root);
	@override late final Translations$login$zh_Hant_TW login = Translations$login$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$zh_Hant_TW settings = Translations$settings$zh_Hant_TW.internal(_root);
	@override late final Translations$me$zh_Hant_TW me = Translations$me$zh_Hant_TW.internal(_root);
	@override late final Translations$about$zh_Hant_TW about = Translations$about$zh_Hant_TW.internal(_root);
	@override late final Translations$home$zh_Hant_TW home = Translations$home$zh_Hant_TW.internal(_root);
	@override late final Translations$ranking$zh_Hant_TW ranking = Translations$ranking$zh_Hant_TW.internal(_root);
	@override late final Translations$search$zh_Hant_TW search = Translations$search$zh_Hant_TW.internal(_root);
	@override late final Translations$user$zh_Hant_TW user = Translations$user$zh_Hant_TW.internal(_root);
	@override late final Translations$newest$zh_Hant_TW newest = Translations$newest$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$zh_Hant_TW illust = Translations$illust$zh_Hant_TW.internal(_root);
	@override late final Translations$novel$zh_Hant_TW novel = Translations$novel$zh_Hant_TW.internal(_root);
	@override late final Translations$follow$zh_Hant_TW follow = Translations$follow$zh_Hant_TW.internal(_root);
	@override late final Translations$richText$zh_Hant_TW richText = Translations$richText$zh_Hant_TW.internal(_root);
	@override late final Translations$fanbox$zh_Hant_TW fanbox = Translations$fanbox$zh_Hant_TW.internal(_root);
	@override late final Translations$pixivision$zh_Hant_TW pixivision = Translations$pixivision$zh_Hant_TW.internal(_root);
	@override late final Translations$artworkCard$zh_Hant_TW artworkCard = Translations$artworkCard$zh_Hant_TW.internal(_root);
	@override late final Translations$illustDetail$zh_Hant_TW illustDetail = Translations$illustDetail$zh_Hant_TW.internal(_root);
	@override late final Translations$viewer$zh_Hant_TW viewer = Translations$viewer$zh_Hant_TW.internal(_root);
	@override late final Translations$userPage$zh_Hant_TW userPage = Translations$userPage$zh_Hant_TW.internal(_root);
	@override late final Translations$novelDetail$zh_Hant_TW novelDetail = Translations$novelDetail$zh_Hant_TW.internal(_root);
	@override late final Translations$commentsPage$zh_Hant_TW commentsPage = Translations$commentsPage$zh_Hant_TW.internal(_root);
	@override late final Translations$searchPage$zh_Hant_TW searchPage = Translations$searchPage$zh_Hant_TW.internal(_root);
	@override late final Translations$downloadsPage$zh_Hant_TW downloadsPage = Translations$downloadsPage$zh_Hant_TW.internal(_root);
	@override late final Translations$loginPage$zh_Hant_TW loginPage = Translations$loginPage$zh_Hant_TW.internal(_root);
	@override late final Translations$fanboxPage$zh_Hant_TW fanboxPage = Translations$fanboxPage$zh_Hant_TW.internal(_root);
	@override late final Translations$discoverPage$zh_Hant_TW discoverPage = Translations$discoverPage$zh_Hant_TW.internal(_root);
	@override late final Translations$privacy$zh_Hant_TW privacy = Translations$privacy$zh_Hant_TW.internal(_root);
	@override late final Translations$bookmarkOptions$zh_Hant_TW bookmarkOptions = Translations$bookmarkOptions$zh_Hant_TW.internal(_root);
	@override late final Translations$series$zh_Hant_TW series = Translations$series$zh_Hant_TW.internal(_root);
	@override late final Translations$history$zh_Hant_TW history = Translations$history$zh_Hant_TW.internal(_root);
	@override late final Translations$block$zh_Hant_TW block = Translations$block$zh_Hant_TW.internal(_root);
	@override late final Translations$watchlist$zh_Hant_TW watchlist = Translations$watchlist$zh_Hant_TW.internal(_root);
	@override late final Translations$profileEdit$zh_Hant_TW profileEdit = Translations$profileEdit$zh_Hant_TW.internal(_root);
	@override late final Translations$workspaceEdit$zh_Hant_TW workspaceEdit = Translations$workspaceEdit$zh_Hant_TW.internal(_root);
}

// Path: downloadEntry
class Translations$downloadEntry$zh_Hant_TW extends Translations$downloadEntry$en_US {
	Translations$downloadEntry$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get retryFailed => '重試失敗';
	@override String get clearCompleted => '清除已完成';
	@override String get viewAll => '查看全部';
	@override String get viewDownloads => '查看下載';
}

// Path: novelText
class Translations$novelText$zh_Hant_TW extends Translations$novelText$en_US {
	Translations$novelText$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get loadFailed => '正文載入失敗';
}

// Path: signOut
class Translations$signOut$zh_Hant_TW extends Translations$signOut$en_US {
	Translations$signOut$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '登出 Pixiv？';
	@override String get message => '需要重新登入才能瀏覽。下載紀錄與設定會保留在這台裝置上。';
	@override String get confirm => '登出';
}

// Path: accounts
class Translations$accounts$zh_Hant_TW extends Translations$accounts$en_US {
	Translations$accounts$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get switchAccount => '切換帳號';
	@override String get current => '目前';
	@override String switchTo({required Object name}) => '切換到 ${name}';
	@override String get needsSignIn => '需要重新登入';
	@override String get add => '新增帳號';
	@override String get manage => '管理帳號';
	@override String get signOutOne => '登出此帳號';
	@override String signOutTitle({required Object name}) => '登出 ${name}？';
	@override String get signOutMessage => '此帳號會從應用程式中移除。下載紀錄與設定會保留在這台裝置上。';
	@override String switched({required Object name}) => '已切換到 ${name}';
	@override String get switchFailed => '無法切換帳號';
	@override String get addTitle => '新增帳號';
	@override String get addIntro => '在瀏覽器中登入另一個 Pixiv 帳號，目前帳號保持登入。';
}

// Path: appSearch
class Translations$appSearch$zh_Hant_TW extends Translations$appSearch$en_US {
	Translations$appSearch$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get placeholder => '搜尋 Pixiv';
	@override String get allHistory => '全部紀錄';
	@override String get allTrendingTags => '全部熱門標籤';
	@override String searchIllust({required Object query}) => '在插畫·漫畫中搜尋「${query}」';
	@override String searchNovel({required Object query}) => '在小說中搜尋「${query}」';
	@override String searchUser({required Object query}) => '在使用者中搜尋「${query}」';
	@override String get openGroup => '直接開啟';
	@override String get tagGroup => '標籤補全';
	@override String get noSuggestions => '沒有建議';
	@override String get suggestionsFailed => '無法載入建議';
}

// Path: frost
class Translations$frost$zh_Hant_TW extends Translations$frost$en_US {
	Translations$frost$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get retry => '重試';
	@override String get error => '錯誤';
	@override String get errorDetails => '錯誤詳細資料';
	@override String get copyDetails => '複製詳細資料';
	@override String get copied => '已複製';
	@override String get loading => '載入中';
	@override String get actionSucceeded => '操作成功';
	@override String get actionFailed => '操作失敗';
	@override String get loadFailed => '載入失敗';
	@override String get noItems => '尚無內容';
	@override String get noMoreItems => '沒有更多內容';
	@override String get pullToRefresh => '下拉重新整理';
	@override String get releaseToRefresh => '放開以重新整理';
	@override String get refreshing => '重新整理中';
	@override String get refreshComplete => '重新整理完成';
	@override String get refreshFailed => '重新整理失敗';
	@override String get previous => '上一個';
	@override String get next => '下一個';
	@override String get back => '返回';
	@override String get more => '更多';
	@override String get expandNavigation => '展開側欄';
	@override String get collapseNavigation => '收合側欄';
	@override String get clearText => '清除文字';
	@override String get search => '搜尋';
	@override String noResults({required Object query}) => '找不到「${query}」的結果';
	@override String get clearSearch => '清除搜尋';
	@override String get dismiss => '關閉';
	@override String get expandText => '展開';
	@override String get collapseText => '收合';
	@override String get showAll => '顯示全部';
	@override String get copy => '複製';
	@override String get clearAll => '全部清除';
	@override String get showPassword => '顯示密碼';
	@override String get hidePassword => '隱藏密碼';
	@override String get chooseDate => '選擇日期';
	@override String get chooseTime => '選擇時間';
	@override String get increment => '增加';
	@override String get decrement => '減少';
	@override String get reorderHandle => '調整順序';
	@override String get sortAscending => '遞增';
	@override String get sortDescending => '遞減';
	@override String get play => '播放';
	@override String get pause => '暫停';
	@override String get loop => '重複播放';
	@override String get live => '直播';
	@override String get mute => '靜音';
	@override String get unmute => '取消靜音';
	@override String get fullscreen => '全螢幕';
	@override String get exitFullscreen => '結束全螢幕';
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '還原';
	@override String get close => '關閉';
	@override String get cancel => '取消';
	@override String get apply => '套用';
	@override String get clear => '清除';
	@override String get choose => '選擇';
	@override String get showInFolder => '在資料夾中顯示';
	@override String selectedCount({required Object count}) => '已選取 ${count} 項';
	@override String pageOf({required Object page, required Object total}) => '第 ${page} 頁，共 ${total} 頁';
	@override String get selectAll => '全選';
	@override String get done => '完成';
	@override String itemPosition({required Object position, required Object total}) => '第 ${position} 項，共 ${total} 項';
	@override String tableDimensions({required Object rows, required Object columns}) => '${rows} 列，${columns} 欄';
	@override String get taskQueued => '等待中';
	@override String get taskRunning => '下載中';
	@override String get taskPaused => '已暫停';
	@override String get taskCompleted => '已完成';
	@override String get taskFailed => '失敗';
	@override String get taskCancelled => '已取消';
	@override String get remove => '移除';
	@override String get seek => '播放位置';
	@override String showReplies({required Object count}) => '顯示 ${count} 則回覆';
	@override String moreMedia({required Object count}) => '還有 ${count} 張圖片';
	@override String navigationCount({required Object count}) => '${count} 項';
	@override String navigationCountOne({required Object count}) => '${count} 項';
	@override String navigationProgress({required Object progress}) => '已完成 ${progress}%';
	@override String get listSeparator => '，';
	@override String retryAfter({required Object seconds}) => '${seconds} 秒後重試';
}

// Path: nativeWindow
class Translations$nativeWindow$zh_Hant_TW extends Translations$nativeWindow$en_US {
	Translations$nativeWindow$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '還原';
	@override String get close => '關閉';
	@override String get illust => '插畫';
	@override String get manga => '漫畫';
	@override String get novel => '小說';
	@override String workFallback({required Object type, required Object id}) => '${type}：${id}';
	@override String workTitle({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}';
	@override String relatedTitle({required Object title}) => '相似作品 · ${title}';
	@override String get user => '使用者';
	@override String userFallback({required Object id}) => '使用者：${id}';
	@override String viewerTitle({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}';
}

// Path: discover
class Translations$discover$zh_Hant_TW extends Translations$discover$en_US {
	Translations$discover$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get searchHint => '搜尋 Pixiv';
	@override String get history => '搜尋紀錄';
	@override String get viewAll => '查看全部';
	@override String get clearHistory => '清除紀錄';
	@override String get deleteHistoryItem => '刪除這筆搜尋記錄';
	@override String get emptyHistory => '搜尋記錄會顯示在這裡';
}

// Path: app
class Translations$app$zh_Hant_TW extends Translations$app$en_US {
	Translations$app$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => 'freepiv';
}

// Path: navigation
class Translations$navigation$zh_Hant_TW extends Translations$navigation$en_US {
	Translations$navigation$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get backToFirst => '回到第一頁';
	@override String get home => '首頁';
	@override String get search => '搜尋';
	@override String get newest => '最新';
	@override String get ranking => '排行榜';
	@override String get me => '我的';
	@override String get settings => '設定';
	@override String get more => '更多';
	@override String get expand => '展開導覽';
	@override String get collapse => '收合導覽';
	@override String get downloads => '下載';
	@override String get about => '關於';
}

// Path: errors
class Translations$errors$zh_Hant_TW extends Translations$errors$en_US {
	Translations$errors$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get generic => '內容載入失敗，請重試。';
	@override String get connection => '請檢查網路連線後重試。';
	@override String get session => '登入已過期，請重新登入。';
	@override String get forbidden => '你暫無權限查看此內容。';
	@override String get missing => '此內容已無法查看。';
}

// Path: common
class Translations$common$zh_Hant_TW extends Translations$common$en_US {
	Translations$common$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get viewLog => '查看日誌';
	@override String get apply => '套用';
	@override String get reset => '重設';
	@override String get discover => '探索';
	@override String get back => '返回';
	@override String get cancel => '取消';
	@override String get retry => '重試';
	@override String get send => '傳送';
	@override String get filter => '篩選';
	@override String get type => '類型';
	@override String get id => 'ID';
	@override String get error => '錯誤';
	@override String get notFound => '找不到';
	@override String copy({required Object label}) => '複製${label}';
	@override String labelValue({required Object label, required Object value}) => '${label}：${value}';
	@override String errorWithCause({required Object message, required Object cause}) => '${message}：${cause}';
	@override String get errorDetails => '錯誤詳情';
	@override String get copyDetails => '複製詳情';
	@override String get detailsCopied => '已複製錯誤詳情';
	@override String get refresh => '重新整理';
}

// Path: refresh
class Translations$refresh$zh_Hant_TW extends Translations$refresh$en_US {
	Translations$refresh$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get pullToRefresh => '下拉重新整理';
	@override String get releaseToRefresh => '放開重新整理';
	@override String get refreshing => '正在重新整理';
	@override String get refreshComplete => '重新整理完成';
	@override String get refreshFailed => '重新整理失敗';
	@override String get pullToLoadMore => '上拉載入更多';
	@override String get releaseToLoad => '放開載入';
	@override String get loading => '載入中';
	@override String get loadComplete => '載入完成';
	@override String get noMoreItems => '沒有更多內容';
	@override String get loadFailed => '載入失敗';
	@override String get lastUpdated => '最後更新 %T';
}

// Path: toast
class Translations$toast$zh_Hant_TW extends Translations$toast$en_US {
	Translations$toast$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get bookmarkFailed => '收藏失敗';
	@override String get followFailed => '關注失敗';
}

// Path: login
class Translations$login$zh_Hant_TW extends Translations$login$en_US {
	Translations$login$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '登入';
	@override String get notSignedIn => '尚未登入 Pixiv';
	@override String signedInAs({required Object name}) => '已登入為 ${name}';
	@override String get signInToPixiv => '登入 Pixiv';
	@override String get signInAgain => '重新登入';
	@override String get openingBrowser => '正在開啟瀏覽器';
	@override String get apiNotInitialized => 'Pixiv API 尚未初始化。';
	@override String get desktopOnly => '系統瀏覽器登入目前僅支援 Linux、macOS 與 Windows。';
	@override String get openedInBrowser => '已在系統瀏覽器開啟 Pixiv 登入。完成登入後請返回應用程式。';
	@override String callbackMissingCode({required Object uri}) => 'Pixiv 回呼缺少 code：${uri}';
	@override String get callbackReceived => '已收到 Pixiv 回呼，正在取得權杖。';
	@override String get browserOpenUnsupported => '目前環境尚未實作系統瀏覽器開啟功能。';
	@override String browserOpenFailed({required Object browser, required Object output}) => '${browser} 無法開啟登入連結：${output}';
	@override String get proxyHint => '如果你使用了網路代理，請在此設定代理地址再進行登入。';
}

// Path: settings
class Translations$settings$zh_Hant_TW extends Translations$settings$en_US {
	Translations$settings$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override late final Translations$settings$theme$zh_Hant_TW theme = Translations$settings$theme$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$language$zh_Hant_TW language = Translations$settings$language$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$images$zh_Hant_TW images = Translations$settings$images$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$downloads$zh_Hant_TW downloads = Translations$settings$downloads$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$proxy$zh_Hant_TW proxy = Translations$settings$proxy$zh_Hant_TW.internal(_root);
	@override late final Translations$settings$account$zh_Hant_TW account = Translations$settings$account$zh_Hant_TW.internal(_root);
}

// Path: me
class Translations$me$zh_Hant_TW extends Translations$me$en_US {
	Translations$me$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get profile => '個人主頁';
	@override String get openProfile => '開啟個人頁';
	@override String get following => '我的關注';
	@override String get followers => '我的粉絲';
	@override String get mypixiv => '好P友';
	@override String get emptyFollowing => '尚無關注使用者';
	@override String get emptyFollowers => '尚無粉絲';
	@override String get emptyMypixiv => '還沒有好P友';
	@override String get about => '關於';
	@override String get settings => '設定';
	@override String get watchlist => '我的追更';
	@override String get history => '瀏覽記錄';
	@override String get editProfile => '編輯資料';
	@override String get workspace => '工作環境';
}

// Path: about
class Translations$about$zh_Hant_TW extends Translations$about$en_US {
	Translations$about$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '關於';
	@override String get appName => 'freepiv';
	@override String get subtitle => '用於瀏覽 Pixiv 內容的輕量客戶端。你可以在這裡查看目前版本、檢查更新並開啟專案下載頁面。';
	@override String get project => '專案';
	@override String get projectPage => '專案首頁';
	@override String get releasePage => '發布頁面';
	@override String get versionInfo => '版本資訊';
	@override String get appVersion => '應用程式版本';
	@override String get latestVersion => '最新版本';
	@override String currentVersion({required Object version, required Object buildNumber}) => '目前版本 ${version}+${buildNumber}';
	@override String get noCachedUpdate => '暫無可用更新';
	@override String get loading => '載入中';
	@override String get community => '社群';
	@override String get telegram => 'Telegram';
	@override String get discord => 'Discord';
	@override String get checkUpdate => '檢查更新';
	@override String get checkingUpdateShort => '檢查中';
	@override String get checkingUpdate => '正在檢查更新';
	@override String get noUpdate => '目前已是最新版本';
	@override String updateAvailable({required Object version, required Object buildNumber}) => '發現新版本 ${version}+${buildNumber}';
	@override String get checkUpdateFailed => '檢查更新失敗';
	@override String get downloadPage => '下載頁面';
	@override String get downloadAssetUnavailable => '找不到適合目前平台的下載項目，已開啟發布頁面。';
	@override String get openDownloadFailed => '開啟下載頁面失敗';
	@override String get openLinkFailed => '開啟連結失敗';
	@override String latestValue({required Object version, required Object buildNumber}) => '最新版本 ${version}+${buildNumber}';
	@override String get downloadUpdate => '下載';
	@override String downloadingUpdate({required Object version, required Object buildNumber}) => '正在下載 ${version}+${buildNumber}';
	@override String get reconnectingUpdate => '連線中斷，正在重新連線';
	@override String updateReady({required Object version, required Object buildNumber}) => '${version}+${buildNumber} 已可安裝';
	@override String get restartToUpdate => '重新啟動並更新';
	@override String get restartingToUpdate => '正在重新啟動以更新';
	@override String get downloadUpdateFailed => '更新下載失敗';
	@override String get installUpdateFailed => '更新安裝失敗';
	@override String get updateUntrusted => '無法驗證更新套件，已拒絕更新';
	@override String get viewUpdate => '查看';
	@override String get restartWithDownloadsTitle => '下載尚未完成，仍要重新啟動？';
	@override String restartWithDownloadsMessage({required Object count}) => '未完成的下載：${count} 項。重新啟動會中斷它們，之後可在下載頁重試。';
	@override String get restartAnyway => '仍要重新啟動';
	@override String get installUpdate => '安裝';
	@override String get confirmInstall => '請在系統對話框中確認安裝';
	@override String get allowInstalls => '請在系統設定中允許 freepiv 安裝應用程式，然後再次點選「安裝」';
	@override String get installWithDownloadsTitle => '下載尚未完成，仍要安裝？';
	@override String installWithDownloadsMessage({required Object count}) => '未完成的下載：${count} 項。安裝會關閉應用程式並中斷它們，之後可在下載頁重試。';
	@override String get installAnyway => '仍要安裝';
	@override String get getInstaller => '取得可自動更新的版本';
	@override String get getInstallerHint => '安裝後可在應用程式內更新，帳號、設定和歷史記錄都會保留。';
}

// Path: home
class Translations$home$zh_Hant_TW extends Translations$home$en_US {
	Translations$home$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => '尚無推薦';
	@override String get emptyMessage => '下拉即可重新取得推薦。';
	@override String get rankings => '排行榜';
	@override String get seeMore => '查看更多';
	@override String get recommended => '推薦';
	@override String get illustrations => '插畫';
	@override String get manga => '漫畫';
	@override String get novels => '小說';
	@override String get users => '使用者';
}

// Path: ranking
class Translations$ranking$zh_Hant_TW extends Translations$ranking$en_US {
	Translations$ranking$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => '暫無排行榜作品';
	@override String get emptyMessage => '下拉即可重新取得排行榜。';
	@override late final Translations$ranking$date$zh_Hant_TW date = Translations$ranking$date$zh_Hant_TW.internal(_root);
	@override late final Translations$ranking$types$zh_Hant_TW types = Translations$ranking$types$zh_Hant_TW.internal(_root);
	@override late final Translations$ranking$modes$zh_Hant_TW modes = Translations$ranking$modes$zh_Hant_TW.internal(_root);
	@override String get r18Section => 'R-18';
}

// Path: search
class Translations$search$zh_Hant_TW extends Translations$search$en_US {
	Translations$search$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get placeholder => '搜尋標籤、作品 ID 或使用者 ID';
	@override String get submit => '搜尋';
	@override String get trendingTags => '熱門標籤';
	@override String get emptyTrendingTitle => '尚無熱門標籤';
	@override String get emptyTrendingMessage => '下拉即可重新取得熱門標籤。';
	@override String get noSuggestions => '沒有候選詞';
	@override late final Translations$search$filters$zh_Hant_TW filters = Translations$search$filters$zh_Hant_TW.internal(_root);
	@override late final Translations$search$type$zh_Hant_TW type = Translations$search$type$zh_Hant_TW.internal(_root);
	@override late final Translations$search$sort$zh_Hant_TW sort = Translations$search$sort$zh_Hant_TW.internal(_root);
	@override late final Translations$search$target$zh_Hant_TW target = Translations$search$target$zh_Hant_TW.internal(_root);
	@override late final Translations$search$contentType$zh_Hant_TW contentType = Translations$search$contentType$zh_Hant_TW.internal(_root);
	@override late final Translations$search$ratio$zh_Hant_TW ratio = Translations$search$ratio$zh_Hant_TW.internal(_root);
	@override late final Translations$search$size$zh_Hant_TW size = Translations$search$size$zh_Hant_TW.internal(_root);
	@override late final Translations$search$date$zh_Hant_TW date = Translations$search$date$zh_Hant_TW.internal(_root);
	@override late final Translations$search$bookmarks$zh_Hant_TW bookmarks = Translations$search$bookmarks$zh_Hant_TW.internal(_root);
	@override late final Translations$search$direct$zh_Hant_TW direct = Translations$search$direct$zh_Hant_TW.internal(_root);
	@override late final Translations$search$empty$zh_Hant_TW empty = Translations$search$empty$zh_Hant_TW.internal(_root);
}

// Path: user
class Translations$user$zh_Hant_TW extends Translations$user$en_US {
	Translations$user$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get noPublicWorks => '尚無公開作品';
	@override late final Translations$user$tabs$zh_Hant_TW tabs = Translations$user$tabs$zh_Hant_TW.internal(_root);
	@override late final Translations$user$related$zh_Hant_TW related = Translations$user$related$zh_Hant_TW.internal(_root);
	@override late final Translations$user$stats$zh_Hant_TW stats = Translations$user$stats$zh_Hant_TW.internal(_root);
	@override late final Translations$user$bookmarks$zh_Hant_TW bookmarks = Translations$user$bookmarks$zh_Hant_TW.internal(_root);
	@override late final Translations$user$empty$zh_Hant_TW empty = Translations$user$empty$zh_Hant_TW.internal(_root);
	@override late final Translations$user$profile$zh_Hant_TW profile = Translations$user$profile$zh_Hant_TW.internal(_root);
	@override late final Translations$user$meta$zh_Hant_TW meta = Translations$user$meta$zh_Hant_TW.internal(_root);
	@override late final Translations$user$error$zh_Hant_TW error = Translations$user$error$zh_Hant_TW.internal(_root);
}

// Path: newest
class Translations$newest$zh_Hant_TW extends Translations$newest$en_US {
	Translations$newest$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override late final Translations$newest$audience$zh_Hant_TW audience = Translations$newest$audience$zh_Hant_TW.internal(_root);
	@override late final Translations$newest$workType$zh_Hant_TW workType = Translations$newest$workType$zh_Hant_TW.internal(_root);
	@override late final Translations$newest$followScope$zh_Hant_TW followScope = Translations$newest$followScope$zh_Hant_TW.internal(_root);
	@override String get emptyTitle => '尚無最新作品';
	@override String compactFilter({required Object workType, required Object scope}) => '${workType} · ${scope}';
	@override String novelChars({required Object count}) => '${count} 字';
	@override String novelPages({required Object count}) => '${count} 頁';
	@override late final Translations$newest$empty$zh_Hant_TW empty = Translations$newest$empty$zh_Hant_TW.internal(_root);
}

// Path: illust
class Translations$illust$zh_Hant_TW extends Translations$illust$en_US {
	Translations$illust$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get pageJump => '跳轉頁碼';
	@override late final Translations$illust$contextMenu$zh_Hant_TW contextMenu = Translations$illust$contextMenu$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$imageLabels$zh_Hant_TW imageLabels = Translations$illust$imageLabels$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$toast$zh_Hant_TW toast = Translations$illust$toast$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$tooltip$zh_Hant_TW tooltip = Translations$illust$tooltip$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$section$zh_Hant_TW section = Translations$illust$section$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$metadata$zh_Hant_TW metadata = Translations$illust$metadata$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$badge$zh_Hant_TW badge = Translations$illust$badge$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$stats$zh_Hant_TW stats = Translations$illust$stats$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$tags$zh_Hant_TW tags = Translations$illust$tags$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$comments$zh_Hant_TW comments = Translations$illust$comments$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$works$zh_Hant_TW works = Translations$illust$works$zh_Hant_TW.internal(_root);
	@override late final Translations$illust$related$zh_Hant_TW related = Translations$illust$related$zh_Hant_TW.internal(_root);
}

// Path: novel
class Translations$novel$zh_Hant_TW extends Translations$novel$en_US {
	Translations$novel$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override late final Translations$novel$detail$zh_Hant_TW detail = Translations$novel$detail$zh_Hant_TW.internal(_root);
	@override late final Translations$novel$reader$zh_Hant_TW reader = Translations$novel$reader$zh_Hant_TW.internal(_root);
}

// Path: follow
class Translations$follow$zh_Hant_TW extends Translations$follow$en_US {
	Translations$follow$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get tooltipFollow => '關注使用者';
	@override String get tooltipUnfollow => '取消關注';
	@override String get followed => '已關注';
	@override String get follow => '關注';
	@override String get restrictTitle => '追蹤方式';
}

// Path: richText
class Translations$richText$zh_Hant_TW extends Translations$richText$en_US {
	Translations$richText$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String twitterUser({required Object username}) => 'Twitter：${username}';
	@override String illustId({required Object id}) => '插畫 ID：${id}';
	@override String userId({required Object id}) => '使用者 ID：${id}';
}

// Path: fanbox
class Translations$fanbox$zh_Hant_TW extends Translations$fanbox$en_US {
	Translations$fanbox$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get accountConnected => '已登入';
	@override String get updateSession => '更新 Cookie';
	@override String get title => 'FANBOX';
	@override String get home => '關注動態';
	@override String get feedGroup => '動態';
	@override String get supporting => '贊助動態';
	@override String get following => '關注的創作者';
	@override String get recommended => '探索創作者';
	@override String get pixiv => 'Pixiv 關注';
	@override String get plans => '已贊助方案';
	@override String get searchCreators => '創作者';
	@override String get searchTags => '標籤';
	@override String get notices => '通知';
	@override String get messages => '訊息';
	@override String get bookmarks => '本機收藏';
	@override String get login => '登入 FANBOX';
	@override String get cookieHint => '貼上 FANBOXSESSID 的值或 FANBOXSESSID=值';
	@override String get importSession => '匯入登入檔案';
	@override String get openWebsite => '開啟 FANBOX 網站';
	@override String get loginHelp => '在瀏覽器登入後，從開發人員工具 → 應用程式 → Cookies 複製 FANBOXSESSID。FANBOX 與 Pixiv 分別登入。';
	@override String get logout => '登出';
	@override String get empty => '暫無內容';
	@override String get loadMore => '載入更多';
	@override String get searchHint => '創作者名稱、ID 或標籤';
	@override String get creatorId => '透過 ID 開啟創作者';
	@override String get posts => '文章';
	@override String get creatorPlans => '創作者方案';
	@override String restricted({required Object fee}) => '贊助達到 ¥${fee}／月可瀏覽';
	@override String get free => '公開文章';
	@override String get readable => '目前可瀏覽';
	@override String get viewPlans => '查看贊助方案';
	@override String monthlyFee({required Object fee}) => '¥${fee}／月';
	@override String get supportOnWebsite => '在 FANBOX 查看方案';
	@override String get follow => '關注';
	@override String get unfollow => '取消關注';
	@override String get like => '按讚';
	@override String get liked => '已按讚';
	@override String get comments => '留言';
	@override String get reply => '回覆';
	@override String get commentHint => '輸入留言';
	@override String get deleteComment => '刪除留言';
	@override String get deleteConfirm => '刪除這則留言？';
	@override String get send => '傳送';
	@override String get save => '收藏文章';
	@override String get saved => '已收藏';
	@override String get download => '下載';
	@override String get downloadAll => '下載全部媒體';
	@override String get downloadCreator => '批次下載創作者文章';
	@override String get fanCard => '粉絲卡';
	@override String get previous => '上一篇';
	@override String get next => '下一篇';
	@override String get unknown => '暫不支援此內容格式，可開啟原文查看。';
	@override String get openOriginal => '開啟原文';
	@override String get openLink => '開啟連結';
	@override String get sessionExpired => 'FANBOX 工作階段無效或已過期，請重新登入。';
	@override String get requestFailed => '無法載入 FANBOX，請檢查網路或重試。';
	@override String get accessDenied => 'FANBOX 拒絕了請求，請檢查存取權限或開啟網站。';
	@override String get environmentBlocked => 'FANBOX 拒絕了來自目前環境的請求，可能與網路或代理有關。';
	@override String get signInAgainRequired => 'FANBOX 要求在本應用程式中重新登入後才提供這篇文章，你也可以在 FANBOX 官方頁面閱讀。這並不代表你沒有閱讀權限。';
	@override String get signInAgain => '重新登入';
	@override String get readOnWebsite => '在 FANBOX 頁面閱讀';
	@override String get readOnWebsiteHelp => '這是 FANBOX 官方頁面，使用頁面自己的登入狀態，可能會要求驗證此瀏覽器。';
	@override String get postRefused => '無法開啟這篇文章';
	@override String get plansUnlocking => '可解鎖本文的方案';
	@override String get plansLower => '不包含本文的方案';
	@override String noPlanUnlocks({required Object fee}) => '目前沒有達到 ¥${fee}／月的方案';
	@override String postId({required Object id}) => '文章 ${id}';
	@override String get removeSaved => '取消收藏';
	@override String get removeSavedConfirm => '要從本機收藏中移除這篇文章嗎？';
	@override String get rateLimited => '請求過於頻繁，請稍後重試。';
	@override String get loginFailed => '無法驗證工作階段，請檢查 Cookie 和代理設定。';
	@override String get working => '處理中';
	@override String get cancel => '取消';
	@override String get retry => '重試';
	@override String get done => '完成';
	@override String get newNotice => '未讀';
	@override String get unknownNotice => 'FANBOX 動態';
	@override String get chooseFolder => '選擇下載資料夾';
	@override String get unsupportedUrl => '無法開啟此連結。';
	@override String get restrictedInfo => '文章卡片會保留，內文需要符合金額要求的贊助方案。';
	@override String get noPlans => '暫無可用方案';
	@override String get downloadPreparing => '正在收集有權瀏覽的文章';
	@override String downloadQueued({required Object count}) => '已加入下載佇列：${count} 個檔案';
	@override String get downloadNothingNew => '這些檔案都已在下載佇列中';
	@override String get browserLogin => '瀏覽器登入';
	@override String get manualLogin => '手動填寫 Cookie';
	@override String get browserHelp => '請在官方頁面完成登入，驗證工作階段成功後會自動關閉登入視窗。';
	@override String get browserCheck => '我已登入';
	@override String get browserCheckFailed => '驗證失敗，請選擇「我已登入」重試。';
	@override String get browserUnavailable => '無法開啟或讀取登入頁面，請重試或手動填寫 Cookie。';
	@override String get browserProxyUnsupported => '登入瀏覽器無法使用目前的代理。請使用支援的 HTTP/SOCKS5 代理、系統代理，或手動填寫 Cookie。';
	@override String get browserCleanupFailed => '已登出，但瀏覽器資料未能清理；下次瀏覽器登入前會重新清理。';
	@override String get browserTimedOut => '登入已逾時，請關閉視窗後重新開始。';
	@override String get browserBusy => '另一個登入視窗尚未關閉，請稍後重試。';
	@override String get runtimeTitle => '安裝登入元件';
	@override String get runtimeMissing => '缺少 WebView2 執行階段或執行階段無法使用，請安裝後重新偵測。';
	@override String get runtimeInstall => '前往微軟下載 WebView2';
	@override String get runtimeHelp => '在微軟網站選擇 Evergreen Runtime；線上安裝失敗時可使用獨立安裝程式。其他應用程式功能不受影響。';
	@override String get runtimeRecheck => '重新偵測';
}

// Path: pixivision
class Translations$pixivision$zh_Hant_TW extends Translations$pixivision$en_US {
	Translations$pixivision$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => 'pixivision';
	@override String get searchHint => '搜尋 pixivision';
	@override String get latest => '最新';
	@override String get ranking => '月榜';
	@override String get recommended => '推薦';
	@override String get tags => '標籤';
	@override String get allCategories => '全部分類';
	@override String get empty => '暫無文章';
	@override String get requestFailed => '內容載入失敗，請重試。';
	@override String get loadMore => '載入更多';
	@override String get openOriginal => '查看原文';
	@override String get openFailed => '無法開啟連結';
	@override String get translations => '其他語言';
	@override String get previous => '上一篇';
	@override String get next => '下一篇';
	@override String get unsupported => '此內容可在原文頁面查看。';
	@override String userId({required Object id}) => 'User ID: ${id}';
	@override String userName({required Object name}) => '使用者: ${name}';
}

// Path: artworkCard
class Translations$artworkCard$zh_Hant_TW extends Translations$artworkCard$en_US {
	Translations$artworkCard$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get ai => 'AI';
	@override String get ugoira => '動圖';
	@override String semantics({required Object title, required Object author}) => '${title}，作者 ${author}';
	@override String menuHeader({required Object title, required Object author}) => '${title} · ${author}';
	@override String get openAuthor => '開啟作者';
}

// Path: illustDetail
class Translations$illustDetail$zh_Hant_TW extends Translations$illustDetail$en_US {
	Translations$illustDetail$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get downloadGif => '下載 GIF';
	@override String get copyGif => '複製 GIF';
	@override String get pause => '暫停';
	@override late final Translations$illustDetail$ugoira$zh_Hant_TW ugoira = Translations$illustDetail$ugoira$zh_Hant_TW.internal(_root);
	@override String bookmarkCount({required Object count}) => '收藏 ${count}';
	@override String get copyId => '複製 ID';
	@override String views({required Object count}) => '${count} 次瀏覽';
	@override String pages({required Object count}) => '${count} 頁';
	@override String get copyTag => '複製標籤';
	@override String allComments({required Object count}) => '查看全部 ${count} 則留言';
	@override String get moreRelated => '查看更多';
	@override String get missing => '作品不存在或無權查看';
}

// Path: viewer
class Translations$viewer$zh_Hant_TW extends Translations$viewer$en_US {
	Translations$viewer$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String counter({required Object page, required Object total}) => '${page} / ${total}';
	@override String counterLabel({required Object page, required Object total}) => '第 ${page} 頁，共 ${total} 頁';
	@override String get loading => '正在載入原圖';
}

// Path: userPage
class Translations$userPage$zh_Hant_TW extends Translations$userPage$en_US {
	Translations$userPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get copyLink => '複製主頁連結';
	@override String get linkCopied => '已複製連結';
	@override String get openInBrowser => '在瀏覽器中開啟';
	@override String get copyBio => '複製簡介';
	@override String get bioCopied => '已複製簡介';
	@override String get copyFailed => '無法複製';
	@override String get openFailed => '無法開啟連結';
}

// Path: novelDetail
class Translations$novelDetail$zh_Hant_TW extends Translations$novelDetail$en_US {
	Translations$novelDetail$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get missing => '小說不存在或無權查看';
	@override String get bookmark => '收藏';
	@override String get bookmarked => '已收藏';
	@override String bookmarks({required Object count}) => '${count} 收藏';
	@override String get related => '相關小說';
	@override String get noRelated => '暫無相關小說';
	@override String get authorNovels => '作者的其他小說';
	@override String get original => '原創';
	@override String readingTime({required Object minutes}) => '約 ${minutes} 分鐘';
	@override String readingTimeHours({required Object hours, required Object minutes}) => '約 ${hours} 小時 ${minutes} 分鐘';
	@override String readingTimeWholeHours({required Object hours}) => '約 ${hours} 小時';
	@override String get factPublished => '發布';
	@override String chapterCount({required Object count}) => '${count} 章';
	@override String sectionCount({required Object count}) => '${count} 節';
	@override String views({required Object count}) => '${count} 瀏覽';
	@override String partOf({required Object part, required Object total}) => '第 ${part} 話 / 共 ${total} 話';
	@override String get previousPart => '上一篇';
	@override String get nextPart => '下一篇';
	@override String get partsBetween => '中間的篇目';
	@override String allParts({required Object count}) => '全部 ${count} 話';
	@override String get seriesFailed => '無法載入系列';
}

// Path: commentsPage
class Translations$commentsPage$zh_Hant_TW extends Translations$commentsPage$en_US {
	Translations$commentsPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get empty => '還沒有留言，來寫第一則';
}

// Path: searchPage
class Translations$searchPage$zh_Hant_TW extends Translations$searchPage$en_US {
	Translations$searchPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get minWidth => '最小寬度';
	@override String get minHeight => '最小高度';
	@override String get clearFilters => '清除篩選';
	@override String get noUserFilters => '使用者搜尋沒有篩選條件';
}

// Path: downloadsPage
class Translations$downloadsPage$zh_Hant_TW extends Translations$downloadsPage$en_US {
	Translations$downloadsPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get all => '全部';
	@override String get unfinished => '未完成';
	@override String get nothingUnfinished => '沒有未完成的下載';
	@override String get nothingDone => '還沒有下載過';
	@override String failedGroup({required Object count}) => '${count} 項失敗';
}

// Path: loginPage
class Translations$loginPage$zh_Hant_TW extends Translations$loginPage$en_US {
	Translations$loginPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get intro => '在瀏覽器中登入 Pixiv 帳號，然後回到這裡';
	@override String get signIn => '在瀏覽器中登入';
	@override String get waiting => '請在瀏覽器中完成登入';
	@override String get reopen => '重新開啟瀏覽器';
}

// Path: fanboxPage
class Translations$fanboxPage$zh_Hant_TW extends Translations$fanboxPage$en_US {
	Translations$fanboxPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get groupFeed => '動態';
	@override String get groupDiscover => '發現';
	@override String get groupMine => '我的';
	@override late final Translations$fanboxPage$shortTitles$zh_Hant_TW shortTitles = Translations$fanboxPage$shortTitles$zh_Hant_TW.internal(_root);
	@override String get searchPlaceholder => '搜尋 FANBOX';
	@override String openPost({required Object id}) => '開啟文章 ${id}';
	@override String openCreator({required Object id}) => '開啟創作者 @${id}';
	@override String get creatorMissing => '沒有這個創作者';
	@override String get postMissing => '文章不存在或已刪除';
	@override String searchCreators({required Object query}) => '搜尋創作者「${query}」';
	@override String searchTags({required Object query}) => '搜尋標籤「${query}」';
	@override String get accountSettings => 'FANBOX 帳號設定';
	@override String get localOnly => '本機書籤只保存在這台裝置上';
	@override String get creatorPage => '開啟創作者';
	@override String get noComments => '還沒有留言';
	@override String get collecting => '正在收集貼文';
}

// Path: discoverPage
class Translations$discoverPage$zh_Hant_TW extends Translations$discoverPage$en_US {
	Translations$discoverPage$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get noArticles => '暫時沒有文章';
}

// Path: privacy
class Translations$privacy$zh_Hant_TW extends Translations$privacy$en_US {
	Translations$privacy$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get label => '公開範圍';
	@override String get public => '公開';
	@override String get private => '私密';
}

// Path: bookmarkOptions
class Translations$bookmarkOptions$zh_Hant_TW extends Translations$bookmarkOptions$en_US {
	Translations$bookmarkOptions$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '收藏選項';
	@override String get tags => '標籤';
	@override String get addTag => '新增標籤，按 Enter 確認';
	@override String get noTags => '還沒有可選的標籤';
	@override String get remove => '移除收藏';
	@override String get save => '儲存';
	@override String get failed => '收藏儲存失敗';
	@override String get loadFailed => '收藏資訊載入失敗';
}

// Path: series
class Translations$series$zh_Hant_TW extends Translations$series$en_US {
	Translations$series$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '系列';
	@override String link({required Object title}) => '系列 · ${title}';
	@override String episodes({required Object count}) => '${count} 話';
	@override String get concluded => '已完結';
	@override String get ongoing => '連載中';
	@override String get watch => '追更';
	@override String get watching => '追更中';
	@override String get watchFailed => '追更操作失敗';
	@override String get startFromFirst => '從第 1 話開始';
	@override String get empty => '這個系列還沒有作品';
}

// Path: history
class Translations$history$zh_Hant_TW extends Translations$history$en_US {
	Translations$history$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '瀏覽記錄';
	@override String get record => '記錄瀏覽歷史';
	@override String get limit => '保存上限';
	@override String get illustrations => '插畫·漫畫';
	@override String get novels => '小說';
	@override String get localOnly => '只保存在這台裝置上';
	@override String get empty => '還沒有瀏覽記錄';
	@override String get open => '開啟';
	@override String get remove => '從瀏覽記錄中刪除';
	@override String get clear => '清空瀏覽記錄';
	@override String get clearMessage => '將清空目前帳號在這台裝置上的瀏覽記錄，小說的閱讀進度會保留。無法復原。';
	@override String get clearConfirm => '清空';
	@override String get lowerLimitTitle => '調低保存上限？';
	@override String lowerLimitMessage({required Object count}) => '將刪除目前帳號最舊的 ${count} 筆瀏覽記錄，無法復原。';
	@override String get lowerLimitConfirm => '刪除';
	@override String get limitScope => '僅目前帳號';
	@override String get resetProgress => '重設閱讀進度';
	@override String get resetProgressMessage => '將清除目前帳號在這台裝置上每部小說的閱讀進度，瀏覽記錄會保留。無法復原。';
	@override String get resetProgressConfirm => '重設';
}

// Path: block
class Translations$block$zh_Hant_TW extends Translations$block$en_US {
	Translations$block$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '封鎖';
	@override String get localOnly => '只在這台裝置上生效，不影響 pixiv 帳號';
	@override String get tags => '標籤';
	@override String get users => '使用者';
	@override String get addTag => '新增標籤';
	@override String get tagName => '標籤名稱';
	@override String get tagPlaceholder => '輸入標籤原文';
	@override String get emptyTags => '還沒有封鎖的標籤';
	@override String get emptyUsers => '還沒有封鎖的使用者，可在作者頁或作品選單中新增';
	@override String remove({required Object name}) => '取消封鎖 ${name}';
	@override String get tagExists => '這個標籤已經在封鎖清單中';
	@override String get add => '新增';
	@override String get tagRequired => '請輸入標籤';
	@override String get blockUser => '封鎖此使用者';
	@override String get unblockUser => '取消封鎖此使用者';
	@override String get blockTag => '封鎖此標籤';
	@override String confirmTitle({required Object name}) => '封鎖 ${name}？';
	@override String confirmMessage({required Object name}) => '${name} 的作品不會再出現在這台裝置的推薦、動態、排行與搜尋結果中。可隨時在設定中取消。';
	@override String get confirm => '封鎖';
	@override String blocked({required Object name}) => '已封鎖 ${name}';
	@override String unblocked({required Object name}) => '已取消封鎖 ${name}';
	@override String get undo => '復原';
}

// Path: watchlist
class Translations$watchlist$zh_Hant_TW extends Translations$watchlist$en_US {
	Translations$watchlist$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '我的追更';
	@override String get manga => '漫畫';
	@override String get novels => '小說';
	@override String get emptyManga => '還沒有追更的漫畫';
	@override String get emptyNovels => '還沒有追更的小說';
	@override String get unavailable => '此系列暫時無法顯示';
	@override String updated({required Object date}) => '${date} 更新';
}

// Path: profileEdit
class Translations$profileEdit$zh_Hant_TW extends Translations$profileEdit$en_US {
	Translations$profileEdit$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '編輯資料';
	@override String get name => '暱稱';
	@override String get nameRequired => '請輸入暱稱';
	@override String get gender => '性別';
	@override String get genderUnknown => '未指定';
	@override String get genderMale => '男';
	@override String get genderFemale => '女';
	@override String get birthday => '生日';
	@override String get notSet => '未設定';
	@override String get region => '地區';
	@override String get country => '國家';
	@override String get job => '職業';
	@override String get website => '網站';
	@override String get twitter => 'Twitter';
	@override String get bio => '簡介';
	@override String get save => '儲存';
	@override String get saved => '已儲存';
	@override String get failed => '儲存失敗';
	@override String get discardTitle => '放棄這些修改？';
	@override String get discardMessage => '修改還沒有儲存。';
	@override String get discard => '放棄';
	@override String get keepEditing => '繼續編輯';
	@override String get avatar => '頭像';
	@override String get avatarChange => '更換頭像';
	@override String get avatarHint => 'JPEG / PNG / WebP，30 MB 以內';
	@override String get avatarWorking => '正在處理圖片';
	@override String get avatarChanged => '已更換，儲存後生效';
	@override String get avatarPickAgain => '重新選擇';
	@override String get avatarUndo => '撤銷更換';
	@override String get avatarTooLarge => '圖片超過 30 MB';
	@override String get avatarUnreadable => '無法讀取這張圖片';
	@override String get avatarPrepareFailed => '無法處理這張圖片';
	@override String get cropTitle => '裁剪頭像';
	@override String get cropZoom => '縮放';
	@override String get cropDone => '完成';
}

// Path: workspaceEdit
class Translations$workspaceEdit$zh_Hant_TW extends Translations$workspaceEdit$en_US {
	Translations$workspaceEdit$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '工作環境';
	@override String get pc => '電腦';
	@override String get monitor => '顯示器';
	@override String get tool => '軟體';
	@override String get scanner => '掃描器';
	@override String get tablet => '繪圖板';
	@override String get mouse => '滑鼠';
	@override String get printer => '印表機';
	@override String get desktop => '桌面上的物品';
	@override String get music => '作畫時聽的音樂';
	@override String get desk => '桌子';
	@override String get chair => '椅子';
	@override String get comment => '其他';
}

// Path: settings.theme
class Translations$settings$theme$zh_Hant_TW extends Translations$settings$theme$en_US {
	Translations$settings$theme$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '外觀';
	@override String get displayMode => '顯示模式';
	@override String get tone => '色調';
	@override String get neutral => '中性';
	@override String get cool => '冷色';
	@override String get warm => '暖色';
	@override String get systemNeutralHint => '跟隨系統時使用中性色';
	@override String get lightAccent => '淺色主色';
	@override String get darkAccent => '深色主色';
	@override String get systemEditingLight => '目前隨系統使用淺色主色';
	@override String get systemEditingDark => '目前隨系統使用深色主色';
	@override String get presetPink => '預設粉色';
	@override String get presetBlue => '蔚藍';
	@override String get presetTeal => '青綠';
	@override String get presetViolet => '紫羅蘭';
	@override String get presetAmber => '琥珀';
	@override String get presetOrange => '橘色';
	@override String get custom => '自訂';
	@override String get defaultAccent => '預設粉色';
	@override String get restoreDefault => '恢復預設粉色';
	@override String get editLightAccent => '自訂淺色主色';
	@override String get editDarkAccent => '自訂深色主色';
	@override String get hue => '色相';
	@override String get saturation => '飽和度';
	@override String get value => '明度';
	@override String get hex => 'HEX 色彩';
	@override String get invalidHex => '請輸入六位 HEX 色彩';
	@override String get preview => '預覽';
	@override String get previewButton => '按鈕';
	@override String get rejectedLight => '此顏色與淺色背景過於接近，部分操作可能無法辨認。請選擇其他顏色。';
	@override String get rejectedDark => '此顏色與深色背景過於接近，部分操作可能無法辨認。請選擇其他顏色。';
	@override String get weakContrast => '此顏色在部分背景上的辨識度較弱。';
	@override String get applyAnyway => '仍要套用';
	@override String get useDefault => '使用預設粉色';
	@override String get saving => '儲存中';
	@override String get saveFailed => '外觀儲存失敗，請重試。';
	@override String get unsaved => '外觀變更尚未儲存。';
	@override String get system => '跟隨系統';
	@override String get light => '淺色';
	@override String get dark => '深色';
	@override String get background => '背景材質';
	@override String get ambientBlur => '環境模糊';
	@override String get mica => '雲母';
	@override String get backgroundOff => '關閉';
	@override String get backgroundIntensity => '強度';
	@override String get systemTransparencyReduced => '系統已降低透明度';
}

// Path: settings.language
class Translations$settings$language$zh_Hant_TW extends Translations$settings$language$en_US {
	Translations$settings$language$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '語言';
	@override String get systemDefault => '跟隨系統';
}

// Path: settings.images
class Translations$settings$images$zh_Hant_TW extends Translations$settings$images$en_US {
	Translations$settings$images$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '圖片';
	@override String get previewQuality => '預覽品質';
	@override String get viewerQuality => '檢視品質';
	@override String get medium => '中等';
	@override String get large => '大圖';
	@override String get original => '原圖';
}

// Path: settings.downloads
class Translations$settings$downloads$zh_Hant_TW extends Translations$settings$downloads$en_US {
	Translations$settings$downloads$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '下載';
	@override String get savePath => '儲存路徑';
	@override String get chooseFolder => '選擇資料夾';
	@override String get dialogTitle => '下載儲存路徑';
	@override String get defaultPath => '預設';
	@override String get customPath => '自訂';
	@override String get systemDownloadsFolder => '系統下載資料夾';
	@override String get noFolderSelected => '尚未選擇資料夾';
	@override String directorySet({required Object path}) => '下載目錄已設定：${path}';
	@override String get directoryUnavailable => '下載目錄不可用';
	@override String get maxConcurrentDownloads => '最大同時下載數量';
	@override String maxConcurrentDownloadsSubtitle({required Object count}) => '目前最多同時下載 ${count} 個任務，後續任務會排隊等待。';
	@override String get tasksTitle => '下載任務';
	@override String get openTasks => '下載任務';
	@override String get openTasksSubtitle => '檢視進度、失敗項目和已儲存檔案';
	@override String get noTasks => '尚無下載任務';
	@override String get noTasksMessage => '下載的圖片會顯示在這裡。';
	@override String get active => '進行中';
	@override String get saved => '已儲存';
	@override String get failed => '失敗';
	@override String get downloading => '正在下載';
	@override String get needsAttention => '需要處理';
	@override String get completed => '已完成';
	@override String get queued => '佇列中';
	@override String get running => '正在下載';
	@override String get paused => '已暫停';
	@override String get downloaded => '已下載';
	@override String get cancelled => '已取消';
	@override String get savePending => '等待儲存';
	@override String get saving => '正在儲存';
	@override String get saveFailed => '儲存失敗';
	@override String get retrySave => '重試儲存';
	@override String get cancel => '取消';
	@override String get deleteTask => '刪除任務';
	@override String get sync => '同步';
	@override String get retryFailed => '重試所有失敗任務';
	@override String get clearCompleted => '清空已完成任務';
	@override String get syncFailed => '下載狀態同步失敗';
	@override String get actionFailed => '下載操作失敗';
	@override String get collapse => '收合';
	@override String get viewAll => '查看全部下載';
	@override String badgeFailures({required Object count}) => '失敗的下載：${count}';
	@override String badgeActive({required Object count}) => '進行中的下載：${count}';
	@override String filesProgress({required Object done, required Object total}) => '${done} / ${total} 個檔案';
	@override String filesFailed({required Object count}) => '${count} 個失敗';
	@override String get files => '檔案';
	@override String collectingPosts({required Object count}) => '正在收集文章 · 已讀取 ${count} 篇';
	@override String moreItems({required Object count}) => '還有 ${count} 項';
	@override String showAll({required Object count}) => '顯示全部 ${count} 個';
	@override String get open => '開啟';
	@override String get showInFolder => '在資料夾中顯示';
	@override String get openWork => '開啟作品';
	@override String filesCount({required Object count}) => '${count} 個檔案';
	@override String get deleteItem => '刪除記錄';
	@override String get expandItem => '顯示檔案';
	@override String get collapseItem => '收起檔案';
}

// Path: settings.proxy
class Translations$settings$proxy$zh_Hant_TW extends Translations$settings$proxy$en_US {
	Translations$settings$proxy$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '網路代理';
	@override String get shortTitle => '代理';
	@override String get subtitle => '儲存後 Pixiv API 和圖片請求會使用所選代理。';
	@override String get open => '設定代理';
	@override String get enabled => '啟用代理';
	@override String get enabledStatus => '代理已開啟';
	@override String get disabledStatus => '直連';
	@override String get protocol => '代理協定';
	@override String get protocolHttp => 'HTTP';
	@override String get protocolSocks => 'SOCKS';
	@override String get address => 'IP 位址';
	@override String get addressHint => '127.0.0.1';
	@override String get port => '連接埠';
	@override String get portHint => '7890';
	@override String get helper => 'IP 和連接埠分開填寫，例如 127.0.0.1 和 7890。';
	@override String get save => '儲存';
	@override String get saved => '代理設定已儲存';
	@override String get saveFailed => '代理設定儲存失敗';
	@override String get required => '啟用代理前需要填寫 IP 和連接埠。';
	@override String get invalid => '請輸入有效的 IP 和連接埠。';
	@override String get hostRequired => '請輸入 IP。';
	@override String get portRequired => '請輸入連接埠。';
	@override String get invalidHost => '請輸入有效的 IP 或主機名稱。';
	@override String get invalidPort => '連接埠範圍為 1-65535。';
	@override String get loadSystem => '取得系統代理';
	@override String get systemLoaded => '已取得系統代理';
	@override String get systemNotFound => '未偵測到系統代理';
	@override String get systemUnsupported => '僅桌面端支援取得系統代理';
	@override String get systemLoadFailed => '取得系統代理失敗';
	@override String entrySubtitleOn({required Object url}) => '已開啟：${url}';
	@override String get entrySubtitleOff => '未開啟';
}

// Path: settings.account
class Translations$settings$account$zh_Hant_TW extends Translations$settings$account$en_US {
	Translations$settings$account$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '帳號';
	@override String get signedOutSubtitle => '登入後顯示 Pixiv 帳號';
	@override String get notSignedIn => '尚未登入';
	@override String get showAi => '顯示 AI 作品';
	@override String get showAiHelp => '這項設定會同步到你的 pixiv 帳號';
	@override String get showAiFailed => '設定修改失敗';
}

// Path: ranking.date
class Translations$ranking$date$zh_Hant_TW extends Translations$ranking$date$en_US {
	Translations$ranking$date$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get label => '日期';
	@override String get latest => '最新';
	@override String get empty => '這一天沒有這個排行';
}

// Path: ranking.types
class Translations$ranking$types$zh_Hant_TW extends Translations$ranking$types$en_US {
	Translations$ranking$types$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插畫';
	@override String get manga => '漫畫';
	@override String get novels => '小說';
}

// Path: ranking.modes
class Translations$ranking$modes$zh_Hant_TW extends Translations$ranking$modes$en_US {
	Translations$ranking$modes$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get day => '每日';
	@override String get dayR18 => '每日 R-18';
	@override String get dayMale => '男性每日';
	@override String get dayMaleR18 => '男性每日 R-18';
	@override String get dayFemale => '女性每日';
	@override String get dayFemaleR18 => '女性每日 R-18';
	@override String get dayAi => 'AI 生成';
	@override String get dayR18Ai => 'AI 生成 R-18';
	@override String get week => '每週';
	@override String get weekR18 => '每週 R-18';
	@override String get weekR18G => '每週 R-18G';
	@override String get weekOriginal => '原創每週';
	@override String get weekRookie => '新人每週';
	@override String get month => '每月';
}

// Path: search.filters
class Translations$search$filters$zh_Hant_TW extends Translations$search$filters$en_US {
	Translations$search$filters$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '搜尋篩選';
	@override String get sort => '排序';
	@override String get target => '目標';
	@override String get date => '日期';
	@override String get bookmarks => '收藏標籤';
	@override String get contentType => '作品類型';
	@override String get ratio => '構圖';
	@override String get size => '最小尺寸';
	@override String get tool => '工具';
	@override String get toolHint => '例如 Photoshop';
	@override String get previewNote => '熱門預覽只顯示一批最多 30 件收藏最多的作品，作品類型、構圖、尺寸和工具篩選不生效。';
	@override String suspended({required Object filters}) => '熱門預覽不使用，切換回來後恢復：${filters}';
	@override String get listSeparator => '、';
}

// Path: search.type
class Translations$search$type$zh_Hant_TW extends Translations$search$type$en_US {
	Translations$search$type$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插畫&漫畫';
	@override String get novel => '小說';
	@override String get user => '使用者';
}

// Path: search.sort
class Translations$search$sort$zh_Hant_TW extends Translations$search$sort$en_US {
	Translations$search$sort$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get newest => '最新';
	@override String get oldest => '最舊';
	@override String get popularPreview => '熱門預覽';
}

// Path: search.target
class Translations$search$target$zh_Hant_TW extends Translations$search$target$en_US {
	Translations$search$target$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get tags => '標籤';
	@override String get exactTags => '精確標籤';
	@override String get titleAndCaption => '標題與說明';
	@override String get text => '內文';
	@override String get keyword => '關鍵字';
}

// Path: search.contentType
class Translations$search$contentType$zh_Hant_TW extends Translations$search$contentType$en_US {
	Translations$search$contentType$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String get illust => '插畫';
	@override String get manga => '漫畫';
	@override String get ugoira => '動圖';
	@override String get illustAndUgoira => '插畫與動圖';
	@override String get all => '插畫、漫畫與動圖';
}

// Path: search.ratio
class Translations$search$ratio$zh_Hant_TW extends Translations$search$ratio$en_US {
	Translations$search$ratio$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String get landscape => '橫圖';
	@override String get portrait => '直圖';
	@override String get square => '正方形';
}

// Path: search.size
class Translations$search$size$zh_Hant_TW extends Translations$search$size$en_US {
	Translations$search$size$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String minWidth({required Object px}) => '寬度 ≥ ${px} px';
	@override String minHeight({required Object px}) => '高度 ≥ ${px} px';
}

// Path: search.date
class Translations$search$date$zh_Hant_TW extends Translations$search$date$en_US {
	Translations$search$date$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get any => '任意日期';
	@override String get today => '今天';
	@override String get days7 => '7 天';
	@override String get month1 => '1 個月';
	@override String get months6 => '6 個月';
	@override String get year1 => '1 年';
	@override String get custom => '自訂';
	@override String get limitHint => '一次搜尋最多涵蓋一年，更長的範圍會被截為最後一年。';
	@override String get pickerHelp => '選擇日期範圍（最多一年）';
	@override String range({required Object start, required Object end}) => '${start} – ${end}';
	@override String get rangeRequired => '請選擇開始和結束日期';
}

// Path: search.bookmarks
class Translations$search$bookmarks$zh_Hant_TW extends Translations$search$bookmarks$en_US {
	Translations$search$bookmarks$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String tagged({required Object count}) => '${count} 收藏標籤';
}

// Path: search.direct
class Translations$search$direct$zh_Hant_TW extends Translations$search$direct$en_US {
	Translations$search$direct$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String illust({required Object id}) => '開啟插畫 #${id}';
	@override String user({required Object id}) => '開啟使用者 #${id}';
	@override String novel({required Object id}) => '開啟小說 #${id}';
}

// Path: search.empty
class Translations$search$empty$zh_Hant_TW extends Translations$search$empty$en_US {
	Translations$search$empty$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '找不到插畫';
	@override String get novels => '找不到小說';
	@override String get users => '找不到使用者';
}

// Path: user.tabs
class Translations$user$tabs$zh_Hant_TW extends Translations$user$tabs$en_US {
	Translations$user$tabs$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插畫';
	@override String get manga => '漫畫';
	@override String get novels => '小說';
	@override String get bookmarks => '收藏';
	@override String get following => '關注';
	@override String get profile => '詳細資訊';
}

// Path: user.related
class Translations$user$related$zh_Hant_TW extends Translations$user$related$en_US {
	Translations$user$related$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '相關使用者';
	@override String get viewAll => '查看全部';
	@override String get empty => '尚無相關使用者';
}

// Path: user.stats
class Translations$user$stats$zh_Hant_TW extends Translations$user$stats$en_US {
	Translations$user$stats$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插畫';
	@override String get manga => '漫畫';
	@override String get novels => '小說';
	@override String get following => '關注';
}

// Path: user.bookmarks
class Translations$user$bookmarks$zh_Hant_TW extends Translations$user$bookmarks$en_US {
	Translations$user$bookmarks$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插畫&漫畫';
	@override String get novels => '小說';
	@override String get tag => '標籤';
	@override String get allTags => '全部';
	@override String get uncategorized => '未分類';
	@override String tagCount({required Object name, required Object count}) => '${name} (${count})';
}

// Path: user.empty
class Translations$user$empty$zh_Hant_TW extends Translations$user$empty$en_US {
	Translations$user$empty$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '尚無插畫';
	@override String get manga => '尚無漫畫';
	@override String get novels => '尚無小說';
	@override String get bookmarkIllustrations => '尚無公開插畫或漫畫收藏';
	@override String get bookmarkNovels => '尚無公開小說收藏';
	@override String get following => '尚無關注使用者';
	@override String get comment => '尚無簡介';
	@override String get profile => '尚無公開詳細資訊';
}

// Path: user.profile
class Translations$user$profile$zh_Hant_TW extends Translations$user$profile$en_US {
	Translations$user$profile$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get comment => '簡介';
	@override String get birthday => '生日';
	@override String get region => '地區';
	@override String get job => '職業';
	@override String get webpage => '主頁';
	@override String get twitter => 'Twitter';
	@override String get pawoo => 'Pawoo';
	@override String get openLink => '開啟連結';
}

// Path: user.meta
class Translations$user$meta$zh_Hant_TW extends Translations$user$meta$en_US {
	Translations$user$meta$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String novelChars({required Object count}) => '${count} 字';
	@override String novelPages({required Object count}) => '${count} 頁';
}

// Path: user.error
class Translations$user$error$zh_Hant_TW extends Translations$user$error$en_US {
	Translations$user$error$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get missingUser => '缺少使用者 ID 或使用者詳細資訊。';
}

// Path: newest.audience
class Translations$newest$audience$zh_Hant_TW extends Translations$newest$audience$en_US {
	Translations$newest$audience$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get following => '關注';
	@override String get mypixiv => '好P友';
	@override String get everyone => '所有人';
}

// Path: newest.workType
class Translations$newest$workType$zh_Hant_TW extends Translations$newest$workType$en_US {
	Translations$newest$workType$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插畫&漫畫';
	@override String get illust => '插畫';
	@override String get manga => '漫畫';
	@override String get novel => '小說';
	@override String get compactArt => '作品';
	@override String get compactIllust => '插畫';
	@override String get compactManga => '漫畫';
	@override String get compactNovel => '小說';
}

// Path: newest.followScope
class Translations$newest$followScope$zh_Hant_TW extends Translations$newest$followScope$en_US {
	Translations$newest$followScope$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '關注範圍';
	@override String get all => '全部關注';
	@override String get private => '私人關注';
	@override String get public => '公開關注';
	@override String get compactAll => '全部';
	@override String get compactPrivate => '私人';
	@override String get compactPublic => '公開';
}

// Path: newest.empty
class Translations$newest$empty$zh_Hant_TW extends Translations$newest$empty$en_US {
	Translations$newest$empty$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get following => '追蹤的人還沒有新作品';
	@override String get privateFollows => '非公開追蹤的人還沒有新作品';
	@override String get mypixiv => '好P友還沒有新作品';
	@override String get everyone => '還沒有新作品';
}

// Path: illust.contextMenu
class Translations$illust$contextMenu$zh_Hant_TW extends Translations$illust$contextMenu$en_US {
	Translations$illust$contextMenu$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get download => '下載';
	@override String get downloadAll => '下載全部';
	@override String get copyImage => '複製圖像';
	@override String get copyLink => '複製作品連結';
	@override String get openOriginal => '在 Pixiv 開啟';
}

// Path: illust.imageLabels
class Translations$illust$imageLabels$zh_Hant_TW extends Translations$illust$imageLabels$en_US {
	Translations$illust$imageLabels$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get original => '原圖';
	@override String get large => '大圖';
	@override String get image => '圖片';
}

// Path: illust.toast
class Translations$illust$toast$zh_Hant_TW extends Translations$illust$toast$en_US {
	Translations$illust$toast$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String downloadAllQueued({required Object count}) => '已加入下載佇列：${count} 張圖片';
	@override String downloadComplete({required Object name}) => '已儲存 ${name}';
	@override String get downloadFailed => '下載失敗';
	@override String copying({required Object label}) => '正在複製${label}';
	@override String copied({required Object label}) => '已複製${label}';
	@override String copiedValue({required Object label, required Object value}) => '已複製${label}：${value}';
	@override String copyFailed({required Object label}) => '複製${label}失敗';
	@override String get openFailed => '無法在 Pixiv 開啟作品';
	@override String get linkCopied => '已複製連結';
	@override String get linkCopyFailed => '無法複製連結';
	@override String get alreadyDownloading => '這一頁已在下載佇列中';
}

// Path: illust.tooltip
class Translations$illust$tooltip$zh_Hant_TW extends Translations$illust$tooltip$en_US {
	Translations$illust$tooltip$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get play => '播放動畫';
	@override String get previousImage => '上一張圖片';
	@override String get nextImage => '下一張圖片';
	@override String get backToDetail => '回到圖片詳細資訊';
	@override String get removeBookmark => '移除收藏';
	@override String get addBookmark => '加入收藏';
}

// Path: illust.section
class Translations$illust$section$zh_Hant_TW extends Translations$illust$section$en_US {
	Translations$illust$section$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get tags => '標籤';
	@override String get caption => '說明';
	@override String get details => '詳細資訊';
	@override String get creator => '作者';
	@override String get recentWorks => '近期作品';
	@override String get comments => '留言';
	@override String commentsWithCount({required Object count}) => '留言（${count}）';
	@override String get relatedWorks => '相似作品';
}

// Path: illust.metadata
class Translations$illust$metadata$zh_Hant_TW extends Translations$illust$metadata$en_US {
	Translations$illust$metadata$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get type => '類型';
	@override late final Translations$illust$metadata$kinds$zh_Hant_TW kinds = Translations$illust$metadata$kinds$zh_Hant_TW.internal(_root);
	@override String get created => '建立時間';
}

// Path: illust.badge
class Translations$illust$badge$zh_Hant_TW extends Translations$illust$badge$en_US {
	Translations$illust$badge$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get aiArtwork => 'AI 作品';
	@override String get original => '原創';
}

// Path: illust.stats
class Translations$illust$stats$zh_Hant_TW extends Translations$illust$stats$en_US {
	Translations$illust$stats$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get size => '尺寸';
	@override String get views => '瀏覽';
	@override String get bookmarks => '收藏';
	@override String get pages => '頁數';
}

// Path: illust.tags
class Translations$illust$tags$zh_Hant_TW extends Translations$illust$tags$en_US {
	Translations$illust$tags$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get none => '沒有標籤';
	@override String get tag => '標籤';
	@override String showMore({required Object count}) => '展開其餘 ${count} 個標籤';
	@override String get showLess => '收起標籤';
}

// Path: illust.comments
class Translations$illust$comments$zh_Hant_TW extends Translations$illust$comments$en_US {
	Translations$illust$comments$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get failed => '留言載入失敗';
	@override String get empty => '尚無留言';
	@override String get moreAvailable => '還有更多留言';
	@override String get hasReplies => '有回覆';
	@override String get open => '開啟留言';
	@override String get write => '撰寫留言';
	@override String get discardDraftTitle => '離開留言？';
	@override String get discardDraftMessage => '尚未送出的留言將會遺失。';
	@override String get continueEditing => '繼續編輯';
	@override String get discardDraft => '捨棄草稿';
	@override String get reply => '回覆';
	@override String replyingTo({required Object name}) => '正在回覆 ${name}';
	@override String get loadReplies => '載入回覆';
	@override String get loadMoreReplies => '載入更多回覆';
	@override String get repliesFailed => '回覆載入失敗';
	@override String get sendFailed => '留言傳送失敗';
	@override String get delete => '刪除';
	@override String get deleteConfirm => '刪除這則留言？';
	@override String get deleteFailed => '留言刪除失敗';
	@override String get inputHint => '寫下留言';
	@override String replyInputHint({required Object name}) => '回覆 ${name}';
	@override String get emoji => '表情';
	@override String get stamp => '貼圖';
}

// Path: illust.works
class Translations$illust$works$zh_Hant_TW extends Translations$illust$works$en_US {
	Translations$illust$works$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get failed => '作品載入失敗';
	@override String get empty => '暫無可顯示作品';
}

// Path: illust.related
class Translations$illust$related$zh_Hant_TW extends Translations$illust$related$en_US {
	Translations$illust$related$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get failed => '相似作品載入失敗';
	@override String get empty => '暫無相似作品';
	@override String get viewMore => '查看更多相似作品';
}

// Path: novel.detail
class Translations$novel$detail$zh_Hant_TW extends Translations$novel$detail$en_US {
	Translations$novel$detail$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get images => '圖片';
	@override String get series => '系列';
	@override String get content => '正文';
	@override String get startReading => '開始閱讀';
	@override String continueReading({required Object percent}) => '繼續閱讀 · ${percent}%';
	@override String totalChars({required Object count}) => '共 ${count} 字';
	@override String paragraphCount({required Object count}) => '${count} 段';
	@override String segmentCount({required Object count}) => '${count} 頁';
}

// Path: novel.reader
class Translations$novel$reader$zh_Hant_TW extends Translations$novel$reader$en_US {
	Translations$novel$reader$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get title => '閱讀';
	@override String get emptyBody => '正文為空';
	@override String get embeddedImageUnavailable => '圖片暫時無法顯示';
	@override String get readingProgress => '閱讀進度';
	@override String get fontSize => '字號';
	@override String get lineHeight => '行距';
	@override String get lineSpacingCompact => '緊湊';
	@override String get lineSpacingRegular => '標準';
	@override String get lineSpacingRelaxed => '寬鬆';
	@override String get pageMode => '翻頁方式';
	@override String get pageModeScroll => '捲動';
	@override String get pageModePaged => '翻頁';
	@override String get volumeKeys => '音量鍵翻讀';
	@override String get volumeKeysHelp => '音量減向後翻讀，音量加向前翻讀。';
	@override String returnTo({required Object percent}) => '回到 ${percent}%';
	@override String get startAutoScroll => '開始自動捲動';
	@override String get pauseAutoScroll => '暫停自動捲動';
	@override String get autoScrollSpeed => '捲動速度';
	@override String chapterNumber({required Object number}) => '第 ${number} 章';
	@override String pageJump({required Object page}) => '跳至第 ${page} 段';
	@override String get previousChapter => '上一章';
	@override String get nextChapter => '下一章';
	@override String progressValue({required Object percent}) => '${percent}%';
	@override String pageStatus({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%';
	@override String get markerSet => '在這裡加書籤';
	@override String get markerMenu => '閱讀書籤';
	@override String markerJump({required Object page}) => '跳到書籤（第 ${page} 段）';
	@override String get markerUpdate => '更新到目前位置';
	@override String get markerRemove => '移除書籤';
	@override String get markerFailed => '書籤操作失敗';
	@override String get speedVerySlow => '非常慢';
	@override String get speedSlow => '慢';
	@override String get speedNormal => '適中';
	@override String get speedFast => '快';
	@override String get speedVeryFast => '非常快';
	@override String get more => '更多';
	@override String get openDetail => '小說詳情';
	@override String get comments => '留言';
	@override String get copyLink => '複製連結';
	@override String get appearance => '外觀';
	@override String get contents => '目錄';
	@override String illustrationsCount({required Object count}) => '插圖 · ${count}';
	@override String progressStatus({required Object percent, required Object minutes}) => '${percent}% · 本章約剩 ${minutes} 分鐘';
	@override String progressBubble({required Object chapter, required Object percent}) => '${chapter} · ${percent}%';
	@override String get illustrations => '插圖';
	@override String get closeSidebar => '關閉';
	@override String illustrationAt({required Object number}) => '插圖 ${number}';
	@override String get linkedWork => '作品';
	@override String linkedWorkAt({required Object number}) => '關聯作品 ${number}';
	@override String get openLinkedWork => '開啟作品';
	@override String get openIllustration => '檢視圖片';
	@override String get theme => '主題';
	@override String get themeApp => '跟隨應用';
	@override String get themeWhite => '白色';
	@override String get themePaper => '紙張';
	@override String get themeGreen => '護眼綠';
	@override String get themeNight => '夜間';
	@override String get themeBlack => '純黑';
	@override String get font => '字體';
	@override String get fontSans => '黑體';
	@override String get fontSerif => '明體';
	@override String get fontKai => '楷體';
	@override String get margins => '邊界';
	@override String get marginsNarrow => '窄';
	@override String get marginsRegular => '適中';
	@override String get marginsWide => '寬';
	@override String get pageAnimation => '翻頁動畫';
	@override String get pageAnimationSlide => '滑動';
	@override String get pageAnimationCover => '覆蓋';
	@override String get pageAnimationNone => '無';
	@override String get tapZones => '點按區域';
	@override String get tapZonesSides => '兩側翻頁';
	@override String get tapZonesForward => '點擊向前';
	@override String get indent => '首行縮排';
	@override String get shortcuts => '鍵盤快速鍵';
	@override String get shortcutNextScreen => '下一屏或下一頁';
	@override String get shortcutPreviousScreen => '上一屏或上一頁';
	@override String get shortcutLines => '捲動三行（分頁時翻頁）';
	@override String get shortcutChapters => '上一章 / 下一章';
	@override String get shortcutEnds => '文首 / 文末';
	@override String get shortcutContents => '目錄';
	@override String get shortcutEscape => '清除選取、關閉面板、隱藏列、離開';
	@override String get shortcutsHint => '空白鍵 / ← → 翻頁 · [ ] 切換章節 · T 目錄';
	@override String get theEnd => '完';
	@override String get workUnavailable => '該作品無法使用';
	@override String get workHidden => '該作品無法顯示';
	@override String workPage({required Object page}) => '第 ${page} 頁';
	@override String get seriesNext => '系列的下一篇';
	@override String get seriesNextUnavailable => '暫時無法閱讀';
	@override String seriesPrevious({required Object title}) => '上一篇：${title}';
}

// Path: illustDetail.ugoira
class Translations$illustDetail$ugoira$zh_Hant_TW extends Translations$illustDetail$ugoira$en_US {
	Translations$illustDetail$ugoira$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get metadata => '正在讀取動圖資訊';
	@override String get frames => '正在下載影格';
	@override String get extracting => '正在解壓影格';
	@override String get preparing => '正在準備播放';
	@override String get composing => '正在合成 GIF';
	@override String get saving => '正在儲存 GIF';
}

// Path: fanboxPage.shortTitles
class Translations$fanboxPage$shortTitles$zh_Hant_TW extends Translations$fanboxPage$shortTitles$en_US {
	Translations$fanboxPage$shortTitles$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get home => '動態';
	@override String get supporting => '贊助';
}

// Path: illust.metadata.kinds
class Translations$illust$metadata$kinds$zh_Hant_TW extends Translations$illust$metadata$kinds$en_US {
	Translations$illust$metadata$kinds$zh_Hant_TW.internal(TranslationsZhHantTw root) : this._root = root, super.internal(root);

	final TranslationsZhHantTw _root; // ignore: unused_field

	// Translations
	@override String get illust => '插畫';
	@override String get manga => '漫畫';
	@override String get ugoira => '動圖';
}

/// The flat map containing all translations for locale <zh-Hant-TW>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZhHantTw {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'downloadEntry.retryFailed' => '重試失敗',
			'downloadEntry.clearCompleted' => '清除已完成',
			'downloadEntry.viewAll' => '查看全部',
			'downloadEntry.viewDownloads' => '查看下載',
			'novelText.loadFailed' => '正文載入失敗',
			'signOut.title' => '登出 Pixiv？',
			'signOut.message' => '需要重新登入才能瀏覽。下載紀錄與設定會保留在這台裝置上。',
			'signOut.confirm' => '登出',
			'accounts.switchAccount' => '切換帳號',
			'accounts.current' => '目前',
			'accounts.switchTo' => ({required Object name}) => '切換到 ${name}',
			'accounts.needsSignIn' => '需要重新登入',
			'accounts.add' => '新增帳號',
			'accounts.manage' => '管理帳號',
			'accounts.signOutOne' => '登出此帳號',
			'accounts.signOutTitle' => ({required Object name}) => '登出 ${name}？',
			'accounts.signOutMessage' => '此帳號會從應用程式中移除。下載紀錄與設定會保留在這台裝置上。',
			'accounts.switched' => ({required Object name}) => '已切換到 ${name}',
			'accounts.switchFailed' => '無法切換帳號',
			'accounts.addTitle' => '新增帳號',
			'accounts.addIntro' => '在瀏覽器中登入另一個 Pixiv 帳號，目前帳號保持登入。',
			'appSearch.placeholder' => '搜尋 Pixiv',
			'appSearch.allHistory' => '全部紀錄',
			'appSearch.allTrendingTags' => '全部熱門標籤',
			'appSearch.searchIllust' => ({required Object query}) => '在插畫·漫畫中搜尋「${query}」',
			'appSearch.searchNovel' => ({required Object query}) => '在小說中搜尋「${query}」',
			'appSearch.searchUser' => ({required Object query}) => '在使用者中搜尋「${query}」',
			'appSearch.openGroup' => '直接開啟',
			'appSearch.tagGroup' => '標籤補全',
			'appSearch.noSuggestions' => '沒有建議',
			'appSearch.suggestionsFailed' => '無法載入建議',
			'frost.retry' => '重試',
			'frost.error' => '錯誤',
			'frost.errorDetails' => '錯誤詳細資料',
			'frost.copyDetails' => '複製詳細資料',
			'frost.copied' => '已複製',
			'frost.loading' => '載入中',
			'frost.actionSucceeded' => '操作成功',
			'frost.actionFailed' => '操作失敗',
			'frost.loadFailed' => '載入失敗',
			'frost.noItems' => '尚無內容',
			'frost.noMoreItems' => '沒有更多內容',
			'frost.pullToRefresh' => '下拉重新整理',
			'frost.releaseToRefresh' => '放開以重新整理',
			'frost.refreshing' => '重新整理中',
			'frost.refreshComplete' => '重新整理完成',
			'frost.refreshFailed' => '重新整理失敗',
			'frost.previous' => '上一個',
			'frost.next' => '下一個',
			'frost.back' => '返回',
			'frost.more' => '更多',
			'frost.expandNavigation' => '展開側欄',
			'frost.collapseNavigation' => '收合側欄',
			'frost.clearText' => '清除文字',
			'frost.search' => '搜尋',
			'frost.noResults' => ({required Object query}) => '找不到「${query}」的結果',
			'frost.clearSearch' => '清除搜尋',
			'frost.dismiss' => '關閉',
			'frost.expandText' => '展開',
			'frost.collapseText' => '收合',
			'frost.showAll' => '顯示全部',
			'frost.copy' => '複製',
			'frost.clearAll' => '全部清除',
			'frost.showPassword' => '顯示密碼',
			'frost.hidePassword' => '隱藏密碼',
			'frost.chooseDate' => '選擇日期',
			'frost.chooseTime' => '選擇時間',
			'frost.increment' => '增加',
			'frost.decrement' => '減少',
			'frost.reorderHandle' => '調整順序',
			'frost.sortAscending' => '遞增',
			'frost.sortDescending' => '遞減',
			'frost.play' => '播放',
			'frost.pause' => '暫停',
			'frost.loop' => '重複播放',
			'frost.live' => '直播',
			'frost.mute' => '靜音',
			'frost.unmute' => '取消靜音',
			'frost.fullscreen' => '全螢幕',
			'frost.exitFullscreen' => '結束全螢幕',
			'frost.minimize' => '最小化',
			'frost.maximize' => '最大化',
			'frost.restore' => '還原',
			'frost.close' => '關閉',
			'frost.cancel' => '取消',
			'frost.apply' => '套用',
			'frost.clear' => '清除',
			'frost.choose' => '選擇',
			'frost.showInFolder' => '在資料夾中顯示',
			'frost.selectedCount' => ({required Object count}) => '已選取 ${count} 項',
			'frost.pageOf' => ({required Object page, required Object total}) => '第 ${page} 頁，共 ${total} 頁',
			'frost.selectAll' => '全選',
			'frost.done' => '完成',
			'frost.itemPosition' => ({required Object position, required Object total}) => '第 ${position} 項，共 ${total} 項',
			'frost.tableDimensions' => ({required Object rows, required Object columns}) => '${rows} 列，${columns} 欄',
			'frost.taskQueued' => '等待中',
			'frost.taskRunning' => '下載中',
			'frost.taskPaused' => '已暫停',
			'frost.taskCompleted' => '已完成',
			'frost.taskFailed' => '失敗',
			'frost.taskCancelled' => '已取消',
			'frost.remove' => '移除',
			'frost.seek' => '播放位置',
			'frost.showReplies' => ({required Object count}) => '顯示 ${count} 則回覆',
			'frost.moreMedia' => ({required Object count}) => '還有 ${count} 張圖片',
			'frost.navigationCount' => ({required Object count}) => '${count} 項',
			'frost.navigationCountOne' => ({required Object count}) => '${count} 項',
			'frost.navigationProgress' => ({required Object progress}) => '已完成 ${progress}%',
			'frost.listSeparator' => '，',
			'frost.retryAfter' => ({required Object seconds}) => '${seconds} 秒後重試',
			'nativeWindow.minimize' => '最小化',
			'nativeWindow.maximize' => '最大化',
			'nativeWindow.restore' => '還原',
			'nativeWindow.close' => '關閉',
			'nativeWindow.illust' => '插畫',
			'nativeWindow.manga' => '漫畫',
			'nativeWindow.novel' => '小說',
			'nativeWindow.workFallback' => ({required Object type, required Object id}) => '${type}：${id}',
			'nativeWindow.workTitle' => ({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}',
			'nativeWindow.relatedTitle' => ({required Object title}) => '相似作品 · ${title}',
			'nativeWindow.user' => '使用者',
			'nativeWindow.userFallback' => ({required Object id}) => '使用者：${id}',
			'nativeWindow.viewerTitle' => ({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}',
			'discover.searchHint' => '搜尋 Pixiv',
			'discover.history' => '搜尋紀錄',
			'discover.viewAll' => '查看全部',
			'discover.clearHistory' => '清除紀錄',
			'discover.deleteHistoryItem' => '刪除這筆搜尋記錄',
			'discover.emptyHistory' => '搜尋記錄會顯示在這裡',
			'app.title' => 'freepiv',
			'navigation.backToFirst' => '回到第一頁',
			'navigation.home' => '首頁',
			'navigation.search' => '搜尋',
			'navigation.newest' => '最新',
			'navigation.ranking' => '排行榜',
			'navigation.me' => '我的',
			'navigation.settings' => '設定',
			'navigation.more' => '更多',
			'navigation.expand' => '展開導覽',
			'navigation.collapse' => '收合導覽',
			'navigation.downloads' => '下載',
			'navigation.about' => '關於',
			'errors.generic' => '內容載入失敗，請重試。',
			'errors.connection' => '請檢查網路連線後重試。',
			'errors.session' => '登入已過期，請重新登入。',
			'errors.forbidden' => '你暫無權限查看此內容。',
			'errors.missing' => '此內容已無法查看。',
			'common.viewLog' => '查看日誌',
			'common.apply' => '套用',
			'common.reset' => '重設',
			'common.discover' => '探索',
			'common.back' => '返回',
			'common.cancel' => '取消',
			'common.retry' => '重試',
			'common.send' => '傳送',
			'common.filter' => '篩選',
			'common.type' => '類型',
			'common.id' => 'ID',
			'common.error' => '錯誤',
			'common.notFound' => '找不到',
			'common.copy' => ({required Object label}) => '複製${label}',
			'common.labelValue' => ({required Object label, required Object value}) => '${label}：${value}',
			'common.errorWithCause' => ({required Object message, required Object cause}) => '${message}：${cause}',
			'common.errorDetails' => '錯誤詳情',
			'common.copyDetails' => '複製詳情',
			'common.detailsCopied' => '已複製錯誤詳情',
			'common.refresh' => '重新整理',
			'refresh.pullToRefresh' => '下拉重新整理',
			'refresh.releaseToRefresh' => '放開重新整理',
			'refresh.refreshing' => '正在重新整理',
			'refresh.refreshComplete' => '重新整理完成',
			'refresh.refreshFailed' => '重新整理失敗',
			'refresh.pullToLoadMore' => '上拉載入更多',
			'refresh.releaseToLoad' => '放開載入',
			'refresh.loading' => '載入中',
			'refresh.loadComplete' => '載入完成',
			'refresh.noMoreItems' => '沒有更多內容',
			'refresh.loadFailed' => '載入失敗',
			'refresh.lastUpdated' => '最後更新 %T',
			'toast.bookmarkFailed' => '收藏失敗',
			'toast.followFailed' => '關注失敗',
			'login.title' => '登入',
			'login.notSignedIn' => '尚未登入 Pixiv',
			'login.signedInAs' => ({required Object name}) => '已登入為 ${name}',
			'login.signInToPixiv' => '登入 Pixiv',
			'login.signInAgain' => '重新登入',
			'login.openingBrowser' => '正在開啟瀏覽器',
			'login.apiNotInitialized' => 'Pixiv API 尚未初始化。',
			'login.desktopOnly' => '系統瀏覽器登入目前僅支援 Linux、macOS 與 Windows。',
			'login.openedInBrowser' => '已在系統瀏覽器開啟 Pixiv 登入。完成登入後請返回應用程式。',
			'login.callbackMissingCode' => ({required Object uri}) => 'Pixiv 回呼缺少 code：${uri}',
			'login.callbackReceived' => '已收到 Pixiv 回呼，正在取得權杖。',
			'login.browserOpenUnsupported' => '目前環境尚未實作系統瀏覽器開啟功能。',
			'login.browserOpenFailed' => ({required Object browser, required Object output}) => '${browser} 無法開啟登入連結：${output}',
			'login.proxyHint' => '如果你使用了網路代理，請在此設定代理地址再進行登入。',
			'settings.theme.title' => '外觀',
			'settings.theme.displayMode' => '顯示模式',
			'settings.theme.tone' => '色調',
			'settings.theme.neutral' => '中性',
			'settings.theme.cool' => '冷色',
			'settings.theme.warm' => '暖色',
			'settings.theme.systemNeutralHint' => '跟隨系統時使用中性色',
			'settings.theme.lightAccent' => '淺色主色',
			'settings.theme.darkAccent' => '深色主色',
			'settings.theme.systemEditingLight' => '目前隨系統使用淺色主色',
			'settings.theme.systemEditingDark' => '目前隨系統使用深色主色',
			'settings.theme.presetPink' => '預設粉色',
			'settings.theme.presetBlue' => '蔚藍',
			'settings.theme.presetTeal' => '青綠',
			'settings.theme.presetViolet' => '紫羅蘭',
			'settings.theme.presetAmber' => '琥珀',
			'settings.theme.presetOrange' => '橘色',
			'settings.theme.custom' => '自訂',
			'settings.theme.defaultAccent' => '預設粉色',
			'settings.theme.restoreDefault' => '恢復預設粉色',
			'settings.theme.editLightAccent' => '自訂淺色主色',
			'settings.theme.editDarkAccent' => '自訂深色主色',
			'settings.theme.hue' => '色相',
			'settings.theme.saturation' => '飽和度',
			'settings.theme.value' => '明度',
			'settings.theme.hex' => 'HEX 色彩',
			'settings.theme.invalidHex' => '請輸入六位 HEX 色彩',
			'settings.theme.preview' => '預覽',
			'settings.theme.previewButton' => '按鈕',
			'settings.theme.rejectedLight' => '此顏色與淺色背景過於接近，部分操作可能無法辨認。請選擇其他顏色。',
			'settings.theme.rejectedDark' => '此顏色與深色背景過於接近，部分操作可能無法辨認。請選擇其他顏色。',
			'settings.theme.weakContrast' => '此顏色在部分背景上的辨識度較弱。',
			'settings.theme.applyAnyway' => '仍要套用',
			'settings.theme.useDefault' => '使用預設粉色',
			'settings.theme.saving' => '儲存中',
			'settings.theme.saveFailed' => '外觀儲存失敗，請重試。',
			'settings.theme.unsaved' => '外觀變更尚未儲存。',
			'settings.theme.system' => '跟隨系統',
			'settings.theme.light' => '淺色',
			'settings.theme.dark' => '深色',
			'settings.theme.background' => '背景材質',
			'settings.theme.ambientBlur' => '環境模糊',
			'settings.theme.mica' => '雲母',
			'settings.theme.backgroundOff' => '關閉',
			'settings.theme.backgroundIntensity' => '強度',
			'settings.theme.systemTransparencyReduced' => '系統已降低透明度',
			'settings.language.title' => '語言',
			'settings.language.systemDefault' => '跟隨系統',
			'settings.images.title' => '圖片',
			'settings.images.previewQuality' => '預覽品質',
			'settings.images.viewerQuality' => '檢視品質',
			'settings.images.medium' => '中等',
			'settings.images.large' => '大圖',
			'settings.images.original' => '原圖',
			'settings.downloads.title' => '下載',
			'settings.downloads.savePath' => '儲存路徑',
			'settings.downloads.chooseFolder' => '選擇資料夾',
			'settings.downloads.dialogTitle' => '下載儲存路徑',
			'settings.downloads.defaultPath' => '預設',
			'settings.downloads.customPath' => '自訂',
			'settings.downloads.systemDownloadsFolder' => '系統下載資料夾',
			'settings.downloads.noFolderSelected' => '尚未選擇資料夾',
			'settings.downloads.directorySet' => ({required Object path}) => '下載目錄已設定：${path}',
			'settings.downloads.directoryUnavailable' => '下載目錄不可用',
			'settings.downloads.maxConcurrentDownloads' => '最大同時下載數量',
			'settings.downloads.maxConcurrentDownloadsSubtitle' => ({required Object count}) => '目前最多同時下載 ${count} 個任務，後續任務會排隊等待。',
			'settings.downloads.tasksTitle' => '下載任務',
			'settings.downloads.openTasks' => '下載任務',
			'settings.downloads.openTasksSubtitle' => '檢視進度、失敗項目和已儲存檔案',
			'settings.downloads.noTasks' => '尚無下載任務',
			'settings.downloads.noTasksMessage' => '下載的圖片會顯示在這裡。',
			'settings.downloads.active' => '進行中',
			'settings.downloads.saved' => '已儲存',
			'settings.downloads.failed' => '失敗',
			'settings.downloads.downloading' => '正在下載',
			'settings.downloads.needsAttention' => '需要處理',
			'settings.downloads.completed' => '已完成',
			'settings.downloads.queued' => '佇列中',
			'settings.downloads.running' => '正在下載',
			'settings.downloads.paused' => '已暫停',
			'settings.downloads.downloaded' => '已下載',
			'settings.downloads.cancelled' => '已取消',
			'settings.downloads.savePending' => '等待儲存',
			'settings.downloads.saving' => '正在儲存',
			'settings.downloads.saveFailed' => '儲存失敗',
			'settings.downloads.retrySave' => '重試儲存',
			'settings.downloads.cancel' => '取消',
			'settings.downloads.deleteTask' => '刪除任務',
			'settings.downloads.sync' => '同步',
			'settings.downloads.retryFailed' => '重試所有失敗任務',
			'settings.downloads.clearCompleted' => '清空已完成任務',
			'settings.downloads.syncFailed' => '下載狀態同步失敗',
			'settings.downloads.actionFailed' => '下載操作失敗',
			'settings.downloads.collapse' => '收合',
			'settings.downloads.viewAll' => '查看全部下載',
			'settings.downloads.badgeFailures' => ({required Object count}) => '失敗的下載：${count}',
			'settings.downloads.badgeActive' => ({required Object count}) => '進行中的下載：${count}',
			'settings.downloads.filesProgress' => ({required Object done, required Object total}) => '${done} / ${total} 個檔案',
			'settings.downloads.filesFailed' => ({required Object count}) => '${count} 個失敗',
			'settings.downloads.files' => '檔案',
			'settings.downloads.collectingPosts' => ({required Object count}) => '正在收集文章 · 已讀取 ${count} 篇',
			'settings.downloads.moreItems' => ({required Object count}) => '還有 ${count} 項',
			'settings.downloads.showAll' => ({required Object count}) => '顯示全部 ${count} 個',
			'settings.downloads.open' => '開啟',
			'settings.downloads.showInFolder' => '在資料夾中顯示',
			'settings.downloads.openWork' => '開啟作品',
			'settings.downloads.filesCount' => ({required Object count}) => '${count} 個檔案',
			'settings.downloads.deleteItem' => '刪除記錄',
			'settings.downloads.expandItem' => '顯示檔案',
			'settings.downloads.collapseItem' => '收起檔案',
			'settings.proxy.title' => '網路代理',
			'settings.proxy.shortTitle' => '代理',
			'settings.proxy.subtitle' => '儲存後 Pixiv API 和圖片請求會使用所選代理。',
			'settings.proxy.open' => '設定代理',
			'settings.proxy.enabled' => '啟用代理',
			'settings.proxy.enabledStatus' => '代理已開啟',
			'settings.proxy.disabledStatus' => '直連',
			'settings.proxy.protocol' => '代理協定',
			'settings.proxy.protocolHttp' => 'HTTP',
			'settings.proxy.protocolSocks' => 'SOCKS',
			'settings.proxy.address' => 'IP 位址',
			'settings.proxy.addressHint' => '127.0.0.1',
			'settings.proxy.port' => '連接埠',
			'settings.proxy.portHint' => '7890',
			'settings.proxy.helper' => 'IP 和連接埠分開填寫，例如 127.0.0.1 和 7890。',
			'settings.proxy.save' => '儲存',
			'settings.proxy.saved' => '代理設定已儲存',
			'settings.proxy.saveFailed' => '代理設定儲存失敗',
			'settings.proxy.required' => '啟用代理前需要填寫 IP 和連接埠。',
			'settings.proxy.invalid' => '請輸入有效的 IP 和連接埠。',
			'settings.proxy.hostRequired' => '請輸入 IP。',
			'settings.proxy.portRequired' => '請輸入連接埠。',
			'settings.proxy.invalidHost' => '請輸入有效的 IP 或主機名稱。',
			'settings.proxy.invalidPort' => '連接埠範圍為 1-65535。',
			'settings.proxy.loadSystem' => '取得系統代理',
			'settings.proxy.systemLoaded' => '已取得系統代理',
			'settings.proxy.systemNotFound' => '未偵測到系統代理',
			'settings.proxy.systemUnsupported' => '僅桌面端支援取得系統代理',
			'settings.proxy.systemLoadFailed' => '取得系統代理失敗',
			'settings.proxy.entrySubtitleOn' => ({required Object url}) => '已開啟：${url}',
			'settings.proxy.entrySubtitleOff' => '未開啟',
			'settings.account.title' => '帳號',
			'settings.account.signedOutSubtitle' => '登入後顯示 Pixiv 帳號',
			'settings.account.notSignedIn' => '尚未登入',
			'settings.account.showAi' => '顯示 AI 作品',
			'settings.account.showAiHelp' => '這項設定會同步到你的 pixiv 帳號',
			'settings.account.showAiFailed' => '設定修改失敗',
			'me.profile' => '個人主頁',
			'me.openProfile' => '開啟個人頁',
			'me.following' => '我的關注',
			'me.followers' => '我的粉絲',
			'me.mypixiv' => '好P友',
			'me.emptyFollowing' => '尚無關注使用者',
			'me.emptyFollowers' => '尚無粉絲',
			'me.emptyMypixiv' => '還沒有好P友',
			'me.about' => '關於',
			'me.settings' => '設定',
			'me.watchlist' => '我的追更',
			'me.history' => '瀏覽記錄',
			'me.editProfile' => '編輯資料',
			'me.workspace' => '工作環境',
			'about.title' => '關於',
			'about.appName' => 'freepiv',
			'about.subtitle' => '用於瀏覽 Pixiv 內容的輕量客戶端。你可以在這裡查看目前版本、檢查更新並開啟專案下載頁面。',
			'about.project' => '專案',
			'about.projectPage' => '專案首頁',
			'about.releasePage' => '發布頁面',
			'about.versionInfo' => '版本資訊',
			'about.appVersion' => '應用程式版本',
			'about.latestVersion' => '最新版本',
			'about.currentVersion' => ({required Object version, required Object buildNumber}) => '目前版本 ${version}+${buildNumber}',
			'about.noCachedUpdate' => '暫無可用更新',
			'about.loading' => '載入中',
			'about.community' => '社群',
			'about.telegram' => 'Telegram',
			'about.discord' => 'Discord',
			'about.checkUpdate' => '檢查更新',
			'about.checkingUpdateShort' => '檢查中',
			'about.checkingUpdate' => '正在檢查更新',
			'about.noUpdate' => '目前已是最新版本',
			'about.updateAvailable' => ({required Object version, required Object buildNumber}) => '發現新版本 ${version}+${buildNumber}',
			'about.checkUpdateFailed' => '檢查更新失敗',
			'about.downloadPage' => '下載頁面',
			'about.downloadAssetUnavailable' => '找不到適合目前平台的下載項目，已開啟發布頁面。',
			'about.openDownloadFailed' => '開啟下載頁面失敗',
			'about.openLinkFailed' => '開啟連結失敗',
			'about.latestValue' => ({required Object version, required Object buildNumber}) => '最新版本 ${version}+${buildNumber}',
			'about.downloadUpdate' => '下載',
			'about.downloadingUpdate' => ({required Object version, required Object buildNumber}) => '正在下載 ${version}+${buildNumber}',
			'about.reconnectingUpdate' => '連線中斷，正在重新連線',
			'about.updateReady' => ({required Object version, required Object buildNumber}) => '${version}+${buildNumber} 已可安裝',
			'about.restartToUpdate' => '重新啟動並更新',
			'about.restartingToUpdate' => '正在重新啟動以更新',
			'about.downloadUpdateFailed' => '更新下載失敗',
			'about.installUpdateFailed' => '更新安裝失敗',
			'about.updateUntrusted' => '無法驗證更新套件，已拒絕更新',
			'about.viewUpdate' => '查看',
			'about.restartWithDownloadsTitle' => '下載尚未完成，仍要重新啟動？',
			'about.restartWithDownloadsMessage' => ({required Object count}) => '未完成的下載：${count} 項。重新啟動會中斷它們，之後可在下載頁重試。',
			'about.restartAnyway' => '仍要重新啟動',
			'about.installUpdate' => '安裝',
			'about.confirmInstall' => '請在系統對話框中確認安裝',
			'about.allowInstalls' => '請在系統設定中允許 freepiv 安裝應用程式，然後再次點選「安裝」',
			'about.installWithDownloadsTitle' => '下載尚未完成，仍要安裝？',
			'about.installWithDownloadsMessage' => ({required Object count}) => '未完成的下載：${count} 項。安裝會關閉應用程式並中斷它們，之後可在下載頁重試。',
			'about.installAnyway' => '仍要安裝',
			'about.getInstaller' => '取得可自動更新的版本',
			'about.getInstallerHint' => '安裝後可在應用程式內更新，帳號、設定和歷史記錄都會保留。',
			'home.emptyTitle' => '尚無推薦',
			'home.emptyMessage' => '下拉即可重新取得推薦。',
			'home.rankings' => '排行榜',
			'home.seeMore' => '查看更多',
			'home.recommended' => '推薦',
			'home.illustrations' => '插畫',
			'home.manga' => '漫畫',
			'home.novels' => '小說',
			'home.users' => '使用者',
			'ranking.emptyTitle' => '暫無排行榜作品',
			'ranking.emptyMessage' => '下拉即可重新取得排行榜。',
			'ranking.date.label' => '日期',
			'ranking.date.latest' => '最新',
			'ranking.date.empty' => '這一天沒有這個排行',
			'ranking.types.illustrations' => '插畫',
			'ranking.types.manga' => '漫畫',
			'ranking.types.novels' => '小說',
			'ranking.modes.day' => '每日',
			'ranking.modes.dayR18' => '每日 R-18',
			'ranking.modes.dayMale' => '男性每日',
			'ranking.modes.dayMaleR18' => '男性每日 R-18',
			'ranking.modes.dayFemale' => '女性每日',
			'ranking.modes.dayFemaleR18' => '女性每日 R-18',
			'ranking.modes.dayAi' => 'AI 生成',
			'ranking.modes.dayR18Ai' => 'AI 生成 R-18',
			'ranking.modes.week' => '每週',
			'ranking.modes.weekR18' => '每週 R-18',
			'ranking.modes.weekR18G' => '每週 R-18G',
			'ranking.modes.weekOriginal' => '原創每週',
			'ranking.modes.weekRookie' => '新人每週',
			'ranking.modes.month' => '每月',
			'ranking.r18Section' => 'R-18',
			'search.placeholder' => '搜尋標籤、作品 ID 或使用者 ID',
			'search.submit' => '搜尋',
			'search.trendingTags' => '熱門標籤',
			'search.emptyTrendingTitle' => '尚無熱門標籤',
			'search.emptyTrendingMessage' => '下拉即可重新取得熱門標籤。',
			'search.noSuggestions' => '沒有候選詞',
			'search.filters.title' => '搜尋篩選',
			'search.filters.sort' => '排序',
			'search.filters.target' => '目標',
			'search.filters.date' => '日期',
			'search.filters.bookmarks' => '收藏標籤',
			'search.filters.contentType' => '作品類型',
			'search.filters.ratio' => '構圖',
			'search.filters.size' => '最小尺寸',
			'search.filters.tool' => '工具',
			'search.filters.toolHint' => '例如 Photoshop',
			'search.filters.previewNote' => '熱門預覽只顯示一批最多 30 件收藏最多的作品，作品類型、構圖、尺寸和工具篩選不生效。',
			'search.filters.suspended' => ({required Object filters}) => '熱門預覽不使用，切換回來後恢復：${filters}',
			'search.filters.listSeparator' => '、',
			'search.type.illustManga' => '插畫&漫畫',
			'search.type.novel' => '小說',
			'search.type.user' => '使用者',
			'search.sort.newest' => '最新',
			'search.sort.oldest' => '最舊',
			'search.sort.popularPreview' => '熱門預覽',
			'search.target.tags' => '標籤',
			'search.target.exactTags' => '精確標籤',
			'search.target.titleAndCaption' => '標題與說明',
			'search.target.text' => '內文',
			'search.target.keyword' => '關鍵字',
			'search.contentType.any' => '不限',
			'search.contentType.illust' => '插畫',
			'search.contentType.manga' => '漫畫',
			'search.contentType.ugoira' => '動圖',
			'search.contentType.illustAndUgoira' => '插畫與動圖',
			'search.contentType.all' => '插畫、漫畫與動圖',
			'search.ratio.any' => '不限',
			'search.ratio.landscape' => '橫圖',
			'search.ratio.portrait' => '直圖',
			'search.ratio.square' => '正方形',
			'search.size.any' => '不限',
			'search.size.minWidth' => ({required Object px}) => '寬度 ≥ ${px} px',
			'search.size.minHeight' => ({required Object px}) => '高度 ≥ ${px} px',
			'search.date.any' => '任意日期',
			'search.date.today' => '今天',
			'search.date.days7' => '7 天',
			'search.date.month1' => '1 個月',
			'search.date.months6' => '6 個月',
			'search.date.year1' => '1 年',
			'search.date.custom' => '自訂',
			'search.date.limitHint' => '一次搜尋最多涵蓋一年，更長的範圍會被截為最後一年。',
			'search.date.pickerHelp' => '選擇日期範圍（最多一年）',
			'search.date.range' => ({required Object start, required Object end}) => '${start} – ${end}',
			'search.date.rangeRequired' => '請選擇開始和結束日期',
			'search.bookmarks.any' => '不限',
			'search.bookmarks.tagged' => ({required Object count}) => '${count} 收藏標籤',
			'search.direct.illust' => ({required Object id}) => '開啟插畫 #${id}',
			'search.direct.user' => ({required Object id}) => '開啟使用者 #${id}',
			'search.direct.novel' => ({required Object id}) => '開啟小說 #${id}',
			'search.empty.illustrations' => '找不到插畫',
			'search.empty.novels' => '找不到小說',
			'search.empty.users' => '找不到使用者',
			'user.noPublicWorks' => '尚無公開作品',
			'user.tabs.illustrations' => '插畫',
			'user.tabs.manga' => '漫畫',
			'user.tabs.novels' => '小說',
			'user.tabs.bookmarks' => '收藏',
			'user.tabs.following' => '關注',
			'user.tabs.profile' => '詳細資訊',
			'user.related.title' => '相關使用者',
			'user.related.viewAll' => '查看全部',
			'user.related.empty' => '尚無相關使用者',
			'user.stats.illustrations' => '插畫',
			'user.stats.manga' => '漫畫',
			'user.stats.novels' => '小說',
			'user.stats.following' => '關注',
			'user.bookmarks.illustManga' => '插畫&漫畫',
			_ => null,
		} ?? switch (path) {
			'user.bookmarks.novels' => '小說',
			'user.bookmarks.tag' => '標籤',
			'user.bookmarks.allTags' => '全部',
			'user.bookmarks.uncategorized' => '未分類',
			'user.bookmarks.tagCount' => ({required Object name, required Object count}) => '${name} (${count})',
			'user.empty.illustrations' => '尚無插畫',
			'user.empty.manga' => '尚無漫畫',
			'user.empty.novels' => '尚無小說',
			'user.empty.bookmarkIllustrations' => '尚無公開插畫或漫畫收藏',
			'user.empty.bookmarkNovels' => '尚無公開小說收藏',
			'user.empty.following' => '尚無關注使用者',
			'user.empty.comment' => '尚無簡介',
			'user.empty.profile' => '尚無公開詳細資訊',
			'user.profile.comment' => '簡介',
			'user.profile.birthday' => '生日',
			'user.profile.region' => '地區',
			'user.profile.job' => '職業',
			'user.profile.webpage' => '主頁',
			'user.profile.twitter' => 'Twitter',
			'user.profile.pawoo' => 'Pawoo',
			'user.profile.openLink' => '開啟連結',
			'user.meta.novelChars' => ({required Object count}) => '${count} 字',
			'user.meta.novelPages' => ({required Object count}) => '${count} 頁',
			'user.error.missingUser' => '缺少使用者 ID 或使用者詳細資訊。',
			'newest.audience.following' => '關注',
			'newest.audience.mypixiv' => '好P友',
			'newest.audience.everyone' => '所有人',
			'newest.workType.illustManga' => '插畫&漫畫',
			'newest.workType.illust' => '插畫',
			'newest.workType.manga' => '漫畫',
			'newest.workType.novel' => '小說',
			'newest.workType.compactArt' => '作品',
			'newest.workType.compactIllust' => '插畫',
			'newest.workType.compactManga' => '漫畫',
			'newest.workType.compactNovel' => '小說',
			'newest.followScope.title' => '關注範圍',
			'newest.followScope.all' => '全部關注',
			'newest.followScope.private' => '私人關注',
			'newest.followScope.public' => '公開關注',
			'newest.followScope.compactAll' => '全部',
			'newest.followScope.compactPrivate' => '私人',
			'newest.followScope.compactPublic' => '公開',
			'newest.emptyTitle' => '尚無最新作品',
			'newest.compactFilter' => ({required Object workType, required Object scope}) => '${workType} · ${scope}',
			'newest.novelChars' => ({required Object count}) => '${count} 字',
			'newest.novelPages' => ({required Object count}) => '${count} 頁',
			'newest.empty.following' => '追蹤的人還沒有新作品',
			'newest.empty.privateFollows' => '非公開追蹤的人還沒有新作品',
			'newest.empty.mypixiv' => '好P友還沒有新作品',
			'newest.empty.everyone' => '還沒有新作品',
			'illust.pageJump' => '跳轉頁碼',
			'illust.contextMenu.download' => '下載',
			'illust.contextMenu.downloadAll' => '下載全部',
			'illust.contextMenu.copyImage' => '複製圖像',
			'illust.contextMenu.copyLink' => '複製作品連結',
			'illust.contextMenu.openOriginal' => '在 Pixiv 開啟',
			'illust.imageLabels.original' => '原圖',
			'illust.imageLabels.large' => '大圖',
			'illust.imageLabels.image' => '圖片',
			'illust.toast.downloadAllQueued' => ({required Object count}) => '已加入下載佇列：${count} 張圖片',
			'illust.toast.downloadComplete' => ({required Object name}) => '已儲存 ${name}',
			'illust.toast.downloadFailed' => '下載失敗',
			'illust.toast.copying' => ({required Object label}) => '正在複製${label}',
			'illust.toast.copied' => ({required Object label}) => '已複製${label}',
			'illust.toast.copiedValue' => ({required Object label, required Object value}) => '已複製${label}：${value}',
			'illust.toast.copyFailed' => ({required Object label}) => '複製${label}失敗',
			'illust.toast.openFailed' => '無法在 Pixiv 開啟作品',
			'illust.toast.linkCopied' => '已複製連結',
			'illust.toast.linkCopyFailed' => '無法複製連結',
			'illust.toast.alreadyDownloading' => '這一頁已在下載佇列中',
			'illust.tooltip.play' => '播放動畫',
			'illust.tooltip.previousImage' => '上一張圖片',
			'illust.tooltip.nextImage' => '下一張圖片',
			'illust.tooltip.backToDetail' => '回到圖片詳細資訊',
			'illust.tooltip.removeBookmark' => '移除收藏',
			'illust.tooltip.addBookmark' => '加入收藏',
			'illust.section.tags' => '標籤',
			'illust.section.caption' => '說明',
			'illust.section.details' => '詳細資訊',
			'illust.section.creator' => '作者',
			'illust.section.recentWorks' => '近期作品',
			'illust.section.comments' => '留言',
			'illust.section.commentsWithCount' => ({required Object count}) => '留言（${count}）',
			'illust.section.relatedWorks' => '相似作品',
			'illust.metadata.type' => '類型',
			'illust.metadata.kinds.illust' => '插畫',
			'illust.metadata.kinds.manga' => '漫畫',
			'illust.metadata.kinds.ugoira' => '動圖',
			'illust.metadata.created' => '建立時間',
			'illust.badge.aiArtwork' => 'AI 作品',
			'illust.badge.original' => '原創',
			'illust.stats.size' => '尺寸',
			'illust.stats.views' => '瀏覽',
			'illust.stats.bookmarks' => '收藏',
			'illust.stats.pages' => '頁數',
			'illust.tags.none' => '沒有標籤',
			'illust.tags.tag' => '標籤',
			'illust.tags.showMore' => ({required Object count}) => '展開其餘 ${count} 個標籤',
			'illust.tags.showLess' => '收起標籤',
			'illust.comments.failed' => '留言載入失敗',
			'illust.comments.empty' => '尚無留言',
			'illust.comments.moreAvailable' => '還有更多留言',
			'illust.comments.hasReplies' => '有回覆',
			'illust.comments.open' => '開啟留言',
			'illust.comments.write' => '撰寫留言',
			'illust.comments.discardDraftTitle' => '離開留言？',
			'illust.comments.discardDraftMessage' => '尚未送出的留言將會遺失。',
			'illust.comments.continueEditing' => '繼續編輯',
			'illust.comments.discardDraft' => '捨棄草稿',
			'illust.comments.reply' => '回覆',
			'illust.comments.replyingTo' => ({required Object name}) => '正在回覆 ${name}',
			'illust.comments.loadReplies' => '載入回覆',
			'illust.comments.loadMoreReplies' => '載入更多回覆',
			'illust.comments.repliesFailed' => '回覆載入失敗',
			'illust.comments.sendFailed' => '留言傳送失敗',
			'illust.comments.delete' => '刪除',
			'illust.comments.deleteConfirm' => '刪除這則留言？',
			'illust.comments.deleteFailed' => '留言刪除失敗',
			'illust.comments.inputHint' => '寫下留言',
			'illust.comments.replyInputHint' => ({required Object name}) => '回覆 ${name}',
			'illust.comments.emoji' => '表情',
			'illust.comments.stamp' => '貼圖',
			'illust.works.failed' => '作品載入失敗',
			'illust.works.empty' => '暫無可顯示作品',
			'illust.related.failed' => '相似作品載入失敗',
			'illust.related.empty' => '暫無相似作品',
			'illust.related.viewMore' => '查看更多相似作品',
			'novel.detail.images' => '圖片',
			'novel.detail.series' => '系列',
			'novel.detail.content' => '正文',
			'novel.detail.startReading' => '開始閱讀',
			'novel.detail.continueReading' => ({required Object percent}) => '繼續閱讀 · ${percent}%',
			'novel.detail.totalChars' => ({required Object count}) => '共 ${count} 字',
			'novel.detail.paragraphCount' => ({required Object count}) => '${count} 段',
			'novel.detail.segmentCount' => ({required Object count}) => '${count} 頁',
			'novel.reader.title' => '閱讀',
			'novel.reader.emptyBody' => '正文為空',
			'novel.reader.embeddedImageUnavailable' => '圖片暫時無法顯示',
			'novel.reader.readingProgress' => '閱讀進度',
			'novel.reader.fontSize' => '字號',
			'novel.reader.lineHeight' => '行距',
			'novel.reader.lineSpacingCompact' => '緊湊',
			'novel.reader.lineSpacingRegular' => '標準',
			'novel.reader.lineSpacingRelaxed' => '寬鬆',
			'novel.reader.pageMode' => '翻頁方式',
			'novel.reader.pageModeScroll' => '捲動',
			'novel.reader.pageModePaged' => '翻頁',
			'novel.reader.volumeKeys' => '音量鍵翻讀',
			'novel.reader.volumeKeysHelp' => '音量減向後翻讀，音量加向前翻讀。',
			'novel.reader.returnTo' => ({required Object percent}) => '回到 ${percent}%',
			'novel.reader.startAutoScroll' => '開始自動捲動',
			'novel.reader.pauseAutoScroll' => '暫停自動捲動',
			'novel.reader.autoScrollSpeed' => '捲動速度',
			'novel.reader.chapterNumber' => ({required Object number}) => '第 ${number} 章',
			'novel.reader.pageJump' => ({required Object page}) => '跳至第 ${page} 段',
			'novel.reader.previousChapter' => '上一章',
			'novel.reader.nextChapter' => '下一章',
			'novel.reader.progressValue' => ({required Object percent}) => '${percent}%',
			'novel.reader.pageStatus' => ({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%',
			'novel.reader.markerSet' => '在這裡加書籤',
			'novel.reader.markerMenu' => '閱讀書籤',
			'novel.reader.markerJump' => ({required Object page}) => '跳到書籤（第 ${page} 段）',
			'novel.reader.markerUpdate' => '更新到目前位置',
			'novel.reader.markerRemove' => '移除書籤',
			'novel.reader.markerFailed' => '書籤操作失敗',
			'novel.reader.speedVerySlow' => '非常慢',
			'novel.reader.speedSlow' => '慢',
			'novel.reader.speedNormal' => '適中',
			'novel.reader.speedFast' => '快',
			'novel.reader.speedVeryFast' => '非常快',
			'novel.reader.more' => '更多',
			'novel.reader.openDetail' => '小說詳情',
			'novel.reader.comments' => '留言',
			'novel.reader.copyLink' => '複製連結',
			'novel.reader.appearance' => '外觀',
			'novel.reader.contents' => '目錄',
			'novel.reader.illustrationsCount' => ({required Object count}) => '插圖 · ${count}',
			'novel.reader.progressStatus' => ({required Object percent, required Object minutes}) => '${percent}% · 本章約剩 ${minutes} 分鐘',
			'novel.reader.progressBubble' => ({required Object chapter, required Object percent}) => '${chapter} · ${percent}%',
			'novel.reader.illustrations' => '插圖',
			'novel.reader.closeSidebar' => '關閉',
			'novel.reader.illustrationAt' => ({required Object number}) => '插圖 ${number}',
			'novel.reader.linkedWork' => '作品',
			'novel.reader.linkedWorkAt' => ({required Object number}) => '關聯作品 ${number}',
			'novel.reader.openLinkedWork' => '開啟作品',
			'novel.reader.openIllustration' => '檢視圖片',
			'novel.reader.theme' => '主題',
			'novel.reader.themeApp' => '跟隨應用',
			'novel.reader.themeWhite' => '白色',
			'novel.reader.themePaper' => '紙張',
			'novel.reader.themeGreen' => '護眼綠',
			'novel.reader.themeNight' => '夜間',
			'novel.reader.themeBlack' => '純黑',
			'novel.reader.font' => '字體',
			'novel.reader.fontSans' => '黑體',
			'novel.reader.fontSerif' => '明體',
			'novel.reader.fontKai' => '楷體',
			'novel.reader.margins' => '邊界',
			'novel.reader.marginsNarrow' => '窄',
			'novel.reader.marginsRegular' => '適中',
			'novel.reader.marginsWide' => '寬',
			'novel.reader.pageAnimation' => '翻頁動畫',
			'novel.reader.pageAnimationSlide' => '滑動',
			'novel.reader.pageAnimationCover' => '覆蓋',
			'novel.reader.pageAnimationNone' => '無',
			'novel.reader.tapZones' => '點按區域',
			'novel.reader.tapZonesSides' => '兩側翻頁',
			'novel.reader.tapZonesForward' => '點擊向前',
			'novel.reader.indent' => '首行縮排',
			'novel.reader.shortcuts' => '鍵盤快速鍵',
			'novel.reader.shortcutNextScreen' => '下一屏或下一頁',
			'novel.reader.shortcutPreviousScreen' => '上一屏或上一頁',
			'novel.reader.shortcutLines' => '捲動三行（分頁時翻頁）',
			'novel.reader.shortcutChapters' => '上一章 / 下一章',
			'novel.reader.shortcutEnds' => '文首 / 文末',
			'novel.reader.shortcutContents' => '目錄',
			'novel.reader.shortcutEscape' => '清除選取、關閉面板、隱藏列、離開',
			'novel.reader.shortcutsHint' => '空白鍵 / ← → 翻頁 · [ ] 切換章節 · T 目錄',
			'novel.reader.theEnd' => '完',
			'novel.reader.workUnavailable' => '該作品無法使用',
			'novel.reader.workHidden' => '該作品無法顯示',
			'novel.reader.workPage' => ({required Object page}) => '第 ${page} 頁',
			'novel.reader.seriesNext' => '系列的下一篇',
			'novel.reader.seriesNextUnavailable' => '暫時無法閱讀',
			'novel.reader.seriesPrevious' => ({required Object title}) => '上一篇：${title}',
			'follow.tooltipFollow' => '關注使用者',
			'follow.tooltipUnfollow' => '取消關注',
			'follow.followed' => '已關注',
			'follow.follow' => '關注',
			'follow.restrictTitle' => '追蹤方式',
			'richText.twitterUser' => ({required Object username}) => 'Twitter：${username}',
			'richText.illustId' => ({required Object id}) => '插畫 ID：${id}',
			'richText.userId' => ({required Object id}) => '使用者 ID：${id}',
			'fanbox.accountConnected' => '已登入',
			'fanbox.updateSession' => '更新 Cookie',
			'fanbox.title' => 'FANBOX',
			'fanbox.home' => '關注動態',
			'fanbox.feedGroup' => '動態',
			'fanbox.supporting' => '贊助動態',
			'fanbox.following' => '關注的創作者',
			'fanbox.recommended' => '探索創作者',
			'fanbox.pixiv' => 'Pixiv 關注',
			'fanbox.plans' => '已贊助方案',
			'fanbox.searchCreators' => '創作者',
			'fanbox.searchTags' => '標籤',
			'fanbox.notices' => '通知',
			'fanbox.messages' => '訊息',
			'fanbox.bookmarks' => '本機收藏',
			'fanbox.login' => '登入 FANBOX',
			'fanbox.cookieHint' => '貼上 FANBOXSESSID 的值或 FANBOXSESSID=值',
			'fanbox.importSession' => '匯入登入檔案',
			'fanbox.openWebsite' => '開啟 FANBOX 網站',
			'fanbox.loginHelp' => '在瀏覽器登入後，從開發人員工具 → 應用程式 → Cookies 複製 FANBOXSESSID。FANBOX 與 Pixiv 分別登入。',
			'fanbox.logout' => '登出',
			'fanbox.empty' => '暫無內容',
			'fanbox.loadMore' => '載入更多',
			'fanbox.searchHint' => '創作者名稱、ID 或標籤',
			'fanbox.creatorId' => '透過 ID 開啟創作者',
			'fanbox.posts' => '文章',
			'fanbox.creatorPlans' => '創作者方案',
			'fanbox.restricted' => ({required Object fee}) => '贊助達到 ¥${fee}／月可瀏覽',
			'fanbox.free' => '公開文章',
			'fanbox.readable' => '目前可瀏覽',
			'fanbox.viewPlans' => '查看贊助方案',
			'fanbox.monthlyFee' => ({required Object fee}) => '¥${fee}／月',
			'fanbox.supportOnWebsite' => '在 FANBOX 查看方案',
			'fanbox.follow' => '關注',
			'fanbox.unfollow' => '取消關注',
			'fanbox.like' => '按讚',
			'fanbox.liked' => '已按讚',
			'fanbox.comments' => '留言',
			'fanbox.reply' => '回覆',
			'fanbox.commentHint' => '輸入留言',
			'fanbox.deleteComment' => '刪除留言',
			'fanbox.deleteConfirm' => '刪除這則留言？',
			'fanbox.send' => '傳送',
			'fanbox.save' => '收藏文章',
			'fanbox.saved' => '已收藏',
			'fanbox.download' => '下載',
			'fanbox.downloadAll' => '下載全部媒體',
			'fanbox.downloadCreator' => '批次下載創作者文章',
			'fanbox.fanCard' => '粉絲卡',
			'fanbox.previous' => '上一篇',
			'fanbox.next' => '下一篇',
			'fanbox.unknown' => '暫不支援此內容格式，可開啟原文查看。',
			'fanbox.openOriginal' => '開啟原文',
			'fanbox.openLink' => '開啟連結',
			'fanbox.sessionExpired' => 'FANBOX 工作階段無效或已過期，請重新登入。',
			'fanbox.requestFailed' => '無法載入 FANBOX，請檢查網路或重試。',
			'fanbox.accessDenied' => 'FANBOX 拒絕了請求，請檢查存取權限或開啟網站。',
			'fanbox.environmentBlocked' => 'FANBOX 拒絕了來自目前環境的請求，可能與網路或代理有關。',
			'fanbox.signInAgainRequired' => 'FANBOX 要求在本應用程式中重新登入後才提供這篇文章，你也可以在 FANBOX 官方頁面閱讀。這並不代表你沒有閱讀權限。',
			'fanbox.signInAgain' => '重新登入',
			'fanbox.readOnWebsite' => '在 FANBOX 頁面閱讀',
			'fanbox.readOnWebsiteHelp' => '這是 FANBOX 官方頁面，使用頁面自己的登入狀態，可能會要求驗證此瀏覽器。',
			'fanbox.postRefused' => '無法開啟這篇文章',
			'fanbox.plansUnlocking' => '可解鎖本文的方案',
			'fanbox.plansLower' => '不包含本文的方案',
			'fanbox.noPlanUnlocks' => ({required Object fee}) => '目前沒有達到 ¥${fee}／月的方案',
			'fanbox.postId' => ({required Object id}) => '文章 ${id}',
			'fanbox.removeSaved' => '取消收藏',
			'fanbox.removeSavedConfirm' => '要從本機收藏中移除這篇文章嗎？',
			'fanbox.rateLimited' => '請求過於頻繁，請稍後重試。',
			'fanbox.loginFailed' => '無法驗證工作階段，請檢查 Cookie 和代理設定。',
			'fanbox.working' => '處理中',
			'fanbox.cancel' => '取消',
			'fanbox.retry' => '重試',
			'fanbox.done' => '完成',
			'fanbox.newNotice' => '未讀',
			'fanbox.unknownNotice' => 'FANBOX 動態',
			'fanbox.chooseFolder' => '選擇下載資料夾',
			'fanbox.unsupportedUrl' => '無法開啟此連結。',
			'fanbox.restrictedInfo' => '文章卡片會保留，內文需要符合金額要求的贊助方案。',
			'fanbox.noPlans' => '暫無可用方案',
			'fanbox.downloadPreparing' => '正在收集有權瀏覽的文章',
			'fanbox.downloadQueued' => ({required Object count}) => '已加入下載佇列：${count} 個檔案',
			'fanbox.downloadNothingNew' => '這些檔案都已在下載佇列中',
			'fanbox.browserLogin' => '瀏覽器登入',
			'fanbox.manualLogin' => '手動填寫 Cookie',
			'fanbox.browserHelp' => '請在官方頁面完成登入，驗證工作階段成功後會自動關閉登入視窗。',
			'fanbox.browserCheck' => '我已登入',
			'fanbox.browserCheckFailed' => '驗證失敗，請選擇「我已登入」重試。',
			'fanbox.browserUnavailable' => '無法開啟或讀取登入頁面，請重試或手動填寫 Cookie。',
			'fanbox.browserProxyUnsupported' => '登入瀏覽器無法使用目前的代理。請使用支援的 HTTP/SOCKS5 代理、系統代理，或手動填寫 Cookie。',
			'fanbox.browserCleanupFailed' => '已登出，但瀏覽器資料未能清理；下次瀏覽器登入前會重新清理。',
			'fanbox.browserTimedOut' => '登入已逾時，請關閉視窗後重新開始。',
			'fanbox.browserBusy' => '另一個登入視窗尚未關閉，請稍後重試。',
			'fanbox.runtimeTitle' => '安裝登入元件',
			'fanbox.runtimeMissing' => '缺少 WebView2 執行階段或執行階段無法使用，請安裝後重新偵測。',
			'fanbox.runtimeInstall' => '前往微軟下載 WebView2',
			'fanbox.runtimeHelp' => '在微軟網站選擇 Evergreen Runtime；線上安裝失敗時可使用獨立安裝程式。其他應用程式功能不受影響。',
			'fanbox.runtimeRecheck' => '重新偵測',
			'pixivision.title' => 'pixivision',
			'pixivision.searchHint' => '搜尋 pixivision',
			'pixivision.latest' => '最新',
			'pixivision.ranking' => '月榜',
			'pixivision.recommended' => '推薦',
			'pixivision.tags' => '標籤',
			'pixivision.allCategories' => '全部分類',
			'pixivision.empty' => '暫無文章',
			'pixivision.requestFailed' => '內容載入失敗，請重試。',
			'pixivision.loadMore' => '載入更多',
			'pixivision.openOriginal' => '查看原文',
			'pixivision.openFailed' => '無法開啟連結',
			'pixivision.translations' => '其他語言',
			'pixivision.previous' => '上一篇',
			'pixivision.next' => '下一篇',
			'pixivision.unsupported' => '此內容可在原文頁面查看。',
			'pixivision.userId' => ({required Object id}) => 'User ID: ${id}',
			'pixivision.userName' => ({required Object name}) => '使用者: ${name}',
			'artworkCard.ai' => 'AI',
			'artworkCard.ugoira' => '動圖',
			'artworkCard.semantics' => ({required Object title, required Object author}) => '${title}，作者 ${author}',
			'artworkCard.menuHeader' => ({required Object title, required Object author}) => '${title} · ${author}',
			'artworkCard.openAuthor' => '開啟作者',
			'illustDetail.downloadGif' => '下載 GIF',
			'illustDetail.copyGif' => '複製 GIF',
			'illustDetail.pause' => '暫停',
			'illustDetail.ugoira.metadata' => '正在讀取動圖資訊',
			'illustDetail.ugoira.frames' => '正在下載影格',
			'illustDetail.ugoira.extracting' => '正在解壓影格',
			'illustDetail.ugoira.preparing' => '正在準備播放',
			'illustDetail.ugoira.composing' => '正在合成 GIF',
			'illustDetail.ugoira.saving' => '正在儲存 GIF',
			'illustDetail.bookmarkCount' => ({required Object count}) => '收藏 ${count}',
			'illustDetail.copyId' => '複製 ID',
			'illustDetail.views' => ({required Object count}) => '${count} 次瀏覽',
			'illustDetail.pages' => ({required Object count}) => '${count} 頁',
			'illustDetail.copyTag' => '複製標籤',
			'illustDetail.allComments' => ({required Object count}) => '查看全部 ${count} 則留言',
			'illustDetail.moreRelated' => '查看更多',
			'illustDetail.missing' => '作品不存在或無權查看',
			'viewer.counter' => ({required Object page, required Object total}) => '${page} / ${total}',
			'viewer.counterLabel' => ({required Object page, required Object total}) => '第 ${page} 頁，共 ${total} 頁',
			'viewer.loading' => '正在載入原圖',
			'userPage.copyLink' => '複製主頁連結',
			'userPage.linkCopied' => '已複製連結',
			'userPage.openInBrowser' => '在瀏覽器中開啟',
			'userPage.copyBio' => '複製簡介',
			'userPage.bioCopied' => '已複製簡介',
			'userPage.copyFailed' => '無法複製',
			'userPage.openFailed' => '無法開啟連結',
			'novelDetail.missing' => '小說不存在或無權查看',
			'novelDetail.bookmark' => '收藏',
			'novelDetail.bookmarked' => '已收藏',
			'novelDetail.bookmarks' => ({required Object count}) => '${count} 收藏',
			'novelDetail.related' => '相關小說',
			'novelDetail.noRelated' => '暫無相關小說',
			'novelDetail.authorNovels' => '作者的其他小說',
			'novelDetail.original' => '原創',
			'novelDetail.readingTime' => ({required Object minutes}) => '約 ${minutes} 分鐘',
			'novelDetail.readingTimeHours' => ({required Object hours, required Object minutes}) => '約 ${hours} 小時 ${minutes} 分鐘',
			'novelDetail.readingTimeWholeHours' => ({required Object hours}) => '約 ${hours} 小時',
			'novelDetail.factPublished' => '發布',
			'novelDetail.chapterCount' => ({required Object count}) => '${count} 章',
			'novelDetail.sectionCount' => ({required Object count}) => '${count} 節',
			'novelDetail.views' => ({required Object count}) => '${count} 瀏覽',
			'novelDetail.partOf' => ({required Object part, required Object total}) => '第 ${part} 話 / 共 ${total} 話',
			'novelDetail.previousPart' => '上一篇',
			'novelDetail.nextPart' => '下一篇',
			'novelDetail.partsBetween' => '中間的篇目',
			'novelDetail.allParts' => ({required Object count}) => '全部 ${count} 話',
			'novelDetail.seriesFailed' => '無法載入系列',
			'commentsPage.empty' => '還沒有留言，來寫第一則',
			'searchPage.minWidth' => '最小寬度',
			'searchPage.minHeight' => '最小高度',
			'searchPage.clearFilters' => '清除篩選',
			'searchPage.noUserFilters' => '使用者搜尋沒有篩選條件',
			'downloadsPage.all' => '全部',
			'downloadsPage.unfinished' => '未完成',
			'downloadsPage.nothingUnfinished' => '沒有未完成的下載',
			'downloadsPage.nothingDone' => '還沒有下載過',
			'downloadsPage.failedGroup' => ({required Object count}) => '${count} 項失敗',
			'loginPage.intro' => '在瀏覽器中登入 Pixiv 帳號，然後回到這裡',
			'loginPage.signIn' => '在瀏覽器中登入',
			'loginPage.waiting' => '請在瀏覽器中完成登入',
			'loginPage.reopen' => '重新開啟瀏覽器',
			'fanboxPage.groupFeed' => '動態',
			'fanboxPage.groupDiscover' => '發現',
			'fanboxPage.groupMine' => '我的',
			'fanboxPage.shortTitles.home' => '動態',
			'fanboxPage.shortTitles.supporting' => '贊助',
			'fanboxPage.searchPlaceholder' => '搜尋 FANBOX',
			'fanboxPage.openPost' => ({required Object id}) => '開啟文章 ${id}',
			'fanboxPage.openCreator' => ({required Object id}) => '開啟創作者 @${id}',
			'fanboxPage.creatorMissing' => '沒有這個創作者',
			'fanboxPage.postMissing' => '文章不存在或已刪除',
			'fanboxPage.searchCreators' => ({required Object query}) => '搜尋創作者「${query}」',
			'fanboxPage.searchTags' => ({required Object query}) => '搜尋標籤「${query}」',
			'fanboxPage.accountSettings' => 'FANBOX 帳號設定',
			'fanboxPage.localOnly' => '本機書籤只保存在這台裝置上',
			'fanboxPage.creatorPage' => '開啟創作者',
			'fanboxPage.noComments' => '還沒有留言',
			'fanboxPage.collecting' => '正在收集貼文',
			'discoverPage.noArticles' => '暫時沒有文章',
			'privacy.label' => '公開範圍',
			'privacy.public' => '公開',
			'privacy.private' => '私密',
			'bookmarkOptions.title' => '收藏選項',
			'bookmarkOptions.tags' => '標籤',
			'bookmarkOptions.addTag' => '新增標籤，按 Enter 確認',
			'bookmarkOptions.noTags' => '還沒有可選的標籤',
			'bookmarkOptions.remove' => '移除收藏',
			'bookmarkOptions.save' => '儲存',
			'bookmarkOptions.failed' => '收藏儲存失敗',
			'bookmarkOptions.loadFailed' => '收藏資訊載入失敗',
			'series.title' => '系列',
			'series.link' => ({required Object title}) => '系列 · ${title}',
			'series.episodes' => ({required Object count}) => '${count} 話',
			'series.concluded' => '已完結',
			'series.ongoing' => '連載中',
			'series.watch' => '追更',
			'series.watching' => '追更中',
			'series.watchFailed' => '追更操作失敗',
			'series.startFromFirst' => '從第 1 話開始',
			'series.empty' => '這個系列還沒有作品',
			'history.title' => '瀏覽記錄',
			'history.record' => '記錄瀏覽歷史',
			'history.limit' => '保存上限',
			'history.illustrations' => '插畫·漫畫',
			'history.novels' => '小說',
			'history.localOnly' => '只保存在這台裝置上',
			'history.empty' => '還沒有瀏覽記錄',
			'history.open' => '開啟',
			'history.remove' => '從瀏覽記錄中刪除',
			'history.clear' => '清空瀏覽記錄',
			'history.clearMessage' => '將清空目前帳號在這台裝置上的瀏覽記錄，小說的閱讀進度會保留。無法復原。',
			'history.clearConfirm' => '清空',
			'history.lowerLimitTitle' => '調低保存上限？',
			'history.lowerLimitMessage' => ({required Object count}) => '將刪除目前帳號最舊的 ${count} 筆瀏覽記錄，無法復原。',
			'history.lowerLimitConfirm' => '刪除',
			'history.limitScope' => '僅目前帳號',
			'history.resetProgress' => '重設閱讀進度',
			'history.resetProgressMessage' => '將清除目前帳號在這台裝置上每部小說的閱讀進度，瀏覽記錄會保留。無法復原。',
			'history.resetProgressConfirm' => '重設',
			'block.title' => '封鎖',
			'block.localOnly' => '只在這台裝置上生效，不影響 pixiv 帳號',
			'block.tags' => '標籤',
			'block.users' => '使用者',
			'block.addTag' => '新增標籤',
			'block.tagName' => '標籤名稱',
			'block.tagPlaceholder' => '輸入標籤原文',
			'block.emptyTags' => '還沒有封鎖的標籤',
			'block.emptyUsers' => '還沒有封鎖的使用者，可在作者頁或作品選單中新增',
			'block.remove' => ({required Object name}) => '取消封鎖 ${name}',
			'block.tagExists' => '這個標籤已經在封鎖清單中',
			'block.add' => '新增',
			'block.tagRequired' => '請輸入標籤',
			'block.blockUser' => '封鎖此使用者',
			'block.unblockUser' => '取消封鎖此使用者',
			'block.blockTag' => '封鎖此標籤',
			'block.confirmTitle' => ({required Object name}) => '封鎖 ${name}？',
			'block.confirmMessage' => ({required Object name}) => '${name} 的作品不會再出現在這台裝置的推薦、動態、排行與搜尋結果中。可隨時在設定中取消。',
			'block.confirm' => '封鎖',
			'block.blocked' => ({required Object name}) => '已封鎖 ${name}',
			'block.unblocked' => ({required Object name}) => '已取消封鎖 ${name}',
			'block.undo' => '復原',
			'watchlist.title' => '我的追更',
			'watchlist.manga' => '漫畫',
			'watchlist.novels' => '小說',
			'watchlist.emptyManga' => '還沒有追更的漫畫',
			'watchlist.emptyNovels' => '還沒有追更的小說',
			'watchlist.unavailable' => '此系列暫時無法顯示',
			'watchlist.updated' => ({required Object date}) => '${date} 更新',
			'profileEdit.title' => '編輯資料',
			'profileEdit.name' => '暱稱',
			'profileEdit.nameRequired' => '請輸入暱稱',
			'profileEdit.gender' => '性別',
			'profileEdit.genderUnknown' => '未指定',
			'profileEdit.genderMale' => '男',
			'profileEdit.genderFemale' => '女',
			'profileEdit.birthday' => '生日',
			_ => null,
		} ?? switch (path) {
			'profileEdit.notSet' => '未設定',
			'profileEdit.region' => '地區',
			'profileEdit.country' => '國家',
			'profileEdit.job' => '職業',
			'profileEdit.website' => '網站',
			'profileEdit.twitter' => 'Twitter',
			'profileEdit.bio' => '簡介',
			'profileEdit.save' => '儲存',
			'profileEdit.saved' => '已儲存',
			'profileEdit.failed' => '儲存失敗',
			'profileEdit.discardTitle' => '放棄這些修改？',
			'profileEdit.discardMessage' => '修改還沒有儲存。',
			'profileEdit.discard' => '放棄',
			'profileEdit.keepEditing' => '繼續編輯',
			'profileEdit.avatar' => '頭像',
			'profileEdit.avatarChange' => '更換頭像',
			'profileEdit.avatarHint' => 'JPEG / PNG / WebP，30 MB 以內',
			'profileEdit.avatarWorking' => '正在處理圖片',
			'profileEdit.avatarChanged' => '已更換，儲存後生效',
			'profileEdit.avatarPickAgain' => '重新選擇',
			'profileEdit.avatarUndo' => '撤銷更換',
			'profileEdit.avatarTooLarge' => '圖片超過 30 MB',
			'profileEdit.avatarUnreadable' => '無法讀取這張圖片',
			'profileEdit.avatarPrepareFailed' => '無法處理這張圖片',
			'profileEdit.cropTitle' => '裁剪頭像',
			'profileEdit.cropZoom' => '縮放',
			'profileEdit.cropDone' => '完成',
			'workspaceEdit.title' => '工作環境',
			'workspaceEdit.pc' => '電腦',
			'workspaceEdit.monitor' => '顯示器',
			'workspaceEdit.tool' => '軟體',
			'workspaceEdit.scanner' => '掃描器',
			'workspaceEdit.tablet' => '繪圖板',
			'workspaceEdit.mouse' => '滑鼠',
			'workspaceEdit.printer' => '印表機',
			'workspaceEdit.desktop' => '桌面上的物品',
			'workspaceEdit.music' => '作畫時聽的音樂',
			'workspaceEdit.desk' => '桌子',
			'workspaceEdit.chair' => '椅子',
			'workspaceEdit.comment' => '其他',
			_ => null,
		};
	}
}
