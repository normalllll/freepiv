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
class TranslationsZhCn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsZhCn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhCn,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-CN>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsZhCn _root = this; // ignore: unused_field

	@override 
	TranslationsZhCn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsZhCn(meta: meta ?? this.$meta);

	// Translations
	@override late final Translations$downloadEntry$zh_CN downloadEntry = Translations$downloadEntry$zh_CN.internal(_root);
	@override late final Translations$novelText$zh_CN novelText = Translations$novelText$zh_CN.internal(_root);
	@override late final Translations$signOut$zh_CN signOut = Translations$signOut$zh_CN.internal(_root);
	@override late final Translations$accounts$zh_CN accounts = Translations$accounts$zh_CN.internal(_root);
	@override late final Translations$appSearch$zh_CN appSearch = Translations$appSearch$zh_CN.internal(_root);
	@override late final Translations$frost$zh_CN frost = Translations$frost$zh_CN.internal(_root);
	@override late final Translations$nativeWindow$zh_CN nativeWindow = Translations$nativeWindow$zh_CN.internal(_root);
	@override late final Translations$discover$zh_CN discover = Translations$discover$zh_CN.internal(_root);
	@override late final Translations$app$zh_CN app = Translations$app$zh_CN.internal(_root);
	@override late final Translations$navigation$zh_CN navigation = Translations$navigation$zh_CN.internal(_root);
	@override late final Translations$errors$zh_CN errors = Translations$errors$zh_CN.internal(_root);
	@override late final Translations$common$zh_CN common = Translations$common$zh_CN.internal(_root);
	@override late final Translations$refresh$zh_CN refresh = Translations$refresh$zh_CN.internal(_root);
	@override late final Translations$toast$zh_CN toast = Translations$toast$zh_CN.internal(_root);
	@override late final Translations$login$zh_CN login = Translations$login$zh_CN.internal(_root);
	@override late final Translations$settings$zh_CN settings = Translations$settings$zh_CN.internal(_root);
	@override late final Translations$me$zh_CN me = Translations$me$zh_CN.internal(_root);
	@override late final Translations$about$zh_CN about = Translations$about$zh_CN.internal(_root);
	@override late final Translations$home$zh_CN home = Translations$home$zh_CN.internal(_root);
	@override late final Translations$ranking$zh_CN ranking = Translations$ranking$zh_CN.internal(_root);
	@override late final Translations$search$zh_CN search = Translations$search$zh_CN.internal(_root);
	@override late final Translations$user$zh_CN user = Translations$user$zh_CN.internal(_root);
	@override late final Translations$newest$zh_CN newest = Translations$newest$zh_CN.internal(_root);
	@override late final Translations$illust$zh_CN illust = Translations$illust$zh_CN.internal(_root);
	@override late final Translations$novel$zh_CN novel = Translations$novel$zh_CN.internal(_root);
	@override late final Translations$follow$zh_CN follow = Translations$follow$zh_CN.internal(_root);
	@override late final Translations$richText$zh_CN richText = Translations$richText$zh_CN.internal(_root);
	@override late final Translations$fanbox$zh_CN fanbox = Translations$fanbox$zh_CN.internal(_root);
	@override late final Translations$pixivision$zh_CN pixivision = Translations$pixivision$zh_CN.internal(_root);
	@override late final Translations$artworkCard$zh_CN artworkCard = Translations$artworkCard$zh_CN.internal(_root);
	@override late final Translations$illustDetail$zh_CN illustDetail = Translations$illustDetail$zh_CN.internal(_root);
	@override late final Translations$viewer$zh_CN viewer = Translations$viewer$zh_CN.internal(_root);
	@override late final Translations$userPage$zh_CN userPage = Translations$userPage$zh_CN.internal(_root);
	@override late final Translations$novelDetail$zh_CN novelDetail = Translations$novelDetail$zh_CN.internal(_root);
	@override late final Translations$commentsPage$zh_CN commentsPage = Translations$commentsPage$zh_CN.internal(_root);
	@override late final Translations$searchPage$zh_CN searchPage = Translations$searchPage$zh_CN.internal(_root);
	@override late final Translations$downloadsPage$zh_CN downloadsPage = Translations$downloadsPage$zh_CN.internal(_root);
	@override late final Translations$loginPage$zh_CN loginPage = Translations$loginPage$zh_CN.internal(_root);
	@override late final Translations$fanboxPage$zh_CN fanboxPage = Translations$fanboxPage$zh_CN.internal(_root);
	@override late final Translations$discoverPage$zh_CN discoverPage = Translations$discoverPage$zh_CN.internal(_root);
	@override late final Translations$privacy$zh_CN privacy = Translations$privacy$zh_CN.internal(_root);
	@override late final Translations$bookmarkOptions$zh_CN bookmarkOptions = Translations$bookmarkOptions$zh_CN.internal(_root);
	@override late final Translations$series$zh_CN series = Translations$series$zh_CN.internal(_root);
	@override late final Translations$history$zh_CN history = Translations$history$zh_CN.internal(_root);
	@override late final Translations$block$zh_CN block = Translations$block$zh_CN.internal(_root);
	@override late final Translations$watchlist$zh_CN watchlist = Translations$watchlist$zh_CN.internal(_root);
	@override late final Translations$profileEdit$zh_CN profileEdit = Translations$profileEdit$zh_CN.internal(_root);
	@override late final Translations$workspaceEdit$zh_CN workspaceEdit = Translations$workspaceEdit$zh_CN.internal(_root);
}

// Path: downloadEntry
class Translations$downloadEntry$zh_CN extends Translations$downloadEntry$en_US {
	Translations$downloadEntry$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get retryFailed => '重试失败';
	@override String get clearCompleted => '清除已完成';
	@override String get viewAll => '查看全部';
	@override String get viewDownloads => '查看下载';
}

// Path: novelText
class Translations$novelText$zh_CN extends Translations$novelText$en_US {
	Translations$novelText$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get loadFailed => '正文加载失败';
}

// Path: signOut
class Translations$signOut$zh_CN extends Translations$signOut$en_US {
	Translations$signOut$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '退出 Pixiv 登录？';
	@override String get message => '需要重新登录才能浏览。下载记录和设置会保留在这台设备上。';
	@override String get confirm => '退出登录';
}

// Path: accounts
class Translations$accounts$zh_CN extends Translations$accounts$en_US {
	Translations$accounts$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get switchAccount => '切换账号';
	@override String get current => '当前';
	@override String switchTo({required Object name}) => '切换到 ${name}';
	@override String get needsSignIn => '需要重新登录';
	@override String get add => '添加账号';
	@override String get manage => '管理账号';
	@override String get signOutOne => '退出此账号';
	@override String signOutTitle({required Object name}) => '退出 ${name} 的登录？';
	@override String get signOutMessage => '此账号会从应用中移除。下载记录和设置会保留在这台设备上。';
	@override String switched({required Object name}) => '已切换到 ${name}';
	@override String get switchFailed => '无法切换账号';
	@override String get addTitle => '添加账号';
	@override String get addIntro => '在浏览器中登录另一个 Pixiv 账号，当前账号保持登录。';
}

// Path: appSearch
class Translations$appSearch$zh_CN extends Translations$appSearch$en_US {
	Translations$appSearch$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get placeholder => '搜索 Pixiv';
	@override String get allHistory => '全部历史';
	@override String get allTrendingTags => '全部热门标签';
	@override String searchIllust({required Object query}) => '在插画·漫画中搜索“${query}”';
	@override String searchNovel({required Object query}) => '在小说中搜索“${query}”';
	@override String searchUser({required Object query}) => '在用户中搜索“${query}”';
	@override String get openGroup => '直接打开';
	@override String get tagGroup => '标签补全';
	@override String get noSuggestions => '没有建议';
	@override String get suggestionsFailed => '无法加载建议';
}

// Path: frost
class Translations$frost$zh_CN extends Translations$frost$en_US {
	Translations$frost$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get retry => '重试';
	@override String get error => '错误';
	@override String get errorDetails => '错误详情';
	@override String get copyDetails => '复制详情';
	@override String get copied => '已复制';
	@override String get loading => '正在加载';
	@override String get actionSucceeded => '操作成功';
	@override String get actionFailed => '操作失败';
	@override String get loadFailed => '加载失败';
	@override String get noItems => '暂无内容';
	@override String get noMoreItems => '没有更多内容';
	@override String get pullToRefresh => '下拉刷新';
	@override String get releaseToRefresh => '松开刷新';
	@override String get refreshing => '正在刷新';
	@override String get refreshComplete => '刷新完成';
	@override String get refreshFailed => '刷新失败';
	@override String get previous => '上一个';
	@override String get next => '下一个';
	@override String get back => '返回';
	@override String get more => '更多';
	@override String get expandNavigation => '展开侧栏';
	@override String get collapseNavigation => '收起侧栏';
	@override String get clearText => '清除文字';
	@override String get search => '搜索';
	@override String noResults({required Object query}) => '未找到“${query}”的结果';
	@override String get clearSearch => '清除搜索';
	@override String get dismiss => '关闭';
	@override String get expandText => '展开';
	@override String get collapseText => '收起';
	@override String get showAll => '显示全部';
	@override String get copy => '复制';
	@override String get clearAll => '全部清除';
	@override String get showPassword => '显示密码';
	@override String get hidePassword => '隐藏密码';
	@override String get chooseDate => '选择日期';
	@override String get chooseTime => '选择时间';
	@override String get increment => '增加';
	@override String get decrement => '减少';
	@override String get reorderHandle => '调整顺序';
	@override String get sortAscending => '升序';
	@override String get sortDescending => '降序';
	@override String get play => '播放';
	@override String get pause => '暂停';
	@override String get loop => '循环';
	@override String get live => '直播';
	@override String get mute => '静音';
	@override String get unmute => '取消静音';
	@override String get fullscreen => '全屏';
	@override String get exitFullscreen => '退出全屏';
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '还原';
	@override String get close => '关闭';
	@override String get cancel => '取消';
	@override String get apply => '应用';
	@override String get clear => '清除';
	@override String get choose => '选择';
	@override String get showInFolder => '在文件夹中显示';
	@override String selectedCount({required Object count}) => '已选 ${count} 项';
	@override String pageOf({required Object page, required Object total}) => '第 ${page} 页，共 ${total} 页';
	@override String get selectAll => '全选';
	@override String get done => '完成';
	@override String itemPosition({required Object position, required Object total}) => '第 ${position} 项，共 ${total} 项';
	@override String tableDimensions({required Object rows, required Object columns}) => '${rows} 行，${columns} 列';
	@override String get taskQueued => '等待中';
	@override String get taskRunning => '下载中';
	@override String get taskPaused => '已暂停';
	@override String get taskCompleted => '已完成';
	@override String get taskFailed => '失败';
	@override String get taskCancelled => '已取消';
	@override String get remove => '移除';
	@override String get seek => '播放位置';
	@override String showReplies({required Object count}) => '显示 ${count} 条回复';
	@override String moreMedia({required Object count}) => '还有 ${count} 张图片';
	@override String navigationCount({required Object count}) => '${count} 项';
	@override String navigationCountOne({required Object count}) => '${count} 项';
	@override String navigationProgress({required Object progress}) => '已完成 ${progress}%';
	@override String get listSeparator => '，';
	@override String retryAfter({required Object seconds}) => '${seconds} 秒后重试';
}

// Path: nativeWindow
class Translations$nativeWindow$zh_CN extends Translations$nativeWindow$en_US {
	Translations$nativeWindow$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get minimize => '最小化';
	@override String get maximize => '最大化';
	@override String get restore => '还原';
	@override String get close => '关闭';
	@override String get illust => '插画';
	@override String get manga => '漫画';
	@override String get novel => '小说';
	@override String workFallback({required Object type, required Object id}) => '${type}：${id}';
	@override String workTitle({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}';
	@override String relatedTitle({required Object title}) => '相似作品 · ${title}';
	@override String get user => '用户';
	@override String userFallback({required Object id}) => '用户：${id}';
	@override String viewerTitle({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}';
}

// Path: discover
class Translations$discover$zh_CN extends Translations$discover$en_US {
	Translations$discover$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get searchHint => '搜索 Pixiv';
	@override String get history => '搜索历史';
	@override String get viewAll => '查看全部';
	@override String get clearHistory => '清空历史';
	@override String get deleteHistoryItem => '删除这条搜索记录';
	@override String get emptyHistory => '搜索记录会显示在这里';
}

// Path: app
class Translations$app$zh_CN extends Translations$app$en_US {
	Translations$app$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => 'freepiv';
}

// Path: navigation
class Translations$navigation$zh_CN extends Translations$navigation$en_US {
	Translations$navigation$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get backToFirst => '回到第一页';
	@override String get home => '首页';
	@override String get search => '搜索';
	@override String get newest => '最新';
	@override String get ranking => '排行榜';
	@override String get me => '我的';
	@override String get settings => '设置';
	@override String get more => '更多';
	@override String get expand => '展开导航';
	@override String get collapse => '收起导航';
	@override String get downloads => '下载';
	@override String get about => '关于';
}

// Path: errors
class Translations$errors$zh_CN extends Translations$errors$en_US {
	Translations$errors$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get generic => '内容加载失败，请重试。';
	@override String get connection => '请检查网络连接后重试。';
	@override String get session => '登录已过期，请重新登录。';
	@override String get forbidden => '你暂无权限查看此内容。';
	@override String get missing => '此内容已不可用。';
}

// Path: common
class Translations$common$zh_CN extends Translations$common$en_US {
	Translations$common$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get viewLog => '查看日志';
	@override String get apply => '应用';
	@override String get reset => '重置';
	@override String get discover => '发现';
	@override String get back => '返回';
	@override String get cancel => '取消';
	@override String get retry => '重试';
	@override String get send => '发送';
	@override String get filter => '筛选';
	@override String get type => '类型';
	@override String get id => 'ID';
	@override String get error => '错误';
	@override String get notFound => '未找到';
	@override String copy({required Object label}) => '复制${label}';
	@override String labelValue({required Object label, required Object value}) => '${label}：${value}';
	@override String errorWithCause({required Object message, required Object cause}) => '${message}：${cause}';
	@override String get errorDetails => '错误详情';
	@override String get copyDetails => '复制详情';
	@override String get detailsCopied => '已复制错误详情';
	@override String get refresh => '刷新';
}

// Path: refresh
class Translations$refresh$zh_CN extends Translations$refresh$en_US {
	Translations$refresh$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get pullToRefresh => '下拉刷新';
	@override String get releaseToRefresh => '松开刷新';
	@override String get refreshing => '正在刷新';
	@override String get refreshComplete => '刷新完成';
	@override String get refreshFailed => '刷新失败';
	@override String get pullToLoadMore => '上拉加载更多';
	@override String get releaseToLoad => '松开加载';
	@override String get loading => '正在加载';
	@override String get loadComplete => '加载完成';
	@override String get noMoreItems => '没有更多内容';
	@override String get loadFailed => '加载失败';
	@override String get lastUpdated => '最后更新 %T';
}

// Path: toast
class Translations$toast$zh_CN extends Translations$toast$en_US {
	Translations$toast$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get bookmarkFailed => '收藏失败';
	@override String get followFailed => '关注失败';
}

// Path: login
class Translations$login$zh_CN extends Translations$login$en_US {
	Translations$login$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '登录';
	@override String get notSignedIn => '未登录 Pixiv';
	@override String signedInAs({required Object name}) => '已登录为 ${name}';
	@override String get signInToPixiv => '登录 Pixiv';
	@override String get signInAgain => '重新登录';
	@override String get openingBrowser => '正在打开浏览器';
	@override String get apiNotInitialized => 'Pixiv API 尚未初始化。';
	@override String get desktopOnly => '系统浏览器登录目前仅支持 Linux、macOS 和 Windows。';
	@override String get openedInBrowser => '已在系统浏览器中打开 Pixiv 登录。完成登录后请返回应用。';
	@override String callbackMissingCode({required Object uri}) => 'Pixiv 回调缺少 code：${uri}';
	@override String get callbackReceived => '已收到 Pixiv 回调，正在获取令牌。';
	@override String get browserOpenUnsupported => '当前环境尚未实现系统浏览器打开功能。';
	@override String browserOpenFailed({required Object browser, required Object output}) => '${browser} 打开登录链接失败：${output}';
	@override String get proxyHint => '如果你使用了网路代理请在此设置代理地址再进行登录。';
}

// Path: settings
class Translations$settings$zh_CN extends Translations$settings$en_US {
	Translations$settings$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override late final Translations$settings$theme$zh_CN theme = Translations$settings$theme$zh_CN.internal(_root);
	@override late final Translations$settings$language$zh_CN language = Translations$settings$language$zh_CN.internal(_root);
	@override late final Translations$settings$images$zh_CN images = Translations$settings$images$zh_CN.internal(_root);
	@override late final Translations$settings$downloads$zh_CN downloads = Translations$settings$downloads$zh_CN.internal(_root);
	@override late final Translations$settings$proxy$zh_CN proxy = Translations$settings$proxy$zh_CN.internal(_root);
	@override late final Translations$settings$account$zh_CN account = Translations$settings$account$zh_CN.internal(_root);
}

// Path: me
class Translations$me$zh_CN extends Translations$me$en_US {
	Translations$me$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get profile => '个人主页';
	@override String get openProfile => '打开个人主页';
	@override String get following => '我的关注';
	@override String get followers => '我的粉丝';
	@override String get mypixiv => '好P友';
	@override String get emptyFollowing => '暂无关注用户';
	@override String get emptyFollowers => '暂无粉丝';
	@override String get emptyMypixiv => '还没有好P友';
	@override String get about => '关于';
	@override String get settings => '设置';
	@override String get watchlist => '我的追更';
	@override String get history => '浏览记录';
	@override String get editProfile => '编辑资料';
	@override String get workspace => '工作环境';
}

// Path: about
class Translations$about$zh_CN extends Translations$about$en_US {
	Translations$about$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '关于';
	@override String get appName => 'freepiv';
	@override String get subtitle => '一个用于浏览 Pixiv 内容的轻量客户端。这里可以查看当前版本、检查更新并打开项目下载页面。';
	@override String get project => '项目';
	@override String get projectPage => '项目主页';
	@override String get releasePage => '发布页面';
	@override String get versionInfo => '版本信息';
	@override String get appVersion => '应用版本';
	@override String get latestVersion => '最新版本';
	@override String currentVersion({required Object version, required Object buildNumber}) => '当前版本 ${version}+${buildNumber}';
	@override String get noCachedUpdate => '暂无可用更新';
	@override String get loading => '加载中';
	@override String get community => '社区';
	@override String get telegram => 'Telegram';
	@override String get discord => 'Discord';
	@override String get checkUpdate => '检查更新';
	@override String get checkingUpdateShort => '检查中';
	@override String get checkingUpdate => '正在检查更新';
	@override String get noUpdate => '当前已是最新版本';
	@override String updateAvailable({required Object version, required Object buildNumber}) => '发现新版本 ${version}+${buildNumber}';
	@override String get checkUpdateFailed => '检查更新失败';
	@override String get downloadPage => '下载页面';
	@override String get downloadAssetUnavailable => '未找到适合当前平台的下载项，已打开发布页面。';
	@override String get openDownloadFailed => '打开下载页面失败';
	@override String get openLinkFailed => '打开链接失败';
	@override String latestValue({required Object version, required Object buildNumber}) => '最新版本 ${version}+${buildNumber}';
	@override String get downloadUpdate => '下载';
	@override String downloadingUpdate({required Object version, required Object buildNumber}) => '正在下载 ${version}+${buildNumber}';
	@override String get reconnectingUpdate => '连接中断，正在重新连接';
	@override String updateReady({required Object version, required Object buildNumber}) => '${version}+${buildNumber} 已可安装';
	@override String get restartToUpdate => '重启并更新';
	@override String get restartingToUpdate => '正在重启以更新';
	@override String get downloadUpdateFailed => '更新下载失败';
	@override String get installUpdateFailed => '更新安装失败';
	@override String get updateUntrusted => '无法验证更新包，已拒绝更新';
	@override String get viewUpdate => '查看';
	@override String get restartWithDownloadsTitle => '下载尚未完成，仍要重启？';
	@override String restartWithDownloadsMessage({required Object count}) => '未完成的下载：${count} 项。重启会中断它们，之后可在下载页重试。';
	@override String get restartAnyway => '仍要重启';
	@override String get installUpdate => '安装';
	@override String get confirmInstall => '请在系统弹窗中确认安装';
	@override String get allowInstalls => '请在系统设置中允许 freepiv 安装应用，然后再次点击“安装”';
	@override String get installWithDownloadsTitle => '下载尚未完成，仍要安装？';
	@override String installWithDownloadsMessage({required Object count}) => '未完成的下载：${count} 项。安装会关闭应用并中断它们，之后可在下载页重试。';
	@override String get installAnyway => '仍要安装';
	@override String get getInstaller => '获取可自动更新的版本';
	@override String get getInstallerHint => '安装后可在应用内更新，账号、设置和历史记录都会保留。';
}

// Path: home
class Translations$home$zh_CN extends Translations$home$en_US {
	Translations$home$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => '暂无推荐';
	@override String get emptyMessage => '下拉即可重新获取推荐。';
	@override String get rankings => '排行榜';
	@override String get seeMore => '查看更多';
	@override String get recommended => '推荐';
	@override String get illustrations => '插画';
	@override String get manga => '漫画';
	@override String get novels => '小说';
	@override String get users => '用户';
}

// Path: ranking
class Translations$ranking$zh_CN extends Translations$ranking$en_US {
	Translations$ranking$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get emptyTitle => '暂无排行榜作品';
	@override String get emptyMessage => '下拉即可重新获取排行榜。';
	@override late final Translations$ranking$date$zh_CN date = Translations$ranking$date$zh_CN.internal(_root);
	@override late final Translations$ranking$types$zh_CN types = Translations$ranking$types$zh_CN.internal(_root);
	@override late final Translations$ranking$modes$zh_CN modes = Translations$ranking$modes$zh_CN.internal(_root);
	@override String get r18Section => 'R-18';
}

// Path: search
class Translations$search$zh_CN extends Translations$search$en_US {
	Translations$search$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get placeholder => '搜索标签、作品 ID 或用户 ID';
	@override String get submit => '搜索';
	@override String get trendingTags => '热门标签';
	@override String get emptyTrendingTitle => '暂无热门标签';
	@override String get emptyTrendingMessage => '下拉即可重新获取热门标签。';
	@override String get noSuggestions => '没有候选词';
	@override late final Translations$search$filters$zh_CN filters = Translations$search$filters$zh_CN.internal(_root);
	@override late final Translations$search$type$zh_CN type = Translations$search$type$zh_CN.internal(_root);
	@override late final Translations$search$sort$zh_CN sort = Translations$search$sort$zh_CN.internal(_root);
	@override late final Translations$search$target$zh_CN target = Translations$search$target$zh_CN.internal(_root);
	@override late final Translations$search$contentType$zh_CN contentType = Translations$search$contentType$zh_CN.internal(_root);
	@override late final Translations$search$ratio$zh_CN ratio = Translations$search$ratio$zh_CN.internal(_root);
	@override late final Translations$search$size$zh_CN size = Translations$search$size$zh_CN.internal(_root);
	@override late final Translations$search$date$zh_CN date = Translations$search$date$zh_CN.internal(_root);
	@override late final Translations$search$bookmarks$zh_CN bookmarks = Translations$search$bookmarks$zh_CN.internal(_root);
	@override late final Translations$search$direct$zh_CN direct = Translations$search$direct$zh_CN.internal(_root);
	@override late final Translations$search$empty$zh_CN empty = Translations$search$empty$zh_CN.internal(_root);
}

// Path: user
class Translations$user$zh_CN extends Translations$user$en_US {
	Translations$user$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get noPublicWorks => '暂无公开作品';
	@override late final Translations$user$tabs$zh_CN tabs = Translations$user$tabs$zh_CN.internal(_root);
	@override late final Translations$user$related$zh_CN related = Translations$user$related$zh_CN.internal(_root);
	@override late final Translations$user$stats$zh_CN stats = Translations$user$stats$zh_CN.internal(_root);
	@override late final Translations$user$bookmarks$zh_CN bookmarks = Translations$user$bookmarks$zh_CN.internal(_root);
	@override late final Translations$user$empty$zh_CN empty = Translations$user$empty$zh_CN.internal(_root);
	@override late final Translations$user$profile$zh_CN profile = Translations$user$profile$zh_CN.internal(_root);
	@override late final Translations$user$meta$zh_CN meta = Translations$user$meta$zh_CN.internal(_root);
	@override late final Translations$user$error$zh_CN error = Translations$user$error$zh_CN.internal(_root);
}

// Path: newest
class Translations$newest$zh_CN extends Translations$newest$en_US {
	Translations$newest$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override late final Translations$newest$audience$zh_CN audience = Translations$newest$audience$zh_CN.internal(_root);
	@override late final Translations$newest$workType$zh_CN workType = Translations$newest$workType$zh_CN.internal(_root);
	@override late final Translations$newest$followScope$zh_CN followScope = Translations$newest$followScope$zh_CN.internal(_root);
	@override String get emptyTitle => '暂无最新作品';
	@override String compactFilter({required Object workType, required Object scope}) => '${workType} · ${scope}';
	@override String novelChars({required Object count}) => '${count} 字';
	@override String novelPages({required Object count}) => '${count} 页';
	@override late final Translations$newest$empty$zh_CN empty = Translations$newest$empty$zh_CN.internal(_root);
}

// Path: illust
class Translations$illust$zh_CN extends Translations$illust$en_US {
	Translations$illust$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get pageJump => '跳转页码';
	@override late final Translations$illust$contextMenu$zh_CN contextMenu = Translations$illust$contextMenu$zh_CN.internal(_root);
	@override late final Translations$illust$imageLabels$zh_CN imageLabels = Translations$illust$imageLabels$zh_CN.internal(_root);
	@override late final Translations$illust$toast$zh_CN toast = Translations$illust$toast$zh_CN.internal(_root);
	@override late final Translations$illust$tooltip$zh_CN tooltip = Translations$illust$tooltip$zh_CN.internal(_root);
	@override late final Translations$illust$section$zh_CN section = Translations$illust$section$zh_CN.internal(_root);
	@override late final Translations$illust$metadata$zh_CN metadata = Translations$illust$metadata$zh_CN.internal(_root);
	@override late final Translations$illust$badge$zh_CN badge = Translations$illust$badge$zh_CN.internal(_root);
	@override late final Translations$illust$stats$zh_CN stats = Translations$illust$stats$zh_CN.internal(_root);
	@override late final Translations$illust$tags$zh_CN tags = Translations$illust$tags$zh_CN.internal(_root);
	@override late final Translations$illust$comments$zh_CN comments = Translations$illust$comments$zh_CN.internal(_root);
	@override late final Translations$illust$works$zh_CN works = Translations$illust$works$zh_CN.internal(_root);
	@override late final Translations$illust$related$zh_CN related = Translations$illust$related$zh_CN.internal(_root);
}

// Path: novel
class Translations$novel$zh_CN extends Translations$novel$en_US {
	Translations$novel$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override late final Translations$novel$detail$zh_CN detail = Translations$novel$detail$zh_CN.internal(_root);
	@override late final Translations$novel$reader$zh_CN reader = Translations$novel$reader$zh_CN.internal(_root);
}

// Path: follow
class Translations$follow$zh_CN extends Translations$follow$en_US {
	Translations$follow$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get tooltipFollow => '关注用户';
	@override String get tooltipUnfollow => '取消关注';
	@override String get followed => '已关注';
	@override String get follow => '关注';
	@override String get restrictTitle => '关注方式';
}

// Path: richText
class Translations$richText$zh_CN extends Translations$richText$en_US {
	Translations$richText$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String twitterUser({required Object username}) => 'Twitter：${username}';
	@override String illustId({required Object id}) => '插画 ID：${id}';
	@override String userId({required Object id}) => '用户 ID：${id}';
}

// Path: fanbox
class Translations$fanbox$zh_CN extends Translations$fanbox$en_US {
	Translations$fanbox$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get accountConnected => '已登录';
	@override String get updateSession => '更新 Cookie';
	@override String get title => 'FANBOX';
	@override String get home => '关注动态';
	@override String get feedGroup => '动态';
	@override String get supporting => '赞助动态';
	@override String get following => '关注的创作者';
	@override String get recommended => '发现创作者';
	@override String get pixiv => 'Pixiv 关注';
	@override String get plans => '已赞助方案';
	@override String get searchCreators => '创作者';
	@override String get searchTags => '标签';
	@override String get notices => '通知';
	@override String get messages => '消息';
	@override String get bookmarks => '本地收藏';
	@override String get login => '登录 FANBOX';
	@override String get cookieHint => '粘贴 FANBOXSESSID 的值或 FANBOXSESSID=值';
	@override String get importSession => '导入登录文件';
	@override String get openWebsite => '打开 FANBOX 网站';
	@override String get loginHelp => '在浏览器登录后，从开发者工具 → 应用程序 → Cookies 复制 FANBOXSESSID。FANBOX 与 Pixiv 分别登录。';
	@override String get logout => '退出登录';
	@override String get empty => '暂无内容';
	@override String get loadMore => '加载更多';
	@override String get searchHint => '创作者名称、ID 或标签';
	@override String get creatorId => '通过 ID 打开创作者';
	@override String get posts => '文章';
	@override String get creatorPlans => '创作者方案';
	@override String restricted({required Object fee}) => '赞助达到 ¥${fee}／月可浏览';
	@override String get free => '公开文章';
	@override String get readable => '当前可浏览';
	@override String get viewPlans => '查看赞助方案';
	@override String monthlyFee({required Object fee}) => '¥${fee}／月';
	@override String get supportOnWebsite => '在 FANBOX 查看方案';
	@override String get follow => '关注';
	@override String get unfollow => '取消关注';
	@override String get like => '点赞';
	@override String get liked => '已点赞';
	@override String get comments => '评论';
	@override String get reply => '回复';
	@override String get commentHint => '输入评论';
	@override String get deleteComment => '删除评论';
	@override String get deleteConfirm => '删除这条评论？';
	@override String get send => '发送';
	@override String get save => '收藏文章';
	@override String get saved => '已收藏';
	@override String get download => '下载';
	@override String get downloadAll => '下载全部媒体';
	@override String get downloadCreator => '批量下载创作者文章';
	@override String get fanCard => '粉丝卡';
	@override String get previous => '上一篇';
	@override String get next => '下一篇';
	@override String get unknown => '暂不支持此内容格式，可打开原文查看。';
	@override String get openOriginal => '打开原文';
	@override String get openLink => '打开链接';
	@override String get sessionExpired => 'FANBOX 会话无效或已过期，请重新登录。';
	@override String get requestFailed => '无法加载 FANBOX，请检查网络或重试。';
	@override String get accessDenied => 'FANBOX 拒绝了请求，请检查访问权限或打开网站。';
	@override String get environmentBlocked => 'FANBOX 拒绝了来自当前环境的请求，可能与网络或代理有关。';
	@override String get signInAgainRequired => 'FANBOX 要求在本应用中重新登录后才提供这篇文章，你也可以在 FANBOX 官方页面阅读。这并不代表你没有阅读权限。';
	@override String get signInAgain => '重新登录';
	@override String get readOnWebsite => '在 FANBOX 页面阅读';
	@override String get readOnWebsiteHelp => '这是 FANBOX 官方页面，使用页面自己的登录状态，可能会要求验证此浏览器。';
	@override String get postRefused => '无法打开这篇文章';
	@override String get plansUnlocking => '可解锁本文的方案';
	@override String get plansLower => '不包含本文的方案';
	@override String noPlanUnlocks({required Object fee}) => '目前没有达到 ¥${fee}／月的方案';
	@override String postId({required Object id}) => '文章 ${id}';
	@override String get removeSaved => '取消收藏';
	@override String get removeSavedConfirm => '要从本地收藏中移除这篇文章吗？';
	@override String get rateLimited => '请求过于频繁，请稍后重试。';
	@override String get loginFailed => '无法验证会话，请检查 Cookie 和代理设置。';
	@override String get working => '处理中';
	@override String get cancel => '取消';
	@override String get retry => '重试';
	@override String get done => '完成';
	@override String get newNotice => '未读';
	@override String get unknownNotice => 'FANBOX 动态';
	@override String get chooseFolder => '选择下载文件夹';
	@override String get unsupportedUrl => '无法打开此链接。';
	@override String get restrictedInfo => '文章卡片会保留，正文需要符合金额要求的赞助方案。';
	@override String get noPlans => '暂无可用方案';
	@override String get downloadPreparing => '正在收集有权浏览的文章';
	@override String downloadQueued({required Object count}) => '已加入下载队列：${count} 个文件';
	@override String get downloadNothingNew => '这些文件都已在下载队列中';
	@override String get browserLogin => '浏览器登录';
	@override String get manualLogin => '手动填写 Cookie';
	@override String get browserHelp => '请在官方页面完成登录，验证会话成功后会自动关闭登录窗口。';
	@override String get browserCheck => '我已登录';
	@override String get browserCheckFailed => '验证失败，请选择“我已登录”重试。';
	@override String get browserUnavailable => '无法打开或读取登录页面，请重试或手动填写 Cookie。';
	@override String get browserProxyUnsupported => '登录浏览器无法使用当前代理。请使用支持的 HTTP/SOCKS5 代理、系统代理，或手动填写 Cookie。';
	@override String get browserCleanupFailed => '已退出，但浏览器数据未能清理；下次浏览器登录前会重新清理。';
	@override String get browserTimedOut => '登录已超时，请关闭窗口后重新开始。';
	@override String get browserBusy => '另一个登录窗口尚未关闭，请稍后重试。';
	@override String get runtimeTitle => '安装登录组件';
	@override String get runtimeMissing => '缺少 WebView2 运行时或运行时不可用，请安装后重新检测。';
	@override String get runtimeInstall => '前往微软下载 WebView2';
	@override String get runtimeHelp => '在微软网站选择 Evergreen Runtime；在线安装失败时可使用独立安装包。其他应用功能不受影响。';
	@override String get runtimeRecheck => '重新检测';
}

// Path: pixivision
class Translations$pixivision$zh_CN extends Translations$pixivision$en_US {
	Translations$pixivision$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => 'pixivision';
	@override String get searchHint => '搜索 pixivision';
	@override String get latest => '最新';
	@override String get ranking => '月榜';
	@override String get recommended => '推荐';
	@override String get tags => '标签';
	@override String get allCategories => '全部分类';
	@override String get empty => '暂无文章';
	@override String get requestFailed => '内容加载失败，请重试。';
	@override String get loadMore => '加载更多';
	@override String get openOriginal => '查看原文';
	@override String get openFailed => '无法打开链接';
	@override String get translations => '其他语言';
	@override String get previous => '上一篇';
	@override String get next => '下一篇';
	@override String get unsupported => '此内容可在原文页面查看。';
	@override String userId({required Object id}) => 'User ID: ${id}';
	@override String userName({required Object name}) => '用户: ${name}';
}

// Path: artworkCard
class Translations$artworkCard$zh_CN extends Translations$artworkCard$en_US {
	Translations$artworkCard$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get ai => 'AI';
	@override String get ugoira => '动图';
	@override String semantics({required Object title, required Object author}) => '${title}，作者 ${author}';
	@override String menuHeader({required Object title, required Object author}) => '${title} · ${author}';
	@override String get openAuthor => '打开作者';
}

// Path: illustDetail
class Translations$illustDetail$zh_CN extends Translations$illustDetail$en_US {
	Translations$illustDetail$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get downloadGif => '下载 GIF';
	@override String get copyGif => '复制 GIF';
	@override String get pause => '暂停';
	@override late final Translations$illustDetail$ugoira$zh_CN ugoira = Translations$illustDetail$ugoira$zh_CN.internal(_root);
	@override String bookmarkCount({required Object count}) => '收藏 ${count}';
	@override String get copyId => '复制 ID';
	@override String views({required Object count}) => '${count} 次浏览';
	@override String pages({required Object count}) => '${count} 页';
	@override String get copyTag => '复制标签';
	@override String allComments({required Object count}) => '查看全部 ${count} 条评论';
	@override String get moreRelated => '查看更多';
	@override String get missing => '作品不存在或无权查看';
}

// Path: viewer
class Translations$viewer$zh_CN extends Translations$viewer$en_US {
	Translations$viewer$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String counter({required Object page, required Object total}) => '${page} / ${total}';
	@override String counterLabel({required Object page, required Object total}) => '第 ${page} 页，共 ${total} 页';
	@override String get loading => '正在加载原图';
}

// Path: userPage
class Translations$userPage$zh_CN extends Translations$userPage$en_US {
	Translations$userPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get copyLink => '复制主页链接';
	@override String get linkCopied => '已复制链接';
	@override String get openInBrowser => '在浏览器中打开';
	@override String get copyBio => '复制简介';
	@override String get bioCopied => '已复制简介';
	@override String get copyFailed => '无法复制';
	@override String get openFailed => '无法打开链接';
}

// Path: novelDetail
class Translations$novelDetail$zh_CN extends Translations$novelDetail$en_US {
	Translations$novelDetail$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get missing => '小说不存在或无权查看';
	@override String get bookmark => '收藏';
	@override String get bookmarked => '已收藏';
	@override String bookmarks({required Object count}) => '${count} 收藏';
	@override String get related => '相关小说';
	@override String get noRelated => '暂无相关小说';
	@override String get authorNovels => '作者的其他小说';
	@override String get original => '原创';
	@override String readingTime({required Object minutes}) => '约 ${minutes} 分钟';
	@override String readingTimeHours({required Object hours, required Object minutes}) => '约 ${hours} 小时 ${minutes} 分钟';
	@override String readingTimeWholeHours({required Object hours}) => '约 ${hours} 小时';
	@override String get factPublished => '发布';
	@override String chapterCount({required Object count}) => '${count} 章';
	@override String sectionCount({required Object count}) => '${count} 节';
	@override String views({required Object count}) => '${count} 浏览';
	@override String partOf({required Object part, required Object total}) => '第 ${part} 话 / 共 ${total} 话';
	@override String get previousPart => '上一篇';
	@override String get nextPart => '下一篇';
	@override String get partsBetween => '中间的篇目';
	@override String allParts({required Object count}) => '全部 ${count} 话';
	@override String get seriesFailed => '无法加载系列';
}

// Path: commentsPage
class Translations$commentsPage$zh_CN extends Translations$commentsPage$en_US {
	Translations$commentsPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get empty => '还没有评论，来写第一条';
}

// Path: searchPage
class Translations$searchPage$zh_CN extends Translations$searchPage$en_US {
	Translations$searchPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get minWidth => '最小宽度';
	@override String get minHeight => '最小高度';
	@override String get clearFilters => '清除筛选';
	@override String get noUserFilters => '用户搜索没有筛选条件';
}

// Path: downloadsPage
class Translations$downloadsPage$zh_CN extends Translations$downloadsPage$en_US {
	Translations$downloadsPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get all => '全部';
	@override String get unfinished => '未完成';
	@override String get nothingUnfinished => '没有未完成的下载';
	@override String get nothingDone => '还没有下载过';
	@override String failedGroup({required Object count}) => '${count} 项失败';
}

// Path: loginPage
class Translations$loginPage$zh_CN extends Translations$loginPage$en_US {
	Translations$loginPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get intro => '在浏览器中登录 Pixiv 账号，然后回到这里';
	@override String get signIn => '在浏览器中登录';
	@override String get waiting => '请在浏览器中完成登录';
	@override String get reopen => '重新打开浏览器';
}

// Path: fanboxPage
class Translations$fanboxPage$zh_CN extends Translations$fanboxPage$en_US {
	Translations$fanboxPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get groupFeed => '动态';
	@override String get groupDiscover => '发现';
	@override String get groupMine => '我的';
	@override late final Translations$fanboxPage$shortTitles$zh_CN shortTitles = Translations$fanboxPage$shortTitles$zh_CN.internal(_root);
	@override String get searchPlaceholder => '搜索 FANBOX';
	@override String openPost({required Object id}) => '打开文章 ${id}';
	@override String openCreator({required Object id}) => '打开创作者 @${id}';
	@override String get creatorMissing => '没有这个创作者';
	@override String get postMissing => '文章不存在或已删除';
	@override String searchCreators({required Object query}) => '搜索创作者“${query}”';
	@override String searchTags({required Object query}) => '搜索标签“${query}”';
	@override String get accountSettings => 'FANBOX 账号设置';
	@override String get localOnly => '本机书签只保存在这台设备上';
	@override String get creatorPage => '打开创作者';
	@override String get noComments => '还没有评论';
	@override String get collecting => '正在收集帖子';
}

// Path: discoverPage
class Translations$discoverPage$zh_CN extends Translations$discoverPage$en_US {
	Translations$discoverPage$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get noArticles => '暂时没有文章';
}

// Path: privacy
class Translations$privacy$zh_CN extends Translations$privacy$en_US {
	Translations$privacy$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get label => '公开范围';
	@override String get public => '公开';
	@override String get private => '私密';
}

// Path: bookmarkOptions
class Translations$bookmarkOptions$zh_CN extends Translations$bookmarkOptions$en_US {
	Translations$bookmarkOptions$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '收藏选项';
	@override String get tags => '标签';
	@override String get addTag => '添加新标签，回车确认';
	@override String get noTags => '还没有可选的标签';
	@override String get remove => '移除收藏';
	@override String get save => '保存';
	@override String get failed => '收藏保存失败';
	@override String get loadFailed => '收藏信息加载失败';
}

// Path: series
class Translations$series$zh_CN extends Translations$series$en_US {
	Translations$series$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '系列';
	@override String link({required Object title}) => '系列 · ${title}';
	@override String episodes({required Object count}) => '${count} 话';
	@override String get concluded => '已完结';
	@override String get ongoing => '连载中';
	@override String get watch => '追更';
	@override String get watching => '追更中';
	@override String get watchFailed => '追更操作失败';
	@override String get startFromFirst => '从第 1 话开始';
	@override String get empty => '这个系列还没有作品';
}

// Path: history
class Translations$history$zh_CN extends Translations$history$en_US {
	Translations$history$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '浏览记录';
	@override String get record => '记录浏览历史';
	@override String get limit => '保存上限';
	@override String get illustrations => '插画·漫画';
	@override String get novels => '小说';
	@override String get localOnly => '只保存在这台设备上';
	@override String get empty => '还没有浏览记录';
	@override String get open => '打开';
	@override String get remove => '从浏览记录中删除';
	@override String get clear => '清空浏览记录';
	@override String get clearMessage => '将清空当前账号在这台设备上的浏览记录，小说的阅读进度会保留。无法撤销。';
	@override String get clearConfirm => '清空';
	@override String get lowerLimitTitle => '调低保存上限？';
	@override String lowerLimitMessage({required Object count}) => '将删除当前账号最旧的 ${count} 条浏览记录，无法撤销。';
	@override String get lowerLimitConfirm => '删除';
	@override String get limitScope => '仅当前账号';
	@override String get resetProgress => '重置阅读进度';
	@override String get resetProgressMessage => '将清除当前账号在这台设备上每部小说的阅读进度，浏览记录会保留。无法撤销。';
	@override String get resetProgressConfirm => '重置';
}

// Path: block
class Translations$block$zh_CN extends Translations$block$en_US {
	Translations$block$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '屏蔽';
	@override String get localOnly => '只在这台设备上生效，不影响 pixiv 账号';
	@override String get tags => '标签';
	@override String get users => '用户';
	@override String get addTag => '添加标签';
	@override String get tagName => '标签名';
	@override String get tagPlaceholder => '输入标签原文';
	@override String get emptyTags => '还没有屏蔽的标签';
	@override String get emptyUsers => '还没有屏蔽的用户，可在作者页或作品菜单里添加';
	@override String remove({required Object name}) => '取消屏蔽 ${name}';
	@override String get tagExists => '这个标签已经在屏蔽列表里';
	@override String get add => '添加';
	@override String get tagRequired => '请输入标签';
	@override String get blockUser => '屏蔽此用户';
	@override String get unblockUser => '取消屏蔽此用户';
	@override String get blockTag => '屏蔽此标签';
	@override String confirmTitle({required Object name}) => '屏蔽 ${name}？';
	@override String confirmMessage({required Object name}) => '${name} 的作品不会再出现在这台设备的推荐、动态、排行和搜索结果里。可以随时在设置里取消。';
	@override String get confirm => '屏蔽';
	@override String blocked({required Object name}) => '已屏蔽 ${name}';
	@override String unblocked({required Object name}) => '已取消屏蔽 ${name}';
	@override String get undo => '撤销';
}

// Path: watchlist
class Translations$watchlist$zh_CN extends Translations$watchlist$en_US {
	Translations$watchlist$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '我的追更';
	@override String get manga => '漫画';
	@override String get novels => '小说';
	@override String get emptyManga => '还没有追更的漫画';
	@override String get emptyNovels => '还没有追更的小说';
	@override String get unavailable => '此系列暂时无法显示';
	@override String updated({required Object date}) => '${date} 更新';
}

// Path: profileEdit
class Translations$profileEdit$zh_CN extends Translations$profileEdit$en_US {
	Translations$profileEdit$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '编辑资料';
	@override String get name => '昵称';
	@override String get nameRequired => '请输入昵称';
	@override String get gender => '性别';
	@override String get genderUnknown => '未指定';
	@override String get genderMale => '男';
	@override String get genderFemale => '女';
	@override String get birthday => '生日';
	@override String get notSet => '未设置';
	@override String get region => '地区';
	@override String get country => '国家';
	@override String get job => '职业';
	@override String get website => '网站';
	@override String get twitter => 'Twitter';
	@override String get bio => '简介';
	@override String get save => '保存';
	@override String get saved => '已保存';
	@override String get failed => '保存失败';
	@override String get discardTitle => '放弃这些修改？';
	@override String get discardMessage => '修改还没有保存。';
	@override String get discard => '放弃';
	@override String get keepEditing => '继续编辑';
	@override String get avatar => '头像';
	@override String get avatarChange => '更换头像';
	@override String get avatarHint => 'JPEG / PNG / WebP，30 MB 以内';
	@override String get avatarWorking => '正在处理图片';
	@override String get avatarChanged => '已更换，保存后生效';
	@override String get avatarPickAgain => '重新选择';
	@override String get avatarUndo => '撤销更换';
	@override String get avatarTooLarge => '图片超过 30 MB';
	@override String get avatarUnreadable => '无法读取这张图片';
	@override String get avatarPrepareFailed => '无法处理这张图片';
	@override String get cropTitle => '裁剪头像';
	@override String get cropZoom => '缩放';
	@override String get cropDone => '完成';
}

// Path: workspaceEdit
class Translations$workspaceEdit$zh_CN extends Translations$workspaceEdit$en_US {
	Translations$workspaceEdit$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '工作环境';
	@override String get pc => '电脑';
	@override String get monitor => '显示器';
	@override String get tool => '软件';
	@override String get scanner => '扫描仪';
	@override String get tablet => '数位板';
	@override String get mouse => '鼠标';
	@override String get printer => '打印机';
	@override String get desktop => '桌面上的物品';
	@override String get music => '作画时听的音乐';
	@override String get desk => '桌子';
	@override String get chair => '椅子';
	@override String get comment => '其他';
}

// Path: settings.theme
class Translations$settings$theme$zh_CN extends Translations$settings$theme$en_US {
	Translations$settings$theme$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '外观';
	@override String get displayMode => '显示模式';
	@override String get tone => '色调';
	@override String get neutral => '中性';
	@override String get cool => '冷色';
	@override String get warm => '暖色';
	@override String get systemNeutralHint => '跟随系统时使用中性色';
	@override String get lightAccent => '浅色主色';
	@override String get darkAccent => '深色主色';
	@override String get systemEditingLight => '当前随系统使用浅色主色';
	@override String get systemEditingDark => '当前随系统使用深色主色';
	@override String get presetPink => '默认粉色';
	@override String get presetBlue => '蔚蓝';
	@override String get presetTeal => '青绿';
	@override String get presetViolet => '紫罗兰';
	@override String get presetAmber => '琥珀';
	@override String get presetOrange => '橙色';
	@override String get custom => '自定义';
	@override String get defaultAccent => '默认粉色';
	@override String get restoreDefault => '恢复默认粉色';
	@override String get editLightAccent => '自定义浅色主色';
	@override String get editDarkAccent => '自定义深色主色';
	@override String get hue => '色相';
	@override String get saturation => '饱和度';
	@override String get value => '明度';
	@override String get hex => 'HEX 颜色';
	@override String get invalidHex => '请输入六位 HEX 颜色';
	@override String get preview => '预览';
	@override String get previewButton => '按钮';
	@override String get rejectedLight => '此颜色与浅色背景过于接近，部分操作可能无法辨认。请选择其他颜色。';
	@override String get rejectedDark => '此颜色与深色背景过于接近，部分操作可能无法辨认。请选择其他颜色。';
	@override String get weakContrast => '此颜色在部分背景上的辨识度较弱。';
	@override String get applyAnyway => '仍然应用';
	@override String get useDefault => '使用默认粉色';
	@override String get saving => '正在保存';
	@override String get saveFailed => '外观保存失败，请重试。';
	@override String get unsaved => '外观更改尚未保存。';
	@override String get system => '跟随系统';
	@override String get light => '浅色';
	@override String get dark => '深色';
	@override String get background => '背景材质';
	@override String get ambientBlur => '环境模糊';
	@override String get mica => '云母';
	@override String get backgroundOff => '关闭';
	@override String get backgroundIntensity => '强度';
	@override String get systemTransparencyReduced => '系统已降低透明度';
}

// Path: settings.language
class Translations$settings$language$zh_CN extends Translations$settings$language$en_US {
	Translations$settings$language$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '语言';
	@override String get systemDefault => '跟随系统';
}

// Path: settings.images
class Translations$settings$images$zh_CN extends Translations$settings$images$en_US {
	Translations$settings$images$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '图片';
	@override String get previewQuality => '预览质量';
	@override String get viewerQuality => '查看质量';
	@override String get medium => '中等';
	@override String get large => '大图';
	@override String get original => '原图';
}

// Path: settings.downloads
class Translations$settings$downloads$zh_CN extends Translations$settings$downloads$en_US {
	Translations$settings$downloads$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '下载';
	@override String get savePath => '保存路径';
	@override String get chooseFolder => '选择文件夹';
	@override String get dialogTitle => '下载保存路径';
	@override String get defaultPath => '默认';
	@override String get customPath => '自定义';
	@override String get systemDownloadsFolder => '系统下载文件夹';
	@override String get noFolderSelected => '未选择文件夹';
	@override String directorySet({required Object path}) => '下载目录已设置：${path}';
	@override String get directoryUnavailable => '下载目录不可用';
	@override String get maxConcurrentDownloads => '最大同时下载数量';
	@override String maxConcurrentDownloadsSubtitle({required Object count}) => '当前最多同时下载 ${count} 个任务，后续任务会排队等待。';
	@override String get tasksTitle => '下载任务';
	@override String get openTasks => '下载任务';
	@override String get openTasksSubtitle => '查看进度、失败项和已保存文件';
	@override String get noTasks => '暂无下载任务';
	@override String get noTasksMessage => '下载的图片会显示在这里。';
	@override String get active => '进行中';
	@override String get saved => '已保存';
	@override String get failed => '失败';
	@override String get downloading => '正在下载';
	@override String get needsAttention => '需要处理';
	@override String get completed => '已完成';
	@override String get queued => '排队中';
	@override String get running => '正在下载';
	@override String get paused => '已暂停';
	@override String get downloaded => '已下载';
	@override String get cancelled => '已取消';
	@override String get savePending => '等待保存';
	@override String get saving => '正在保存';
	@override String get saveFailed => '保存失败';
	@override String get retrySave => '重试保存';
	@override String get cancel => '取消';
	@override String get deleteTask => '删除任务';
	@override String get sync => '同步';
	@override String get retryFailed => '重试所有失败任务';
	@override String get clearCompleted => '清空已完成任务';
	@override String get syncFailed => '下载状态同步失败';
	@override String get actionFailed => '下载操作失败';
	@override String get collapse => '收起';
	@override String get viewAll => '查看全部下载';
	@override String badgeFailures({required Object count}) => '失败的下载：${count}';
	@override String badgeActive({required Object count}) => '进行中的下载：${count}';
	@override String filesProgress({required Object done, required Object total}) => '${done} / ${total} 个文件';
	@override String filesFailed({required Object count}) => '${count} 个失败';
	@override String get files => '文件';
	@override String collectingPosts({required Object count}) => '正在收集文章 · 已读取 ${count} 篇';
	@override String moreItems({required Object count}) => '还有 ${count} 项';
	@override String showAll({required Object count}) => '显示全部 ${count} 个';
	@override String get open => '打开';
	@override String get showInFolder => '在文件夹中显示';
	@override String get openWork => '打开作品';
	@override String filesCount({required Object count}) => '${count} 个文件';
	@override String get deleteItem => '删除记录';
	@override String get expandItem => '显示文件';
	@override String get collapseItem => '收起文件';
}

// Path: settings.proxy
class Translations$settings$proxy$zh_CN extends Translations$settings$proxy$en_US {
	Translations$settings$proxy$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '网络代理';
	@override String get shortTitle => '代理';
	@override String get subtitle => '保存后 Pixiv API 和图片请求会使用所选代理。';
	@override String get open => '设置代理';
	@override String get enabled => '启用代理';
	@override String get enabledStatus => '代理已开启';
	@override String get disabledStatus => '直连';
	@override String get protocol => '代理协议';
	@override String get protocolHttp => 'HTTP';
	@override String get protocolSocks => 'SOCKS';
	@override String get address => 'IP 地址';
	@override String get addressHint => '127.0.0.1';
	@override String get port => '端口号';
	@override String get portHint => '7890';
	@override String get helper => 'IP 和端口分开填写，例如 127.0.0.1 和 7890。';
	@override String get save => '保存';
	@override String get saved => '代理设置已保存';
	@override String get saveFailed => '代理设置保存失败';
	@override String get required => '启用代理前需要填写 IP 和端口。';
	@override String get invalid => '请输入有效的 IP 和端口。';
	@override String get hostRequired => '请输入 IP。';
	@override String get portRequired => '请输入端口。';
	@override String get invalidHost => '请输入有效的 IP 或主机名。';
	@override String get invalidPort => '端口范围为 1-65535。';
	@override String get loadSystem => '获取系统代理';
	@override String get systemLoaded => '已获取系统代理';
	@override String get systemNotFound => '未检测到系统代理';
	@override String get systemUnsupported => '仅桌面端支持获取系统代理';
	@override String get systemLoadFailed => '获取系统代理失败';
	@override String entrySubtitleOn({required Object url}) => '已开启：${url}';
	@override String get entrySubtitleOff => '未开启';
}

// Path: settings.account
class Translations$settings$account$zh_CN extends Translations$settings$account$en_US {
	Translations$settings$account$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '账号';
	@override String get signedOutSubtitle => '登录后显示 Pixiv 账号';
	@override String get notSignedIn => '未登录';
	@override String get showAi => '显示 AI 作品';
	@override String get showAiHelp => '这项设置会同步到你的 pixiv 账号';
	@override String get showAiFailed => '设置修改失败';
}

// Path: ranking.date
class Translations$ranking$date$zh_CN extends Translations$ranking$date$en_US {
	Translations$ranking$date$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get label => '日期';
	@override String get latest => '最新';
	@override String get empty => '这一天没有这个排行';
}

// Path: ranking.types
class Translations$ranking$types$zh_CN extends Translations$ranking$types$en_US {
	Translations$ranking$types$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插画';
	@override String get manga => '漫画';
	@override String get novels => '小说';
}

// Path: ranking.modes
class Translations$ranking$modes$zh_CN extends Translations$ranking$modes$en_US {
	Translations$ranking$modes$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get day => '每日';
	@override String get dayR18 => '每日 R-18';
	@override String get dayMale => '男性每日';
	@override String get dayMaleR18 => '男性每日 R-18';
	@override String get dayFemale => '女性每日';
	@override String get dayFemaleR18 => '女性每日 R-18';
	@override String get dayAi => 'AI 生成';
	@override String get dayR18Ai => 'AI 生成 R-18';
	@override String get week => '每周';
	@override String get weekR18 => '每周 R-18';
	@override String get weekR18G => '每周 R-18G';
	@override String get weekOriginal => '原创每周';
	@override String get weekRookie => '新人每周';
	@override String get month => '每月';
}

// Path: search.filters
class Translations$search$filters$zh_CN extends Translations$search$filters$en_US {
	Translations$search$filters$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '搜索筛选';
	@override String get sort => '排序';
	@override String get target => '目标';
	@override String get date => '日期';
	@override String get bookmarks => '收藏标签';
	@override String get contentType => '作品类型';
	@override String get ratio => '构图';
	@override String get size => '最小尺寸';
	@override String get tool => '工具';
	@override String get toolHint => '例如 Photoshop';
	@override String get previewNote => '热门预览只显示一批最多 30 件收藏最多的作品，作品类型、构图、尺寸和工具筛选不生效。';
	@override String suspended({required Object filters}) => '热门预览不使用，切换回来后恢复：${filters}';
	@override String get listSeparator => '、';
}

// Path: search.type
class Translations$search$type$zh_CN extends Translations$search$type$en_US {
	Translations$search$type$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插画&漫画';
	@override String get novel => '小说';
	@override String get user => '用户';
}

// Path: search.sort
class Translations$search$sort$zh_CN extends Translations$search$sort$en_US {
	Translations$search$sort$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get newest => '最新';
	@override String get oldest => '最旧';
	@override String get popularPreview => '热门预览';
}

// Path: search.target
class Translations$search$target$zh_CN extends Translations$search$target$en_US {
	Translations$search$target$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get tags => '标签';
	@override String get exactTags => '精确标签';
	@override String get titleAndCaption => '标题与说明';
	@override String get text => '正文';
	@override String get keyword => '关键词';
}

// Path: search.contentType
class Translations$search$contentType$zh_CN extends Translations$search$contentType$en_US {
	Translations$search$contentType$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String get illust => '插画';
	@override String get manga => '漫画';
	@override String get ugoira => '动图';
	@override String get illustAndUgoira => '插画与动图';
	@override String get all => '插画、漫画与动图';
}

// Path: search.ratio
class Translations$search$ratio$zh_CN extends Translations$search$ratio$en_US {
	Translations$search$ratio$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String get landscape => '横图';
	@override String get portrait => '竖图';
	@override String get square => '正方形';
}

// Path: search.size
class Translations$search$size$zh_CN extends Translations$search$size$en_US {
	Translations$search$size$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String minWidth({required Object px}) => '宽度 ≥ ${px} px';
	@override String minHeight({required Object px}) => '高度 ≥ ${px} px';
}

// Path: search.date
class Translations$search$date$zh_CN extends Translations$search$date$en_US {
	Translations$search$date$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get any => '任意日期';
	@override String get today => '今天';
	@override String get days7 => '7 天';
	@override String get month1 => '1 个月';
	@override String get months6 => '6 个月';
	@override String get year1 => '1 年';
	@override String get custom => '自定义';
	@override String get limitHint => '一次搜索最多覆盖一年，更长的范围会被截为最后一年。';
	@override String get pickerHelp => '选择日期范围（最多一年）';
	@override String range({required Object start, required Object end}) => '${start} – ${end}';
	@override String get rangeRequired => '请选择开始和结束日期';
}

// Path: search.bookmarks
class Translations$search$bookmarks$zh_CN extends Translations$search$bookmarks$en_US {
	Translations$search$bookmarks$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get any => '不限';
	@override String tagged({required Object count}) => '${count} 收藏标签';
}

// Path: search.direct
class Translations$search$direct$zh_CN extends Translations$search$direct$en_US {
	Translations$search$direct$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String illust({required Object id}) => '打开插画 #${id}';
	@override String user({required Object id}) => '打开用户 #${id}';
	@override String novel({required Object id}) => '打开小说 #${id}';
}

// Path: search.empty
class Translations$search$empty$zh_CN extends Translations$search$empty$en_US {
	Translations$search$empty$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '没有找到插画';
	@override String get novels => '没有找到小说';
	@override String get users => '没有找到用户';
}

// Path: user.tabs
class Translations$user$tabs$zh_CN extends Translations$user$tabs$en_US {
	Translations$user$tabs$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插画';
	@override String get manga => '漫画';
	@override String get novels => '小说';
	@override String get bookmarks => '收藏';
	@override String get following => '关注';
	@override String get profile => '详细信息';
}

// Path: user.related
class Translations$user$related$zh_CN extends Translations$user$related$en_US {
	Translations$user$related$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '相关用户';
	@override String get viewAll => '查看全部';
	@override String get empty => '暂无相关用户';
}

// Path: user.stats
class Translations$user$stats$zh_CN extends Translations$user$stats$en_US {
	Translations$user$stats$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '插画';
	@override String get manga => '漫画';
	@override String get novels => '小说';
	@override String get following => '关注';
}

// Path: user.bookmarks
class Translations$user$bookmarks$zh_CN extends Translations$user$bookmarks$en_US {
	Translations$user$bookmarks$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插画&漫画';
	@override String get novels => '小说';
	@override String get tag => '标签';
	@override String get allTags => '全部';
	@override String get uncategorized => '未分类';
	@override String tagCount({required Object name, required Object count}) => '${name} (${count})';
}

// Path: user.empty
class Translations$user$empty$zh_CN extends Translations$user$empty$en_US {
	Translations$user$empty$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustrations => '暂无插画';
	@override String get manga => '暂无漫画';
	@override String get novels => '暂无小说';
	@override String get bookmarkIllustrations => '暂无公开插画或漫画收藏';
	@override String get bookmarkNovels => '暂无公开小说收藏';
	@override String get following => '暂无关注用户';
	@override String get comment => '暂无简介';
	@override String get profile => '暂无公开详细信息';
}

// Path: user.profile
class Translations$user$profile$zh_CN extends Translations$user$profile$en_US {
	Translations$user$profile$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get comment => '简介';
	@override String get birthday => '生日';
	@override String get region => '地区';
	@override String get job => '职业';
	@override String get webpage => '主页';
	@override String get twitter => 'Twitter';
	@override String get pawoo => 'Pawoo';
	@override String get openLink => '打开链接';
}

// Path: user.meta
class Translations$user$meta$zh_CN extends Translations$user$meta$en_US {
	Translations$user$meta$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String novelChars({required Object count}) => '${count} 字';
	@override String novelPages({required Object count}) => '${count} 页';
}

// Path: user.error
class Translations$user$error$zh_CN extends Translations$user$error$en_US {
	Translations$user$error$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get missingUser => '缺少用户 ID 或用户详情。';
}

// Path: newest.audience
class Translations$newest$audience$zh_CN extends Translations$newest$audience$en_US {
	Translations$newest$audience$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get following => '关注';
	@override String get mypixiv => '好P友';
	@override String get everyone => '所有人';
}

// Path: newest.workType
class Translations$newest$workType$zh_CN extends Translations$newest$workType$en_US {
	Translations$newest$workType$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illustManga => '插画&漫画';
	@override String get illust => '插画';
	@override String get manga => '漫画';
	@override String get novel => '小说';
	@override String get compactArt => '作品';
	@override String get compactIllust => '插画';
	@override String get compactManga => '漫画';
	@override String get compactNovel => '小说';
}

// Path: newest.followScope
class Translations$newest$followScope$zh_CN extends Translations$newest$followScope$en_US {
	Translations$newest$followScope$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '关注范围';
	@override String get all => '全部关注';
	@override String get private => '私密关注';
	@override String get public => '公开关注';
	@override String get compactAll => '全部';
	@override String get compactPrivate => '私密';
	@override String get compactPublic => '公开';
}

// Path: newest.empty
class Translations$newest$empty$zh_CN extends Translations$newest$empty$en_US {
	Translations$newest$empty$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get following => '关注的人还没有新作品';
	@override String get privateFollows => '非公开关注的人还没有新作品';
	@override String get mypixiv => '好P友还没有新作品';
	@override String get everyone => '还没有新作品';
}

// Path: illust.contextMenu
class Translations$illust$contextMenu$zh_CN extends Translations$illust$contextMenu$en_US {
	Translations$illust$contextMenu$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get download => '下载';
	@override String get downloadAll => '下载全部';
	@override String get copyImage => '复制图片';
	@override String get copyLink => '复制作品链接';
	@override String get openOriginal => '在 Pixiv 打开';
}

// Path: illust.imageLabels
class Translations$illust$imageLabels$zh_CN extends Translations$illust$imageLabels$en_US {
	Translations$illust$imageLabels$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get original => '原图';
	@override String get large => '大图';
	@override String get image => '图片';
}

// Path: illust.toast
class Translations$illust$toast$zh_CN extends Translations$illust$toast$en_US {
	Translations$illust$toast$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String downloadAllQueued({required Object count}) => '已加入下载队列：${count} 张图片';
	@override String downloadComplete({required Object name}) => '已保存 ${name}';
	@override String get downloadFailed => '下载失败';
	@override String copying({required Object label}) => '正在复制${label}';
	@override String copied({required Object label}) => '已复制${label}';
	@override String copiedValue({required Object label, required Object value}) => '已复制${label}：${value}';
	@override String copyFailed({required Object label}) => '复制${label}失败';
	@override String get openFailed => '无法在 Pixiv 打开作品';
	@override String get linkCopied => '已复制链接';
	@override String get linkCopyFailed => '无法复制链接';
	@override String get alreadyDownloading => '这一页已在下载队列中';
}

// Path: illust.tooltip
class Translations$illust$tooltip$zh_CN extends Translations$illust$tooltip$en_US {
	Translations$illust$tooltip$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get play => '播放动画';
	@override String get previousImage => '上一张图片';
	@override String get nextImage => '下一张图片';
	@override String get backToDetail => '回到图片详情';
	@override String get removeBookmark => '移除收藏';
	@override String get addBookmark => '添加收藏';
}

// Path: illust.section
class Translations$illust$section$zh_CN extends Translations$illust$section$en_US {
	Translations$illust$section$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get tags => '标签';
	@override String get caption => '说明';
	@override String get details => '详情';
	@override String get creator => '作者';
	@override String get recentWorks => '近期作品';
	@override String get comments => '评论';
	@override String commentsWithCount({required Object count}) => '评论（${count}）';
	@override String get relatedWorks => '相似作品';
}

// Path: illust.metadata
class Translations$illust$metadata$zh_CN extends Translations$illust$metadata$en_US {
	Translations$illust$metadata$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get type => '类型';
	@override late final Translations$illust$metadata$kinds$zh_CN kinds = Translations$illust$metadata$kinds$zh_CN.internal(_root);
	@override String get created => '创建时间';
}

// Path: illust.badge
class Translations$illust$badge$zh_CN extends Translations$illust$badge$en_US {
	Translations$illust$badge$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get aiArtwork => 'AI 作品';
	@override String get original => '原创';
}

// Path: illust.stats
class Translations$illust$stats$zh_CN extends Translations$illust$stats$en_US {
	Translations$illust$stats$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get size => '尺寸';
	@override String get views => '浏览';
	@override String get bookmarks => '收藏';
	@override String get pages => '页数';
}

// Path: illust.tags
class Translations$illust$tags$zh_CN extends Translations$illust$tags$en_US {
	Translations$illust$tags$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get none => '没有标签';
	@override String get tag => '标签';
	@override String showMore({required Object count}) => '展开其余 ${count} 个标签';
	@override String get showLess => '收起标签';
}

// Path: illust.comments
class Translations$illust$comments$zh_CN extends Translations$illust$comments$en_US {
	Translations$illust$comments$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get failed => '评论加载失败';
	@override String get empty => '暂无评论';
	@override String get moreAvailable => '还有更多评论';
	@override String get hasReplies => '有回复';
	@override String get open => '打开评论';
	@override String get write => '写评论';
	@override String get discardDraftTitle => '离开评论？';
	@override String get discardDraftMessage => '尚未发送的评论将会丢失。';
	@override String get continueEditing => '继续编辑';
	@override String get discardDraft => '丢弃草稿';
	@override String get reply => '回复';
	@override String replyingTo({required Object name}) => '正在回复 ${name}';
	@override String get loadReplies => '加载回复';
	@override String get loadMoreReplies => '加载更多回复';
	@override String get repliesFailed => '回复加载失败';
	@override String get sendFailed => '评论发送失败';
	@override String get delete => '删除';
	@override String get deleteConfirm => '删除这条评论？';
	@override String get deleteFailed => '评论删除失败';
	@override String get inputHint => '写下评论';
	@override String replyInputHint({required Object name}) => '回复 ${name}';
	@override String get emoji => '表情';
	@override String get stamp => '贴图';
}

// Path: illust.works
class Translations$illust$works$zh_CN extends Translations$illust$works$en_US {
	Translations$illust$works$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get failed => '作品加载失败';
	@override String get empty => '暂无可显示作品';
}

// Path: illust.related
class Translations$illust$related$zh_CN extends Translations$illust$related$en_US {
	Translations$illust$related$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get failed => '相似作品加载失败';
	@override String get empty => '暂无相似作品';
	@override String get viewMore => '查看更多相似作品';
}

// Path: novel.detail
class Translations$novel$detail$zh_CN extends Translations$novel$detail$en_US {
	Translations$novel$detail$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get images => '图片';
	@override String get series => '系列';
	@override String get content => '正文';
	@override String get startReading => '开始阅读';
	@override String continueReading({required Object percent}) => '继续阅读 · ${percent}%';
	@override String totalChars({required Object count}) => '共 ${count} 字';
	@override String paragraphCount({required Object count}) => '${count} 段';
	@override String segmentCount({required Object count}) => '${count} 页';
}

// Path: novel.reader
class Translations$novel$reader$zh_CN extends Translations$novel$reader$en_US {
	Translations$novel$reader$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '阅读';
	@override String get emptyBody => '正文为空';
	@override String get embeddedImageUnavailable => '图片暂时无法显示';
	@override String get readingProgress => '阅读进度';
	@override String get fontSize => '字号';
	@override String get lineHeight => '行距';
	@override String get lineSpacingCompact => '紧凑';
	@override String get lineSpacingRegular => '标准';
	@override String get lineSpacingRelaxed => '宽松';
	@override String get pageMode => '翻页方式';
	@override String get pageModeScroll => '滚动';
	@override String get pageModePaged => '翻页';
	@override String get volumeKeys => '音量键翻读';
	@override String get volumeKeysHelp => '音量减向后翻读，音量加向前翻读。';
	@override String returnTo({required Object percent}) => '回到 ${percent}%';
	@override String get startAutoScroll => '开始自动滚动';
	@override String get pauseAutoScroll => '暂停自动滚动';
	@override String get autoScrollSpeed => '滚动速度';
	@override String chapterNumber({required Object number}) => '第 ${number} 章';
	@override String pageJump({required Object page}) => '跳至第 ${page} 段';
	@override String get previousChapter => '上一章';
	@override String get nextChapter => '下一章';
	@override String progressValue({required Object percent}) => '${percent}%';
	@override String pageStatus({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%';
	@override String get markerSet => '在这里加书签';
	@override String get markerMenu => '阅读书签';
	@override String markerJump({required Object page}) => '跳到书签（第 ${page} 段）';
	@override String get markerUpdate => '更新到当前位置';
	@override String get markerRemove => '移除书签';
	@override String get markerFailed => '书签操作失败';
	@override String get speedVerySlow => '非常慢';
	@override String get speedSlow => '慢';
	@override String get speedNormal => '适中';
	@override String get speedFast => '快';
	@override String get speedVeryFast => '非常快';
	@override String get more => '更多';
	@override String get openDetail => '小说详情';
	@override String get comments => '评论';
	@override String get copyLink => '复制链接';
	@override String get appearance => '外观';
	@override String get contents => '目录';
	@override String illustrationsCount({required Object count}) => '插图 · ${count}';
	@override String progressStatus({required Object percent, required Object minutes}) => '${percent}% · 本章约剩 ${minutes} 分钟';
	@override String progressBubble({required Object chapter, required Object percent}) => '${chapter} · ${percent}%';
	@override String get illustrations => '插图';
	@override String get closeSidebar => '关闭';
	@override String illustrationAt({required Object number}) => '插图 ${number}';
	@override String get linkedWork => '作品';
	@override String linkedWorkAt({required Object number}) => '关联作品 ${number}';
	@override String get openLinkedWork => '打开作品';
	@override String get openIllustration => '查看图片';
	@override String get theme => '主题';
	@override String get themeApp => '跟随应用';
	@override String get themeWhite => '白色';
	@override String get themePaper => '纸张';
	@override String get themeGreen => '护眼绿';
	@override String get themeNight => '夜间';
	@override String get themeBlack => '纯黑';
	@override String get font => '字体';
	@override String get fontSans => '黑体';
	@override String get fontSerif => '宋体';
	@override String get fontKai => '楷体';
	@override String get margins => '页边距';
	@override String get marginsNarrow => '窄';
	@override String get marginsRegular => '适中';
	@override String get marginsWide => '宽';
	@override String get pageAnimation => '翻页动画';
	@override String get pageAnimationSlide => '滑动';
	@override String get pageAnimationCover => '覆盖';
	@override String get pageAnimationNone => '无';
	@override String get tapZones => '点按区域';
	@override String get tapZonesSides => '两侧翻页';
	@override String get tapZonesForward => '点击向前';
	@override String get indent => '首行缩进';
	@override String get shortcuts => '键盘快捷键';
	@override String get shortcutNextScreen => '下一屏或下一页';
	@override String get shortcutPreviousScreen => '上一屏或上一页';
	@override String get shortcutLines => '滚动三行（分页时翻页）';
	@override String get shortcutChapters => '上一章 / 下一章';
	@override String get shortcutEnds => '文首 / 文末';
	@override String get shortcutContents => '目录';
	@override String get shortcutEscape => '清除选择、关闭面板、隐藏栏、退出';
	@override String get shortcutsHint => '空格 / ← → 翻页 · [ ] 切换章节 · T 目录';
	@override String get theEnd => '完';
	@override String get workUnavailable => '该作品不可用';
	@override String get workHidden => '该作品无法显示';
	@override String workPage({required Object page}) => '第 ${page} 页';
	@override String get seriesNext => '系列的下一篇';
	@override String get seriesNextUnavailable => '暂时无法阅读';
	@override String seriesPrevious({required Object title}) => '上一篇：${title}';
}

// Path: illustDetail.ugoira
class Translations$illustDetail$ugoira$zh_CN extends Translations$illustDetail$ugoira$en_US {
	Translations$illustDetail$ugoira$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get metadata => '正在读取动图信息';
	@override String get frames => '正在下载帧';
	@override String get extracting => '正在解压帧';
	@override String get preparing => '正在准备播放';
	@override String get composing => '正在合成 GIF';
	@override String get saving => '正在保存 GIF';
}

// Path: fanboxPage.shortTitles
class Translations$fanboxPage$shortTitles$zh_CN extends Translations$fanboxPage$shortTitles$en_US {
	Translations$fanboxPage$shortTitles$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get home => '动态';
	@override String get supporting => '赞助';
}

// Path: illust.metadata.kinds
class Translations$illust$metadata$kinds$zh_CN extends Translations$illust$metadata$kinds$en_US {
	Translations$illust$metadata$kinds$zh_CN.internal(TranslationsZhCn root) : this._root = root, super.internal(root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get illust => '插画';
	@override String get manga => '漫画';
	@override String get ugoira => '动图';
}

/// The flat map containing all translations for locale <zh-CN>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZhCn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'downloadEntry.retryFailed' => '重试失败',
			'downloadEntry.clearCompleted' => '清除已完成',
			'downloadEntry.viewAll' => '查看全部',
			'downloadEntry.viewDownloads' => '查看下载',
			'novelText.loadFailed' => '正文加载失败',
			'signOut.title' => '退出 Pixiv 登录？',
			'signOut.message' => '需要重新登录才能浏览。下载记录和设置会保留在这台设备上。',
			'signOut.confirm' => '退出登录',
			'accounts.switchAccount' => '切换账号',
			'accounts.current' => '当前',
			'accounts.switchTo' => ({required Object name}) => '切换到 ${name}',
			'accounts.needsSignIn' => '需要重新登录',
			'accounts.add' => '添加账号',
			'accounts.manage' => '管理账号',
			'accounts.signOutOne' => '退出此账号',
			'accounts.signOutTitle' => ({required Object name}) => '退出 ${name} 的登录？',
			'accounts.signOutMessage' => '此账号会从应用中移除。下载记录和设置会保留在这台设备上。',
			'accounts.switched' => ({required Object name}) => '已切换到 ${name}',
			'accounts.switchFailed' => '无法切换账号',
			'accounts.addTitle' => '添加账号',
			'accounts.addIntro' => '在浏览器中登录另一个 Pixiv 账号，当前账号保持登录。',
			'appSearch.placeholder' => '搜索 Pixiv',
			'appSearch.allHistory' => '全部历史',
			'appSearch.allTrendingTags' => '全部热门标签',
			'appSearch.searchIllust' => ({required Object query}) => '在插画·漫画中搜索“${query}”',
			'appSearch.searchNovel' => ({required Object query}) => '在小说中搜索“${query}”',
			'appSearch.searchUser' => ({required Object query}) => '在用户中搜索“${query}”',
			'appSearch.openGroup' => '直接打开',
			'appSearch.tagGroup' => '标签补全',
			'appSearch.noSuggestions' => '没有建议',
			'appSearch.suggestionsFailed' => '无法加载建议',
			'frost.retry' => '重试',
			'frost.error' => '错误',
			'frost.errorDetails' => '错误详情',
			'frost.copyDetails' => '复制详情',
			'frost.copied' => '已复制',
			'frost.loading' => '正在加载',
			'frost.actionSucceeded' => '操作成功',
			'frost.actionFailed' => '操作失败',
			'frost.loadFailed' => '加载失败',
			'frost.noItems' => '暂无内容',
			'frost.noMoreItems' => '没有更多内容',
			'frost.pullToRefresh' => '下拉刷新',
			'frost.releaseToRefresh' => '松开刷新',
			'frost.refreshing' => '正在刷新',
			'frost.refreshComplete' => '刷新完成',
			'frost.refreshFailed' => '刷新失败',
			'frost.previous' => '上一个',
			'frost.next' => '下一个',
			'frost.back' => '返回',
			'frost.more' => '更多',
			'frost.expandNavigation' => '展开侧栏',
			'frost.collapseNavigation' => '收起侧栏',
			'frost.clearText' => '清除文字',
			'frost.search' => '搜索',
			'frost.noResults' => ({required Object query}) => '未找到“${query}”的结果',
			'frost.clearSearch' => '清除搜索',
			'frost.dismiss' => '关闭',
			'frost.expandText' => '展开',
			'frost.collapseText' => '收起',
			'frost.showAll' => '显示全部',
			'frost.copy' => '复制',
			'frost.clearAll' => '全部清除',
			'frost.showPassword' => '显示密码',
			'frost.hidePassword' => '隐藏密码',
			'frost.chooseDate' => '选择日期',
			'frost.chooseTime' => '选择时间',
			'frost.increment' => '增加',
			'frost.decrement' => '减少',
			'frost.reorderHandle' => '调整顺序',
			'frost.sortAscending' => '升序',
			'frost.sortDescending' => '降序',
			'frost.play' => '播放',
			'frost.pause' => '暂停',
			'frost.loop' => '循环',
			'frost.live' => '直播',
			'frost.mute' => '静音',
			'frost.unmute' => '取消静音',
			'frost.fullscreen' => '全屏',
			'frost.exitFullscreen' => '退出全屏',
			'frost.minimize' => '最小化',
			'frost.maximize' => '最大化',
			'frost.restore' => '还原',
			'frost.close' => '关闭',
			'frost.cancel' => '取消',
			'frost.apply' => '应用',
			'frost.clear' => '清除',
			'frost.choose' => '选择',
			'frost.showInFolder' => '在文件夹中显示',
			'frost.selectedCount' => ({required Object count}) => '已选 ${count} 项',
			'frost.pageOf' => ({required Object page, required Object total}) => '第 ${page} 页，共 ${total} 页',
			'frost.selectAll' => '全选',
			'frost.done' => '完成',
			'frost.itemPosition' => ({required Object position, required Object total}) => '第 ${position} 项，共 ${total} 项',
			'frost.tableDimensions' => ({required Object rows, required Object columns}) => '${rows} 行，${columns} 列',
			'frost.taskQueued' => '等待中',
			'frost.taskRunning' => '下载中',
			'frost.taskPaused' => '已暂停',
			'frost.taskCompleted' => '已完成',
			'frost.taskFailed' => '失败',
			'frost.taskCancelled' => '已取消',
			'frost.remove' => '移除',
			'frost.seek' => '播放位置',
			'frost.showReplies' => ({required Object count}) => '显示 ${count} 条回复',
			'frost.moreMedia' => ({required Object count}) => '还有 ${count} 张图片',
			'frost.navigationCount' => ({required Object count}) => '${count} 项',
			'frost.navigationCountOne' => ({required Object count}) => '${count} 项',
			'frost.navigationProgress' => ({required Object progress}) => '已完成 ${progress}%',
			'frost.listSeparator' => '，',
			'frost.retryAfter' => ({required Object seconds}) => '${seconds} 秒后重试',
			'nativeWindow.minimize' => '最小化',
			'nativeWindow.maximize' => '最大化',
			'nativeWindow.restore' => '还原',
			'nativeWindow.close' => '关闭',
			'nativeWindow.illust' => '插画',
			'nativeWindow.manga' => '漫画',
			'nativeWindow.novel' => '小说',
			'nativeWindow.workFallback' => ({required Object type, required Object id}) => '${type}：${id}',
			'nativeWindow.workTitle' => ({required Object type, required Object id, required Object title}) => '${type}：${id} · ${title}',
			'nativeWindow.relatedTitle' => ({required Object title}) => '相似作品 · ${title}',
			'nativeWindow.user' => '用户',
			'nativeWindow.userFallback' => ({required Object id}) => '用户：${id}',
			'nativeWindow.viewerTitle' => ({required Object title, required Object page, required Object total}) => '${title} · ${page}/${total}',
			'discover.searchHint' => '搜索 Pixiv',
			'discover.history' => '搜索历史',
			'discover.viewAll' => '查看全部',
			'discover.clearHistory' => '清空历史',
			'discover.deleteHistoryItem' => '删除这条搜索记录',
			'discover.emptyHistory' => '搜索记录会显示在这里',
			'app.title' => 'freepiv',
			'navigation.backToFirst' => '回到第一页',
			'navigation.home' => '首页',
			'navigation.search' => '搜索',
			'navigation.newest' => '最新',
			'navigation.ranking' => '排行榜',
			'navigation.me' => '我的',
			'navigation.settings' => '设置',
			'navigation.more' => '更多',
			'navigation.expand' => '展开导航',
			'navigation.collapse' => '收起导航',
			'navigation.downloads' => '下载',
			'navigation.about' => '关于',
			'errors.generic' => '内容加载失败，请重试。',
			'errors.connection' => '请检查网络连接后重试。',
			'errors.session' => '登录已过期，请重新登录。',
			'errors.forbidden' => '你暂无权限查看此内容。',
			'errors.missing' => '此内容已不可用。',
			'common.viewLog' => '查看日志',
			'common.apply' => '应用',
			'common.reset' => '重置',
			'common.discover' => '发现',
			'common.back' => '返回',
			'common.cancel' => '取消',
			'common.retry' => '重试',
			'common.send' => '发送',
			'common.filter' => '筛选',
			'common.type' => '类型',
			'common.id' => 'ID',
			'common.error' => '错误',
			'common.notFound' => '未找到',
			'common.copy' => ({required Object label}) => '复制${label}',
			'common.labelValue' => ({required Object label, required Object value}) => '${label}：${value}',
			'common.errorWithCause' => ({required Object message, required Object cause}) => '${message}：${cause}',
			'common.errorDetails' => '错误详情',
			'common.copyDetails' => '复制详情',
			'common.detailsCopied' => '已复制错误详情',
			'common.refresh' => '刷新',
			'refresh.pullToRefresh' => '下拉刷新',
			'refresh.releaseToRefresh' => '松开刷新',
			'refresh.refreshing' => '正在刷新',
			'refresh.refreshComplete' => '刷新完成',
			'refresh.refreshFailed' => '刷新失败',
			'refresh.pullToLoadMore' => '上拉加载更多',
			'refresh.releaseToLoad' => '松开加载',
			'refresh.loading' => '正在加载',
			'refresh.loadComplete' => '加载完成',
			'refresh.noMoreItems' => '没有更多内容',
			'refresh.loadFailed' => '加载失败',
			'refresh.lastUpdated' => '最后更新 %T',
			'toast.bookmarkFailed' => '收藏失败',
			'toast.followFailed' => '关注失败',
			'login.title' => '登录',
			'login.notSignedIn' => '未登录 Pixiv',
			'login.signedInAs' => ({required Object name}) => '已登录为 ${name}',
			'login.signInToPixiv' => '登录 Pixiv',
			'login.signInAgain' => '重新登录',
			'login.openingBrowser' => '正在打开浏览器',
			'login.apiNotInitialized' => 'Pixiv API 尚未初始化。',
			'login.desktopOnly' => '系统浏览器登录目前仅支持 Linux、macOS 和 Windows。',
			'login.openedInBrowser' => '已在系统浏览器中打开 Pixiv 登录。完成登录后请返回应用。',
			'login.callbackMissingCode' => ({required Object uri}) => 'Pixiv 回调缺少 code：${uri}',
			'login.callbackReceived' => '已收到 Pixiv 回调，正在获取令牌。',
			'login.browserOpenUnsupported' => '当前环境尚未实现系统浏览器打开功能。',
			'login.browserOpenFailed' => ({required Object browser, required Object output}) => '${browser} 打开登录链接失败：${output}',
			'login.proxyHint' => '如果你使用了网路代理请在此设置代理地址再进行登录。',
			'settings.theme.title' => '外观',
			'settings.theme.displayMode' => '显示模式',
			'settings.theme.tone' => '色调',
			'settings.theme.neutral' => '中性',
			'settings.theme.cool' => '冷色',
			'settings.theme.warm' => '暖色',
			'settings.theme.systemNeutralHint' => '跟随系统时使用中性色',
			'settings.theme.lightAccent' => '浅色主色',
			'settings.theme.darkAccent' => '深色主色',
			'settings.theme.systemEditingLight' => '当前随系统使用浅色主色',
			'settings.theme.systemEditingDark' => '当前随系统使用深色主色',
			'settings.theme.presetPink' => '默认粉色',
			'settings.theme.presetBlue' => '蔚蓝',
			'settings.theme.presetTeal' => '青绿',
			'settings.theme.presetViolet' => '紫罗兰',
			'settings.theme.presetAmber' => '琥珀',
			'settings.theme.presetOrange' => '橙色',
			'settings.theme.custom' => '自定义',
			'settings.theme.defaultAccent' => '默认粉色',
			'settings.theme.restoreDefault' => '恢复默认粉色',
			'settings.theme.editLightAccent' => '自定义浅色主色',
			'settings.theme.editDarkAccent' => '自定义深色主色',
			'settings.theme.hue' => '色相',
			'settings.theme.saturation' => '饱和度',
			'settings.theme.value' => '明度',
			'settings.theme.hex' => 'HEX 颜色',
			'settings.theme.invalidHex' => '请输入六位 HEX 颜色',
			'settings.theme.preview' => '预览',
			'settings.theme.previewButton' => '按钮',
			'settings.theme.rejectedLight' => '此颜色与浅色背景过于接近，部分操作可能无法辨认。请选择其他颜色。',
			'settings.theme.rejectedDark' => '此颜色与深色背景过于接近，部分操作可能无法辨认。请选择其他颜色。',
			'settings.theme.weakContrast' => '此颜色在部分背景上的辨识度较弱。',
			'settings.theme.applyAnyway' => '仍然应用',
			'settings.theme.useDefault' => '使用默认粉色',
			'settings.theme.saving' => '正在保存',
			'settings.theme.saveFailed' => '外观保存失败，请重试。',
			'settings.theme.unsaved' => '外观更改尚未保存。',
			'settings.theme.system' => '跟随系统',
			'settings.theme.light' => '浅色',
			'settings.theme.dark' => '深色',
			'settings.theme.background' => '背景材质',
			'settings.theme.ambientBlur' => '环境模糊',
			'settings.theme.mica' => '云母',
			'settings.theme.backgroundOff' => '关闭',
			'settings.theme.backgroundIntensity' => '强度',
			'settings.theme.systemTransparencyReduced' => '系统已降低透明度',
			'settings.language.title' => '语言',
			'settings.language.systemDefault' => '跟随系统',
			'settings.images.title' => '图片',
			'settings.images.previewQuality' => '预览质量',
			'settings.images.viewerQuality' => '查看质量',
			'settings.images.medium' => '中等',
			'settings.images.large' => '大图',
			'settings.images.original' => '原图',
			'settings.downloads.title' => '下载',
			'settings.downloads.savePath' => '保存路径',
			'settings.downloads.chooseFolder' => '选择文件夹',
			'settings.downloads.dialogTitle' => '下载保存路径',
			'settings.downloads.defaultPath' => '默认',
			'settings.downloads.customPath' => '自定义',
			'settings.downloads.systemDownloadsFolder' => '系统下载文件夹',
			'settings.downloads.noFolderSelected' => '未选择文件夹',
			'settings.downloads.directorySet' => ({required Object path}) => '下载目录已设置：${path}',
			'settings.downloads.directoryUnavailable' => '下载目录不可用',
			'settings.downloads.maxConcurrentDownloads' => '最大同时下载数量',
			'settings.downloads.maxConcurrentDownloadsSubtitle' => ({required Object count}) => '当前最多同时下载 ${count} 个任务，后续任务会排队等待。',
			'settings.downloads.tasksTitle' => '下载任务',
			'settings.downloads.openTasks' => '下载任务',
			'settings.downloads.openTasksSubtitle' => '查看进度、失败项和已保存文件',
			'settings.downloads.noTasks' => '暂无下载任务',
			'settings.downloads.noTasksMessage' => '下载的图片会显示在这里。',
			'settings.downloads.active' => '进行中',
			'settings.downloads.saved' => '已保存',
			'settings.downloads.failed' => '失败',
			'settings.downloads.downloading' => '正在下载',
			'settings.downloads.needsAttention' => '需要处理',
			'settings.downloads.completed' => '已完成',
			'settings.downloads.queued' => '排队中',
			'settings.downloads.running' => '正在下载',
			'settings.downloads.paused' => '已暂停',
			'settings.downloads.downloaded' => '已下载',
			'settings.downloads.cancelled' => '已取消',
			'settings.downloads.savePending' => '等待保存',
			'settings.downloads.saving' => '正在保存',
			'settings.downloads.saveFailed' => '保存失败',
			'settings.downloads.retrySave' => '重试保存',
			'settings.downloads.cancel' => '取消',
			'settings.downloads.deleteTask' => '删除任务',
			'settings.downloads.sync' => '同步',
			'settings.downloads.retryFailed' => '重试所有失败任务',
			'settings.downloads.clearCompleted' => '清空已完成任务',
			'settings.downloads.syncFailed' => '下载状态同步失败',
			'settings.downloads.actionFailed' => '下载操作失败',
			'settings.downloads.collapse' => '收起',
			'settings.downloads.viewAll' => '查看全部下载',
			'settings.downloads.badgeFailures' => ({required Object count}) => '失败的下载：${count}',
			'settings.downloads.badgeActive' => ({required Object count}) => '进行中的下载：${count}',
			'settings.downloads.filesProgress' => ({required Object done, required Object total}) => '${done} / ${total} 个文件',
			'settings.downloads.filesFailed' => ({required Object count}) => '${count} 个失败',
			'settings.downloads.files' => '文件',
			'settings.downloads.collectingPosts' => ({required Object count}) => '正在收集文章 · 已读取 ${count} 篇',
			'settings.downloads.moreItems' => ({required Object count}) => '还有 ${count} 项',
			'settings.downloads.showAll' => ({required Object count}) => '显示全部 ${count} 个',
			'settings.downloads.open' => '打开',
			'settings.downloads.showInFolder' => '在文件夹中显示',
			'settings.downloads.openWork' => '打开作品',
			'settings.downloads.filesCount' => ({required Object count}) => '${count} 个文件',
			'settings.downloads.deleteItem' => '删除记录',
			'settings.downloads.expandItem' => '显示文件',
			'settings.downloads.collapseItem' => '收起文件',
			'settings.proxy.title' => '网络代理',
			'settings.proxy.shortTitle' => '代理',
			'settings.proxy.subtitle' => '保存后 Pixiv API 和图片请求会使用所选代理。',
			'settings.proxy.open' => '设置代理',
			'settings.proxy.enabled' => '启用代理',
			'settings.proxy.enabledStatus' => '代理已开启',
			'settings.proxy.disabledStatus' => '直连',
			'settings.proxy.protocol' => '代理协议',
			'settings.proxy.protocolHttp' => 'HTTP',
			'settings.proxy.protocolSocks' => 'SOCKS',
			'settings.proxy.address' => 'IP 地址',
			'settings.proxy.addressHint' => '127.0.0.1',
			'settings.proxy.port' => '端口号',
			'settings.proxy.portHint' => '7890',
			'settings.proxy.helper' => 'IP 和端口分开填写，例如 127.0.0.1 和 7890。',
			'settings.proxy.save' => '保存',
			'settings.proxy.saved' => '代理设置已保存',
			'settings.proxy.saveFailed' => '代理设置保存失败',
			'settings.proxy.required' => '启用代理前需要填写 IP 和端口。',
			'settings.proxy.invalid' => '请输入有效的 IP 和端口。',
			'settings.proxy.hostRequired' => '请输入 IP。',
			'settings.proxy.portRequired' => '请输入端口。',
			'settings.proxy.invalidHost' => '请输入有效的 IP 或主机名。',
			'settings.proxy.invalidPort' => '端口范围为 1-65535。',
			'settings.proxy.loadSystem' => '获取系统代理',
			'settings.proxy.systemLoaded' => '已获取系统代理',
			'settings.proxy.systemNotFound' => '未检测到系统代理',
			'settings.proxy.systemUnsupported' => '仅桌面端支持获取系统代理',
			'settings.proxy.systemLoadFailed' => '获取系统代理失败',
			'settings.proxy.entrySubtitleOn' => ({required Object url}) => '已开启：${url}',
			'settings.proxy.entrySubtitleOff' => '未开启',
			'settings.account.title' => '账号',
			'settings.account.signedOutSubtitle' => '登录后显示 Pixiv 账号',
			'settings.account.notSignedIn' => '未登录',
			'settings.account.showAi' => '显示 AI 作品',
			'settings.account.showAiHelp' => '这项设置会同步到你的 pixiv 账号',
			'settings.account.showAiFailed' => '设置修改失败',
			'me.profile' => '个人主页',
			'me.openProfile' => '打开个人主页',
			'me.following' => '我的关注',
			'me.followers' => '我的粉丝',
			'me.mypixiv' => '好P友',
			'me.emptyFollowing' => '暂无关注用户',
			'me.emptyFollowers' => '暂无粉丝',
			'me.emptyMypixiv' => '还没有好P友',
			'me.about' => '关于',
			'me.settings' => '设置',
			'me.watchlist' => '我的追更',
			'me.history' => '浏览记录',
			'me.editProfile' => '编辑资料',
			'me.workspace' => '工作环境',
			'about.title' => '关于',
			'about.appName' => 'freepiv',
			'about.subtitle' => '一个用于浏览 Pixiv 内容的轻量客户端。这里可以查看当前版本、检查更新并打开项目下载页面。',
			'about.project' => '项目',
			'about.projectPage' => '项目主页',
			'about.releasePage' => '发布页面',
			'about.versionInfo' => '版本信息',
			'about.appVersion' => '应用版本',
			'about.latestVersion' => '最新版本',
			'about.currentVersion' => ({required Object version, required Object buildNumber}) => '当前版本 ${version}+${buildNumber}',
			'about.noCachedUpdate' => '暂无可用更新',
			'about.loading' => '加载中',
			'about.community' => '社区',
			'about.telegram' => 'Telegram',
			'about.discord' => 'Discord',
			'about.checkUpdate' => '检查更新',
			'about.checkingUpdateShort' => '检查中',
			'about.checkingUpdate' => '正在检查更新',
			'about.noUpdate' => '当前已是最新版本',
			'about.updateAvailable' => ({required Object version, required Object buildNumber}) => '发现新版本 ${version}+${buildNumber}',
			'about.checkUpdateFailed' => '检查更新失败',
			'about.downloadPage' => '下载页面',
			'about.downloadAssetUnavailable' => '未找到适合当前平台的下载项，已打开发布页面。',
			'about.openDownloadFailed' => '打开下载页面失败',
			'about.openLinkFailed' => '打开链接失败',
			'about.latestValue' => ({required Object version, required Object buildNumber}) => '最新版本 ${version}+${buildNumber}',
			'about.downloadUpdate' => '下载',
			'about.downloadingUpdate' => ({required Object version, required Object buildNumber}) => '正在下载 ${version}+${buildNumber}',
			'about.reconnectingUpdate' => '连接中断，正在重新连接',
			'about.updateReady' => ({required Object version, required Object buildNumber}) => '${version}+${buildNumber} 已可安装',
			'about.restartToUpdate' => '重启并更新',
			'about.restartingToUpdate' => '正在重启以更新',
			'about.downloadUpdateFailed' => '更新下载失败',
			'about.installUpdateFailed' => '更新安装失败',
			'about.updateUntrusted' => '无法验证更新包，已拒绝更新',
			'about.viewUpdate' => '查看',
			'about.restartWithDownloadsTitle' => '下载尚未完成，仍要重启？',
			'about.restartWithDownloadsMessage' => ({required Object count}) => '未完成的下载：${count} 项。重启会中断它们，之后可在下载页重试。',
			'about.restartAnyway' => '仍要重启',
			'about.installUpdate' => '安装',
			'about.confirmInstall' => '请在系统弹窗中确认安装',
			'about.allowInstalls' => '请在系统设置中允许 freepiv 安装应用，然后再次点击“安装”',
			'about.installWithDownloadsTitle' => '下载尚未完成，仍要安装？',
			'about.installWithDownloadsMessage' => ({required Object count}) => '未完成的下载：${count} 项。安装会关闭应用并中断它们，之后可在下载页重试。',
			'about.installAnyway' => '仍要安装',
			'about.getInstaller' => '获取可自动更新的版本',
			'about.getInstallerHint' => '安装后可在应用内更新，账号、设置和历史记录都会保留。',
			'home.emptyTitle' => '暂无推荐',
			'home.emptyMessage' => '下拉即可重新获取推荐。',
			'home.rankings' => '排行榜',
			'home.seeMore' => '查看更多',
			'home.recommended' => '推荐',
			'home.illustrations' => '插画',
			'home.manga' => '漫画',
			'home.novels' => '小说',
			'home.users' => '用户',
			'ranking.emptyTitle' => '暂无排行榜作品',
			'ranking.emptyMessage' => '下拉即可重新获取排行榜。',
			'ranking.date.label' => '日期',
			'ranking.date.latest' => '最新',
			'ranking.date.empty' => '这一天没有这个排行',
			'ranking.types.illustrations' => '插画',
			'ranking.types.manga' => '漫画',
			'ranking.types.novels' => '小说',
			'ranking.modes.day' => '每日',
			'ranking.modes.dayR18' => '每日 R-18',
			'ranking.modes.dayMale' => '男性每日',
			'ranking.modes.dayMaleR18' => '男性每日 R-18',
			'ranking.modes.dayFemale' => '女性每日',
			'ranking.modes.dayFemaleR18' => '女性每日 R-18',
			'ranking.modes.dayAi' => 'AI 生成',
			'ranking.modes.dayR18Ai' => 'AI 生成 R-18',
			'ranking.modes.week' => '每周',
			'ranking.modes.weekR18' => '每周 R-18',
			'ranking.modes.weekR18G' => '每周 R-18G',
			'ranking.modes.weekOriginal' => '原创每周',
			'ranking.modes.weekRookie' => '新人每周',
			'ranking.modes.month' => '每月',
			'ranking.r18Section' => 'R-18',
			'search.placeholder' => '搜索标签、作品 ID 或用户 ID',
			'search.submit' => '搜索',
			'search.trendingTags' => '热门标签',
			'search.emptyTrendingTitle' => '暂无热门标签',
			'search.emptyTrendingMessage' => '下拉即可重新获取热门标签。',
			'search.noSuggestions' => '没有候选词',
			'search.filters.title' => '搜索筛选',
			'search.filters.sort' => '排序',
			'search.filters.target' => '目标',
			'search.filters.date' => '日期',
			'search.filters.bookmarks' => '收藏标签',
			'search.filters.contentType' => '作品类型',
			'search.filters.ratio' => '构图',
			'search.filters.size' => '最小尺寸',
			'search.filters.tool' => '工具',
			'search.filters.toolHint' => '例如 Photoshop',
			'search.filters.previewNote' => '热门预览只显示一批最多 30 件收藏最多的作品，作品类型、构图、尺寸和工具筛选不生效。',
			'search.filters.suspended' => ({required Object filters}) => '热门预览不使用，切换回来后恢复：${filters}',
			'search.filters.listSeparator' => '、',
			'search.type.illustManga' => '插画&漫画',
			'search.type.novel' => '小说',
			'search.type.user' => '用户',
			'search.sort.newest' => '最新',
			'search.sort.oldest' => '最旧',
			'search.sort.popularPreview' => '热门预览',
			'search.target.tags' => '标签',
			'search.target.exactTags' => '精确标签',
			'search.target.titleAndCaption' => '标题与说明',
			'search.target.text' => '正文',
			'search.target.keyword' => '关键词',
			'search.contentType.any' => '不限',
			'search.contentType.illust' => '插画',
			'search.contentType.manga' => '漫画',
			'search.contentType.ugoira' => '动图',
			'search.contentType.illustAndUgoira' => '插画与动图',
			'search.contentType.all' => '插画、漫画与动图',
			'search.ratio.any' => '不限',
			'search.ratio.landscape' => '横图',
			'search.ratio.portrait' => '竖图',
			'search.ratio.square' => '正方形',
			'search.size.any' => '不限',
			'search.size.minWidth' => ({required Object px}) => '宽度 ≥ ${px} px',
			'search.size.minHeight' => ({required Object px}) => '高度 ≥ ${px} px',
			'search.date.any' => '任意日期',
			'search.date.today' => '今天',
			'search.date.days7' => '7 天',
			'search.date.month1' => '1 个月',
			'search.date.months6' => '6 个月',
			'search.date.year1' => '1 年',
			'search.date.custom' => '自定义',
			'search.date.limitHint' => '一次搜索最多覆盖一年，更长的范围会被截为最后一年。',
			'search.date.pickerHelp' => '选择日期范围（最多一年）',
			'search.date.range' => ({required Object start, required Object end}) => '${start} – ${end}',
			'search.date.rangeRequired' => '请选择开始和结束日期',
			'search.bookmarks.any' => '不限',
			'search.bookmarks.tagged' => ({required Object count}) => '${count} 收藏标签',
			'search.direct.illust' => ({required Object id}) => '打开插画 #${id}',
			'search.direct.user' => ({required Object id}) => '打开用户 #${id}',
			'search.direct.novel' => ({required Object id}) => '打开小说 #${id}',
			'search.empty.illustrations' => '没有找到插画',
			'search.empty.novels' => '没有找到小说',
			'search.empty.users' => '没有找到用户',
			'user.noPublicWorks' => '暂无公开作品',
			'user.tabs.illustrations' => '插画',
			'user.tabs.manga' => '漫画',
			'user.tabs.novels' => '小说',
			'user.tabs.bookmarks' => '收藏',
			'user.tabs.following' => '关注',
			'user.tabs.profile' => '详细信息',
			'user.related.title' => '相关用户',
			'user.related.viewAll' => '查看全部',
			'user.related.empty' => '暂无相关用户',
			'user.stats.illustrations' => '插画',
			'user.stats.manga' => '漫画',
			'user.stats.novels' => '小说',
			'user.stats.following' => '关注',
			'user.bookmarks.illustManga' => '插画&漫画',
			_ => null,
		} ?? switch (path) {
			'user.bookmarks.novels' => '小说',
			'user.bookmarks.tag' => '标签',
			'user.bookmarks.allTags' => '全部',
			'user.bookmarks.uncategorized' => '未分类',
			'user.bookmarks.tagCount' => ({required Object name, required Object count}) => '${name} (${count})',
			'user.empty.illustrations' => '暂无插画',
			'user.empty.manga' => '暂无漫画',
			'user.empty.novels' => '暂无小说',
			'user.empty.bookmarkIllustrations' => '暂无公开插画或漫画收藏',
			'user.empty.bookmarkNovels' => '暂无公开小说收藏',
			'user.empty.following' => '暂无关注用户',
			'user.empty.comment' => '暂无简介',
			'user.empty.profile' => '暂无公开详细信息',
			'user.profile.comment' => '简介',
			'user.profile.birthday' => '生日',
			'user.profile.region' => '地区',
			'user.profile.job' => '职业',
			'user.profile.webpage' => '主页',
			'user.profile.twitter' => 'Twitter',
			'user.profile.pawoo' => 'Pawoo',
			'user.profile.openLink' => '打开链接',
			'user.meta.novelChars' => ({required Object count}) => '${count} 字',
			'user.meta.novelPages' => ({required Object count}) => '${count} 页',
			'user.error.missingUser' => '缺少用户 ID 或用户详情。',
			'newest.audience.following' => '关注',
			'newest.audience.mypixiv' => '好P友',
			'newest.audience.everyone' => '所有人',
			'newest.workType.illustManga' => '插画&漫画',
			'newest.workType.illust' => '插画',
			'newest.workType.manga' => '漫画',
			'newest.workType.novel' => '小说',
			'newest.workType.compactArt' => '作品',
			'newest.workType.compactIllust' => '插画',
			'newest.workType.compactManga' => '漫画',
			'newest.workType.compactNovel' => '小说',
			'newest.followScope.title' => '关注范围',
			'newest.followScope.all' => '全部关注',
			'newest.followScope.private' => '私密关注',
			'newest.followScope.public' => '公开关注',
			'newest.followScope.compactAll' => '全部',
			'newest.followScope.compactPrivate' => '私密',
			'newest.followScope.compactPublic' => '公开',
			'newest.emptyTitle' => '暂无最新作品',
			'newest.compactFilter' => ({required Object workType, required Object scope}) => '${workType} · ${scope}',
			'newest.novelChars' => ({required Object count}) => '${count} 字',
			'newest.novelPages' => ({required Object count}) => '${count} 页',
			'newest.empty.following' => '关注的人还没有新作品',
			'newest.empty.privateFollows' => '非公开关注的人还没有新作品',
			'newest.empty.mypixiv' => '好P友还没有新作品',
			'newest.empty.everyone' => '还没有新作品',
			'illust.pageJump' => '跳转页码',
			'illust.contextMenu.download' => '下载',
			'illust.contextMenu.downloadAll' => '下载全部',
			'illust.contextMenu.copyImage' => '复制图片',
			'illust.contextMenu.copyLink' => '复制作品链接',
			'illust.contextMenu.openOriginal' => '在 Pixiv 打开',
			'illust.imageLabels.original' => '原图',
			'illust.imageLabels.large' => '大图',
			'illust.imageLabels.image' => '图片',
			'illust.toast.downloadAllQueued' => ({required Object count}) => '已加入下载队列：${count} 张图片',
			'illust.toast.downloadComplete' => ({required Object name}) => '已保存 ${name}',
			'illust.toast.downloadFailed' => '下载失败',
			'illust.toast.copying' => ({required Object label}) => '正在复制${label}',
			'illust.toast.copied' => ({required Object label}) => '已复制${label}',
			'illust.toast.copiedValue' => ({required Object label, required Object value}) => '已复制${label}：${value}',
			'illust.toast.copyFailed' => ({required Object label}) => '复制${label}失败',
			'illust.toast.openFailed' => '无法在 Pixiv 打开作品',
			'illust.toast.linkCopied' => '已复制链接',
			'illust.toast.linkCopyFailed' => '无法复制链接',
			'illust.toast.alreadyDownloading' => '这一页已在下载队列中',
			'illust.tooltip.play' => '播放动画',
			'illust.tooltip.previousImage' => '上一张图片',
			'illust.tooltip.nextImage' => '下一张图片',
			'illust.tooltip.backToDetail' => '回到图片详情',
			'illust.tooltip.removeBookmark' => '移除收藏',
			'illust.tooltip.addBookmark' => '添加收藏',
			'illust.section.tags' => '标签',
			'illust.section.caption' => '说明',
			'illust.section.details' => '详情',
			'illust.section.creator' => '作者',
			'illust.section.recentWorks' => '近期作品',
			'illust.section.comments' => '评论',
			'illust.section.commentsWithCount' => ({required Object count}) => '评论（${count}）',
			'illust.section.relatedWorks' => '相似作品',
			'illust.metadata.type' => '类型',
			'illust.metadata.kinds.illust' => '插画',
			'illust.metadata.kinds.manga' => '漫画',
			'illust.metadata.kinds.ugoira' => '动图',
			'illust.metadata.created' => '创建时间',
			'illust.badge.aiArtwork' => 'AI 作品',
			'illust.badge.original' => '原创',
			'illust.stats.size' => '尺寸',
			'illust.stats.views' => '浏览',
			'illust.stats.bookmarks' => '收藏',
			'illust.stats.pages' => '页数',
			'illust.tags.none' => '没有标签',
			'illust.tags.tag' => '标签',
			'illust.tags.showMore' => ({required Object count}) => '展开其余 ${count} 个标签',
			'illust.tags.showLess' => '收起标签',
			'illust.comments.failed' => '评论加载失败',
			'illust.comments.empty' => '暂无评论',
			'illust.comments.moreAvailable' => '还有更多评论',
			'illust.comments.hasReplies' => '有回复',
			'illust.comments.open' => '打开评论',
			'illust.comments.write' => '写评论',
			'illust.comments.discardDraftTitle' => '离开评论？',
			'illust.comments.discardDraftMessage' => '尚未发送的评论将会丢失。',
			'illust.comments.continueEditing' => '继续编辑',
			'illust.comments.discardDraft' => '丢弃草稿',
			'illust.comments.reply' => '回复',
			'illust.comments.replyingTo' => ({required Object name}) => '正在回复 ${name}',
			'illust.comments.loadReplies' => '加载回复',
			'illust.comments.loadMoreReplies' => '加载更多回复',
			'illust.comments.repliesFailed' => '回复加载失败',
			'illust.comments.sendFailed' => '评论发送失败',
			'illust.comments.delete' => '删除',
			'illust.comments.deleteConfirm' => '删除这条评论？',
			'illust.comments.deleteFailed' => '评论删除失败',
			'illust.comments.inputHint' => '写下评论',
			'illust.comments.replyInputHint' => ({required Object name}) => '回复 ${name}',
			'illust.comments.emoji' => '表情',
			'illust.comments.stamp' => '贴图',
			'illust.works.failed' => '作品加载失败',
			'illust.works.empty' => '暂无可显示作品',
			'illust.related.failed' => '相似作品加载失败',
			'illust.related.empty' => '暂无相似作品',
			'illust.related.viewMore' => '查看更多相似作品',
			'novel.detail.images' => '图片',
			'novel.detail.series' => '系列',
			'novel.detail.content' => '正文',
			'novel.detail.startReading' => '开始阅读',
			'novel.detail.continueReading' => ({required Object percent}) => '继续阅读 · ${percent}%',
			'novel.detail.totalChars' => ({required Object count}) => '共 ${count} 字',
			'novel.detail.paragraphCount' => ({required Object count}) => '${count} 段',
			'novel.detail.segmentCount' => ({required Object count}) => '${count} 页',
			'novel.reader.title' => '阅读',
			'novel.reader.emptyBody' => '正文为空',
			'novel.reader.embeddedImageUnavailable' => '图片暂时无法显示',
			'novel.reader.readingProgress' => '阅读进度',
			'novel.reader.fontSize' => '字号',
			'novel.reader.lineHeight' => '行距',
			'novel.reader.lineSpacingCompact' => '紧凑',
			'novel.reader.lineSpacingRegular' => '标准',
			'novel.reader.lineSpacingRelaxed' => '宽松',
			'novel.reader.pageMode' => '翻页方式',
			'novel.reader.pageModeScroll' => '滚动',
			'novel.reader.pageModePaged' => '翻页',
			'novel.reader.volumeKeys' => '音量键翻读',
			'novel.reader.volumeKeysHelp' => '音量减向后翻读，音量加向前翻读。',
			'novel.reader.returnTo' => ({required Object percent}) => '回到 ${percent}%',
			'novel.reader.startAutoScroll' => '开始自动滚动',
			'novel.reader.pauseAutoScroll' => '暂停自动滚动',
			'novel.reader.autoScrollSpeed' => '滚动速度',
			'novel.reader.chapterNumber' => ({required Object number}) => '第 ${number} 章',
			'novel.reader.pageJump' => ({required Object page}) => '跳至第 ${page} 段',
			'novel.reader.previousChapter' => '上一章',
			'novel.reader.nextChapter' => '下一章',
			'novel.reader.progressValue' => ({required Object percent}) => '${percent}%',
			'novel.reader.pageStatus' => ({required Object page, required Object pages, required Object percent}) => '${page} / ${pages} · ${percent}%',
			'novel.reader.markerSet' => '在这里加书签',
			'novel.reader.markerMenu' => '阅读书签',
			'novel.reader.markerJump' => ({required Object page}) => '跳到书签（第 ${page} 段）',
			'novel.reader.markerUpdate' => '更新到当前位置',
			'novel.reader.markerRemove' => '移除书签',
			'novel.reader.markerFailed' => '书签操作失败',
			'novel.reader.speedVerySlow' => '非常慢',
			'novel.reader.speedSlow' => '慢',
			'novel.reader.speedNormal' => '适中',
			'novel.reader.speedFast' => '快',
			'novel.reader.speedVeryFast' => '非常快',
			'novel.reader.more' => '更多',
			'novel.reader.openDetail' => '小说详情',
			'novel.reader.comments' => '评论',
			'novel.reader.copyLink' => '复制链接',
			'novel.reader.appearance' => '外观',
			'novel.reader.contents' => '目录',
			'novel.reader.illustrationsCount' => ({required Object count}) => '插图 · ${count}',
			'novel.reader.progressStatus' => ({required Object percent, required Object minutes}) => '${percent}% · 本章约剩 ${minutes} 分钟',
			'novel.reader.progressBubble' => ({required Object chapter, required Object percent}) => '${chapter} · ${percent}%',
			'novel.reader.illustrations' => '插图',
			'novel.reader.closeSidebar' => '关闭',
			'novel.reader.illustrationAt' => ({required Object number}) => '插图 ${number}',
			'novel.reader.linkedWork' => '作品',
			'novel.reader.linkedWorkAt' => ({required Object number}) => '关联作品 ${number}',
			'novel.reader.openLinkedWork' => '打开作品',
			'novel.reader.openIllustration' => '查看图片',
			'novel.reader.theme' => '主题',
			'novel.reader.themeApp' => '跟随应用',
			'novel.reader.themeWhite' => '白色',
			'novel.reader.themePaper' => '纸张',
			'novel.reader.themeGreen' => '护眼绿',
			'novel.reader.themeNight' => '夜间',
			'novel.reader.themeBlack' => '纯黑',
			'novel.reader.font' => '字体',
			'novel.reader.fontSans' => '黑体',
			'novel.reader.fontSerif' => '宋体',
			'novel.reader.fontKai' => '楷体',
			'novel.reader.margins' => '页边距',
			'novel.reader.marginsNarrow' => '窄',
			'novel.reader.marginsRegular' => '适中',
			'novel.reader.marginsWide' => '宽',
			'novel.reader.pageAnimation' => '翻页动画',
			'novel.reader.pageAnimationSlide' => '滑动',
			'novel.reader.pageAnimationCover' => '覆盖',
			'novel.reader.pageAnimationNone' => '无',
			'novel.reader.tapZones' => '点按区域',
			'novel.reader.tapZonesSides' => '两侧翻页',
			'novel.reader.tapZonesForward' => '点击向前',
			'novel.reader.indent' => '首行缩进',
			'novel.reader.shortcuts' => '键盘快捷键',
			'novel.reader.shortcutNextScreen' => '下一屏或下一页',
			'novel.reader.shortcutPreviousScreen' => '上一屏或上一页',
			'novel.reader.shortcutLines' => '滚动三行（分页时翻页）',
			'novel.reader.shortcutChapters' => '上一章 / 下一章',
			'novel.reader.shortcutEnds' => '文首 / 文末',
			'novel.reader.shortcutContents' => '目录',
			'novel.reader.shortcutEscape' => '清除选择、关闭面板、隐藏栏、退出',
			'novel.reader.shortcutsHint' => '空格 / ← → 翻页 · [ ] 切换章节 · T 目录',
			'novel.reader.theEnd' => '完',
			'novel.reader.workUnavailable' => '该作品不可用',
			'novel.reader.workHidden' => '该作品无法显示',
			'novel.reader.workPage' => ({required Object page}) => '第 ${page} 页',
			'novel.reader.seriesNext' => '系列的下一篇',
			'novel.reader.seriesNextUnavailable' => '暂时无法阅读',
			'novel.reader.seriesPrevious' => ({required Object title}) => '上一篇：${title}',
			'follow.tooltipFollow' => '关注用户',
			'follow.tooltipUnfollow' => '取消关注',
			'follow.followed' => '已关注',
			'follow.follow' => '关注',
			'follow.restrictTitle' => '关注方式',
			'richText.twitterUser' => ({required Object username}) => 'Twitter：${username}',
			'richText.illustId' => ({required Object id}) => '插画 ID：${id}',
			'richText.userId' => ({required Object id}) => '用户 ID：${id}',
			'fanbox.accountConnected' => '已登录',
			'fanbox.updateSession' => '更新 Cookie',
			'fanbox.title' => 'FANBOX',
			'fanbox.home' => '关注动态',
			'fanbox.feedGroup' => '动态',
			'fanbox.supporting' => '赞助动态',
			'fanbox.following' => '关注的创作者',
			'fanbox.recommended' => '发现创作者',
			'fanbox.pixiv' => 'Pixiv 关注',
			'fanbox.plans' => '已赞助方案',
			'fanbox.searchCreators' => '创作者',
			'fanbox.searchTags' => '标签',
			'fanbox.notices' => '通知',
			'fanbox.messages' => '消息',
			'fanbox.bookmarks' => '本地收藏',
			'fanbox.login' => '登录 FANBOX',
			'fanbox.cookieHint' => '粘贴 FANBOXSESSID 的值或 FANBOXSESSID=值',
			'fanbox.importSession' => '导入登录文件',
			'fanbox.openWebsite' => '打开 FANBOX 网站',
			'fanbox.loginHelp' => '在浏览器登录后，从开发者工具 → 应用程序 → Cookies 复制 FANBOXSESSID。FANBOX 与 Pixiv 分别登录。',
			'fanbox.logout' => '退出登录',
			'fanbox.empty' => '暂无内容',
			'fanbox.loadMore' => '加载更多',
			'fanbox.searchHint' => '创作者名称、ID 或标签',
			'fanbox.creatorId' => '通过 ID 打开创作者',
			'fanbox.posts' => '文章',
			'fanbox.creatorPlans' => '创作者方案',
			'fanbox.restricted' => ({required Object fee}) => '赞助达到 ¥${fee}／月可浏览',
			'fanbox.free' => '公开文章',
			'fanbox.readable' => '当前可浏览',
			'fanbox.viewPlans' => '查看赞助方案',
			'fanbox.monthlyFee' => ({required Object fee}) => '¥${fee}／月',
			'fanbox.supportOnWebsite' => '在 FANBOX 查看方案',
			'fanbox.follow' => '关注',
			'fanbox.unfollow' => '取消关注',
			'fanbox.like' => '点赞',
			'fanbox.liked' => '已点赞',
			'fanbox.comments' => '评论',
			'fanbox.reply' => '回复',
			'fanbox.commentHint' => '输入评论',
			'fanbox.deleteComment' => '删除评论',
			'fanbox.deleteConfirm' => '删除这条评论？',
			'fanbox.send' => '发送',
			'fanbox.save' => '收藏文章',
			'fanbox.saved' => '已收藏',
			'fanbox.download' => '下载',
			'fanbox.downloadAll' => '下载全部媒体',
			'fanbox.downloadCreator' => '批量下载创作者文章',
			'fanbox.fanCard' => '粉丝卡',
			'fanbox.previous' => '上一篇',
			'fanbox.next' => '下一篇',
			'fanbox.unknown' => '暂不支持此内容格式，可打开原文查看。',
			'fanbox.openOriginal' => '打开原文',
			'fanbox.openLink' => '打开链接',
			'fanbox.sessionExpired' => 'FANBOX 会话无效或已过期，请重新登录。',
			'fanbox.requestFailed' => '无法加载 FANBOX，请检查网络或重试。',
			'fanbox.accessDenied' => 'FANBOX 拒绝了请求，请检查访问权限或打开网站。',
			'fanbox.environmentBlocked' => 'FANBOX 拒绝了来自当前环境的请求，可能与网络或代理有关。',
			'fanbox.signInAgainRequired' => 'FANBOX 要求在本应用中重新登录后才提供这篇文章，你也可以在 FANBOX 官方页面阅读。这并不代表你没有阅读权限。',
			'fanbox.signInAgain' => '重新登录',
			'fanbox.readOnWebsite' => '在 FANBOX 页面阅读',
			'fanbox.readOnWebsiteHelp' => '这是 FANBOX 官方页面，使用页面自己的登录状态，可能会要求验证此浏览器。',
			'fanbox.postRefused' => '无法打开这篇文章',
			'fanbox.plansUnlocking' => '可解锁本文的方案',
			'fanbox.plansLower' => '不包含本文的方案',
			'fanbox.noPlanUnlocks' => ({required Object fee}) => '目前没有达到 ¥${fee}／月的方案',
			'fanbox.postId' => ({required Object id}) => '文章 ${id}',
			'fanbox.removeSaved' => '取消收藏',
			'fanbox.removeSavedConfirm' => '要从本地收藏中移除这篇文章吗？',
			'fanbox.rateLimited' => '请求过于频繁，请稍后重试。',
			'fanbox.loginFailed' => '无法验证会话，请检查 Cookie 和代理设置。',
			'fanbox.working' => '处理中',
			'fanbox.cancel' => '取消',
			'fanbox.retry' => '重试',
			'fanbox.done' => '完成',
			'fanbox.newNotice' => '未读',
			'fanbox.unknownNotice' => 'FANBOX 动态',
			'fanbox.chooseFolder' => '选择下载文件夹',
			'fanbox.unsupportedUrl' => '无法打开此链接。',
			'fanbox.restrictedInfo' => '文章卡片会保留，正文需要符合金额要求的赞助方案。',
			'fanbox.noPlans' => '暂无可用方案',
			'fanbox.downloadPreparing' => '正在收集有权浏览的文章',
			'fanbox.downloadQueued' => ({required Object count}) => '已加入下载队列：${count} 个文件',
			'fanbox.downloadNothingNew' => '这些文件都已在下载队列中',
			'fanbox.browserLogin' => '浏览器登录',
			'fanbox.manualLogin' => '手动填写 Cookie',
			'fanbox.browserHelp' => '请在官方页面完成登录，验证会话成功后会自动关闭登录窗口。',
			'fanbox.browserCheck' => '我已登录',
			'fanbox.browserCheckFailed' => '验证失败，请选择“我已登录”重试。',
			'fanbox.browserUnavailable' => '无法打开或读取登录页面，请重试或手动填写 Cookie。',
			'fanbox.browserProxyUnsupported' => '登录浏览器无法使用当前代理。请使用支持的 HTTP/SOCKS5 代理、系统代理，或手动填写 Cookie。',
			'fanbox.browserCleanupFailed' => '已退出，但浏览器数据未能清理；下次浏览器登录前会重新清理。',
			'fanbox.browserTimedOut' => '登录已超时，请关闭窗口后重新开始。',
			'fanbox.browserBusy' => '另一个登录窗口尚未关闭，请稍后重试。',
			'fanbox.runtimeTitle' => '安装登录组件',
			'fanbox.runtimeMissing' => '缺少 WebView2 运行时或运行时不可用，请安装后重新检测。',
			'fanbox.runtimeInstall' => '前往微软下载 WebView2',
			'fanbox.runtimeHelp' => '在微软网站选择 Evergreen Runtime；在线安装失败时可使用独立安装包。其他应用功能不受影响。',
			'fanbox.runtimeRecheck' => '重新检测',
			'pixivision.title' => 'pixivision',
			'pixivision.searchHint' => '搜索 pixivision',
			'pixivision.latest' => '最新',
			'pixivision.ranking' => '月榜',
			'pixivision.recommended' => '推荐',
			'pixivision.tags' => '标签',
			'pixivision.allCategories' => '全部分类',
			'pixivision.empty' => '暂无文章',
			'pixivision.requestFailed' => '内容加载失败，请重试。',
			'pixivision.loadMore' => '加载更多',
			'pixivision.openOriginal' => '查看原文',
			'pixivision.openFailed' => '无法打开链接',
			'pixivision.translations' => '其他语言',
			'pixivision.previous' => '上一篇',
			'pixivision.next' => '下一篇',
			'pixivision.unsupported' => '此内容可在原文页面查看。',
			'pixivision.userId' => ({required Object id}) => 'User ID: ${id}',
			'pixivision.userName' => ({required Object name}) => '用户: ${name}',
			'artworkCard.ai' => 'AI',
			'artworkCard.ugoira' => '动图',
			'artworkCard.semantics' => ({required Object title, required Object author}) => '${title}，作者 ${author}',
			'artworkCard.menuHeader' => ({required Object title, required Object author}) => '${title} · ${author}',
			'artworkCard.openAuthor' => '打开作者',
			'illustDetail.downloadGif' => '下载 GIF',
			'illustDetail.copyGif' => '复制 GIF',
			'illustDetail.pause' => '暂停',
			'illustDetail.ugoira.metadata' => '正在读取动图信息',
			'illustDetail.ugoira.frames' => '正在下载帧',
			'illustDetail.ugoira.extracting' => '正在解压帧',
			'illustDetail.ugoira.preparing' => '正在准备播放',
			'illustDetail.ugoira.composing' => '正在合成 GIF',
			'illustDetail.ugoira.saving' => '正在保存 GIF',
			'illustDetail.bookmarkCount' => ({required Object count}) => '收藏 ${count}',
			'illustDetail.copyId' => '复制 ID',
			'illustDetail.views' => ({required Object count}) => '${count} 次浏览',
			'illustDetail.pages' => ({required Object count}) => '${count} 页',
			'illustDetail.copyTag' => '复制标签',
			'illustDetail.allComments' => ({required Object count}) => '查看全部 ${count} 条评论',
			'illustDetail.moreRelated' => '查看更多',
			'illustDetail.missing' => '作品不存在或无权查看',
			'viewer.counter' => ({required Object page, required Object total}) => '${page} / ${total}',
			'viewer.counterLabel' => ({required Object page, required Object total}) => '第 ${page} 页，共 ${total} 页',
			'viewer.loading' => '正在加载原图',
			'userPage.copyLink' => '复制主页链接',
			'userPage.linkCopied' => '已复制链接',
			'userPage.openInBrowser' => '在浏览器中打开',
			'userPage.copyBio' => '复制简介',
			'userPage.bioCopied' => '已复制简介',
			'userPage.copyFailed' => '无法复制',
			'userPage.openFailed' => '无法打开链接',
			'novelDetail.missing' => '小说不存在或无权查看',
			'novelDetail.bookmark' => '收藏',
			'novelDetail.bookmarked' => '已收藏',
			'novelDetail.bookmarks' => ({required Object count}) => '${count} 收藏',
			'novelDetail.related' => '相关小说',
			'novelDetail.noRelated' => '暂无相关小说',
			'novelDetail.authorNovels' => '作者的其他小说',
			'novelDetail.original' => '原创',
			'novelDetail.readingTime' => ({required Object minutes}) => '约 ${minutes} 分钟',
			'novelDetail.readingTimeHours' => ({required Object hours, required Object minutes}) => '约 ${hours} 小时 ${minutes} 分钟',
			'novelDetail.readingTimeWholeHours' => ({required Object hours}) => '约 ${hours} 小时',
			'novelDetail.factPublished' => '发布',
			'novelDetail.chapterCount' => ({required Object count}) => '${count} 章',
			'novelDetail.sectionCount' => ({required Object count}) => '${count} 节',
			'novelDetail.views' => ({required Object count}) => '${count} 浏览',
			'novelDetail.partOf' => ({required Object part, required Object total}) => '第 ${part} 话 / 共 ${total} 话',
			'novelDetail.previousPart' => '上一篇',
			'novelDetail.nextPart' => '下一篇',
			'novelDetail.partsBetween' => '中间的篇目',
			'novelDetail.allParts' => ({required Object count}) => '全部 ${count} 话',
			'novelDetail.seriesFailed' => '无法加载系列',
			'commentsPage.empty' => '还没有评论，来写第一条',
			'searchPage.minWidth' => '最小宽度',
			'searchPage.minHeight' => '最小高度',
			'searchPage.clearFilters' => '清除筛选',
			'searchPage.noUserFilters' => '用户搜索没有筛选条件',
			'downloadsPage.all' => '全部',
			'downloadsPage.unfinished' => '未完成',
			'downloadsPage.nothingUnfinished' => '没有未完成的下载',
			'downloadsPage.nothingDone' => '还没有下载过',
			'downloadsPage.failedGroup' => ({required Object count}) => '${count} 项失败',
			'loginPage.intro' => '在浏览器中登录 Pixiv 账号，然后回到这里',
			'loginPage.signIn' => '在浏览器中登录',
			'loginPage.waiting' => '请在浏览器中完成登录',
			'loginPage.reopen' => '重新打开浏览器',
			'fanboxPage.groupFeed' => '动态',
			'fanboxPage.groupDiscover' => '发现',
			'fanboxPage.groupMine' => '我的',
			'fanboxPage.shortTitles.home' => '动态',
			'fanboxPage.shortTitles.supporting' => '赞助',
			'fanboxPage.searchPlaceholder' => '搜索 FANBOX',
			'fanboxPage.openPost' => ({required Object id}) => '打开文章 ${id}',
			'fanboxPage.openCreator' => ({required Object id}) => '打开创作者 @${id}',
			'fanboxPage.creatorMissing' => '没有这个创作者',
			'fanboxPage.postMissing' => '文章不存在或已删除',
			'fanboxPage.searchCreators' => ({required Object query}) => '搜索创作者“${query}”',
			'fanboxPage.searchTags' => ({required Object query}) => '搜索标签“${query}”',
			'fanboxPage.accountSettings' => 'FANBOX 账号设置',
			'fanboxPage.localOnly' => '本机书签只保存在这台设备上',
			'fanboxPage.creatorPage' => '打开创作者',
			'fanboxPage.noComments' => '还没有评论',
			'fanboxPage.collecting' => '正在收集帖子',
			'discoverPage.noArticles' => '暂时没有文章',
			'privacy.label' => '公开范围',
			'privacy.public' => '公开',
			'privacy.private' => '私密',
			'bookmarkOptions.title' => '收藏选项',
			'bookmarkOptions.tags' => '标签',
			'bookmarkOptions.addTag' => '添加新标签，回车确认',
			'bookmarkOptions.noTags' => '还没有可选的标签',
			'bookmarkOptions.remove' => '移除收藏',
			'bookmarkOptions.save' => '保存',
			'bookmarkOptions.failed' => '收藏保存失败',
			'bookmarkOptions.loadFailed' => '收藏信息加载失败',
			'series.title' => '系列',
			'series.link' => ({required Object title}) => '系列 · ${title}',
			'series.episodes' => ({required Object count}) => '${count} 话',
			'series.concluded' => '已完结',
			'series.ongoing' => '连载中',
			'series.watch' => '追更',
			'series.watching' => '追更中',
			'series.watchFailed' => '追更操作失败',
			'series.startFromFirst' => '从第 1 话开始',
			'series.empty' => '这个系列还没有作品',
			'history.title' => '浏览记录',
			'history.record' => '记录浏览历史',
			'history.limit' => '保存上限',
			'history.illustrations' => '插画·漫画',
			'history.novels' => '小说',
			'history.localOnly' => '只保存在这台设备上',
			'history.empty' => '还没有浏览记录',
			'history.open' => '打开',
			'history.remove' => '从浏览记录中删除',
			'history.clear' => '清空浏览记录',
			'history.clearMessage' => '将清空当前账号在这台设备上的浏览记录，小说的阅读进度会保留。无法撤销。',
			'history.clearConfirm' => '清空',
			'history.lowerLimitTitle' => '调低保存上限？',
			'history.lowerLimitMessage' => ({required Object count}) => '将删除当前账号最旧的 ${count} 条浏览记录，无法撤销。',
			'history.lowerLimitConfirm' => '删除',
			'history.limitScope' => '仅当前账号',
			'history.resetProgress' => '重置阅读进度',
			'history.resetProgressMessage' => '将清除当前账号在这台设备上每部小说的阅读进度，浏览记录会保留。无法撤销。',
			'history.resetProgressConfirm' => '重置',
			'block.title' => '屏蔽',
			'block.localOnly' => '只在这台设备上生效，不影响 pixiv 账号',
			'block.tags' => '标签',
			'block.users' => '用户',
			'block.addTag' => '添加标签',
			'block.tagName' => '标签名',
			'block.tagPlaceholder' => '输入标签原文',
			'block.emptyTags' => '还没有屏蔽的标签',
			'block.emptyUsers' => '还没有屏蔽的用户，可在作者页或作品菜单里添加',
			'block.remove' => ({required Object name}) => '取消屏蔽 ${name}',
			'block.tagExists' => '这个标签已经在屏蔽列表里',
			'block.add' => '添加',
			'block.tagRequired' => '请输入标签',
			'block.blockUser' => '屏蔽此用户',
			'block.unblockUser' => '取消屏蔽此用户',
			'block.blockTag' => '屏蔽此标签',
			'block.confirmTitle' => ({required Object name}) => '屏蔽 ${name}？',
			'block.confirmMessage' => ({required Object name}) => '${name} 的作品不会再出现在这台设备的推荐、动态、排行和搜索结果里。可以随时在设置里取消。',
			'block.confirm' => '屏蔽',
			'block.blocked' => ({required Object name}) => '已屏蔽 ${name}',
			'block.unblocked' => ({required Object name}) => '已取消屏蔽 ${name}',
			'block.undo' => '撤销',
			'watchlist.title' => '我的追更',
			'watchlist.manga' => '漫画',
			'watchlist.novels' => '小说',
			'watchlist.emptyManga' => '还没有追更的漫画',
			'watchlist.emptyNovels' => '还没有追更的小说',
			'watchlist.unavailable' => '此系列暂时无法显示',
			'watchlist.updated' => ({required Object date}) => '${date} 更新',
			'profileEdit.title' => '编辑资料',
			'profileEdit.name' => '昵称',
			'profileEdit.nameRequired' => '请输入昵称',
			'profileEdit.gender' => '性别',
			'profileEdit.genderUnknown' => '未指定',
			'profileEdit.genderMale' => '男',
			'profileEdit.genderFemale' => '女',
			'profileEdit.birthday' => '生日',
			_ => null,
		} ?? switch (path) {
			'profileEdit.notSet' => '未设置',
			'profileEdit.region' => '地区',
			'profileEdit.country' => '国家',
			'profileEdit.job' => '职业',
			'profileEdit.website' => '网站',
			'profileEdit.twitter' => 'Twitter',
			'profileEdit.bio' => '简介',
			'profileEdit.save' => '保存',
			'profileEdit.saved' => '已保存',
			'profileEdit.failed' => '保存失败',
			'profileEdit.discardTitle' => '放弃这些修改？',
			'profileEdit.discardMessage' => '修改还没有保存。',
			'profileEdit.discard' => '放弃',
			'profileEdit.keepEditing' => '继续编辑',
			'profileEdit.avatar' => '头像',
			'profileEdit.avatarChange' => '更换头像',
			'profileEdit.avatarHint' => 'JPEG / PNG / WebP，30 MB 以内',
			'profileEdit.avatarWorking' => '正在处理图片',
			'profileEdit.avatarChanged' => '已更换，保存后生效',
			'profileEdit.avatarPickAgain' => '重新选择',
			'profileEdit.avatarUndo' => '撤销更换',
			'profileEdit.avatarTooLarge' => '图片超过 30 MB',
			'profileEdit.avatarUnreadable' => '无法读取这张图片',
			'profileEdit.avatarPrepareFailed' => '无法处理这张图片',
			'profileEdit.cropTitle' => '裁剪头像',
			'profileEdit.cropZoom' => '缩放',
			'profileEdit.cropDone' => '完成',
			'workspaceEdit.title' => '工作环境',
			'workspaceEdit.pc' => '电脑',
			'workspaceEdit.monitor' => '显示器',
			'workspaceEdit.tool' => '软件',
			'workspaceEdit.scanner' => '扫描仪',
			'workspaceEdit.tablet' => '数位板',
			'workspaceEdit.mouse' => '鼠标',
			'workspaceEdit.printer' => '打印机',
			'workspaceEdit.desktop' => '桌面上的物品',
			'workspaceEdit.music' => '作画时听的音乐',
			'workspaceEdit.desk' => '桌子',
			'workspaceEdit.chair' => '椅子',
			'workspaceEdit.comment' => '其他',
			_ => null,
		};
	}
}
