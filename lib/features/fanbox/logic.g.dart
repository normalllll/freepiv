// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fanboxStore)
final fanboxStoreProvider = FanboxStoreProvider._();

final class FanboxStoreProvider
    extends
        $FunctionalProvider<
          AsyncValue<Box<String>>,
          Box<String>,
          FutureOr<Box<String>>
        >
    with $FutureModifier<Box<String>>, $FutureProvider<Box<String>> {
  FanboxStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxStoreHash();

  @$internal
  @override
  $FutureProviderElement<Box<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Box<String>> create(Ref ref) {
    return fanboxStore(ref);
  }
}

String _$fanboxStoreHash() => r'a844f699d5d618cfa2e7a91cb5fc6b9e894e7c94';

@ProviderFor(FanboxOperation)
final fanboxOperationProvider = FanboxOperationFamily._();

final class FanboxOperationProvider
    extends $AsyncNotifierProvider<FanboxOperation, void> {
  FanboxOperationProvider._({
    required FanboxOperationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fanboxOperationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxOperationHash();

  @override
  String toString() {
    return r'fanboxOperationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FanboxOperation create() => FanboxOperation();

  @override
  bool operator ==(Object other) {
    return other is FanboxOperationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxOperationHash() => r'eb30cc1a002be6aea6a99bcba91198c325c56545';

final class FanboxOperationFamily extends $Family
    with
        $ClassFamilyOverride<
          FanboxOperation,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  FanboxOperationFamily._()
    : super(
        retry: null,
        name: r'fanboxOperationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxOperationProvider call(String scope) =>
      FanboxOperationProvider._(argument: scope, from: this);

  @override
  String toString() => r'fanboxOperationProvider';
}

abstract class _$FanboxOperation extends $AsyncNotifier<void> {
  late final _$args = ref.$arg as String;
  String get scope => _$args;

  FutureOr<void> build(String scope);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The stored FANBOX session and the key that goes with it: the only place
/// either is kept. A key belongs to one session of one account; a new sign-in
/// and signing out drop it.

@ProviderFor(FanboxSession)
final fanboxSessionProvider = FanboxSessionProvider._();

/// The stored FANBOX session and the key that goes with it: the only place
/// either is kept. A key belongs to one session of one account; a new sign-in
/// and signing out drop it.
final class FanboxSessionProvider
    extends $AsyncNotifierProvider<FanboxSession, String?> {
  /// The stored FANBOX session and the key that goes with it: the only place
  /// either is kept. A key belongs to one session of one account; a new sign-in
  /// and signing out drop it.
  FanboxSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxSessionHash();

  @$internal
  @override
  FanboxSession create() => FanboxSession();
}

String _$fanboxSessionHash() => r'dab732b45ca70eb789995bde136ccd14abcf894d';

/// The stored FANBOX session and the key that goes with it: the only place
/// either is kept. A key belongs to one session of one account; a new sign-in
/// and signing out drop it.

abstract class _$FanboxSession extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, String?>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(fanboxApi)
final fanboxApiProvider = FanboxApiProvider._();

final class FanboxApiProvider
    extends
        $FunctionalProvider<
          AsyncValue<FanboxApi>,
          FanboxApi,
          FutureOr<FanboxApi>
        >
    with $FutureModifier<FanboxApi>, $FutureProvider<FanboxApi> {
  FanboxApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxApiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxApiHash();

  @$internal
  @override
  $FutureProviderElement<FanboxApi> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<FanboxApi> create(Ref ref) {
    return fanboxApi(ref);
  }
}

String _$fanboxApiHash() => r'dc30880924c06801737ef172256c2e1dc0b190e5';

@ProviderFor(FanboxBrowseSelection)
final fanboxBrowseSelectionProvider = FanboxBrowseSelectionProvider._();

final class FanboxBrowseSelectionProvider
    extends $NotifierProvider<FanboxBrowseSelection, FanboxLocation> {
  FanboxBrowseSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxBrowseSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxBrowseSelectionHash();

  @$internal
  @override
  FanboxBrowseSelection create() => FanboxBrowseSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FanboxLocation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FanboxLocation>(value),
    );
  }
}

String _$fanboxBrowseSelectionHash() =>
    r'18194c2c8a978ca1495e55a3da3cb013efac98a2';

abstract class _$FanboxBrowseSelection extends $Notifier<FanboxLocation> {
  FanboxLocation build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FanboxLocation, FanboxLocation>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FanboxLocation, FanboxLocation>,
              FanboxLocation,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FanboxBrowse)
final fanboxBrowseProvider = FanboxBrowseFamily._();

final class FanboxBrowseProvider
    extends $AsyncNotifierProvider<FanboxBrowse, FanboxCollection> {
  FanboxBrowseProvider._({
    required FanboxBrowseFamily super.from,
    required FanboxLocation super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxBrowseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxBrowseHash();

  @override
  String toString() {
    return r'fanboxBrowseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FanboxBrowse create() => FanboxBrowse();

  @override
  bool operator ==(Object other) {
    return other is FanboxBrowseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxBrowseHash() => r'd0b8c48730e54fb5a9266f94301d8e9b42282d00';

final class FanboxBrowseFamily extends $Family
    with
        $ClassFamilyOverride<
          FanboxBrowse,
          AsyncValue<FanboxCollection>,
          FanboxCollection,
          FutureOr<FanboxCollection>,
          FanboxLocation
        > {
  FanboxBrowseFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxBrowseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxBrowseProvider call(FanboxLocation location) =>
      FanboxBrowseProvider._(argument: location, from: this);

  @override
  String toString() => r'fanboxBrowseProvider';
}

abstract class _$FanboxBrowse extends $AsyncNotifier<FanboxCollection> {
  late final _$args = ref.$arg as FanboxLocation;
  FanboxLocation get location => _$args;

  FutureOr<FanboxCollection> build(FanboxLocation location);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<FanboxCollection>, FanboxCollection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FanboxCollection>, FanboxCollection>,
              AsyncValue<FanboxCollection>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// A loaded post stays for ten minutes after nothing shows it, like the
/// collections, so a bookmark row scrolled back into view is not fetched again.
/// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
/// for the session's key: until the reader does something about that, another
/// request would only be refused again.

@ProviderFor(fanboxPost)
final fanboxPostProvider = FanboxPostFamily._();

/// A loaded post stays for ten minutes after nothing shows it, like the
/// collections, so a bookmark row scrolled back into view is not fetched again.
/// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
/// for the session's key: until the reader does something about that, another
/// request would only be refused again.

final class FanboxPostProvider
    extends
        $FunctionalProvider<
          AsyncValue<FanboxPost>,
          FanboxPost,
          FutureOr<FanboxPost>
        >
    with $FutureModifier<FanboxPost>, $FutureProvider<FanboxPost> {
  /// A loaded post stays for ten minutes after nothing shows it, like the
  /// collections, so a bookmark row scrolled back into view is not fetched again.
  /// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
  /// for the session's key: until the reader does something about that, another
  /// request would only be refused again.
  FanboxPostProvider._({
    required FanboxPostFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxPostProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxPostHash();

  @override
  String toString() {
    return r'fanboxPostProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<FanboxPost> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<FanboxPost> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxPost(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxPostProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxPostHash() => r'a09b5fb1225c5ee519dfe4818aed67b1abc3751b';

/// A loaded post stays for ten minutes after nothing shows it, like the
/// collections, so a bookmark row scrolled back into view is not fetched again.
/// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
/// for the session's key: until the reader does something about that, another
/// request would only be refused again.

final class FanboxPostFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<FanboxPost>, String> {
  FanboxPostFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxPostProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A loaded post stays for ten minutes after nothing shows it, like the
  /// collections, so a bookmark row scrolled back into view is not fetched again.
  /// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
  /// for the session's key: until the reader does something about that, another
  /// request would only be refused again.

  FanboxPostProvider call(String id) =>
      FanboxPostProvider._(argument: id, from: this);

  @override
  String toString() => r'fanboxPostProvider';
}

@ProviderFor(fanboxCreator)
final fanboxCreatorProvider = FanboxCreatorFamily._();

final class FanboxCreatorProvider
    extends
        $FunctionalProvider<
          AsyncValue<FanboxCreator>,
          FanboxCreator,
          FutureOr<FanboxCreator>
        >
    with $FutureModifier<FanboxCreator>, $FutureProvider<FanboxCreator> {
  FanboxCreatorProvider._({
    required FanboxCreatorFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxCreatorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxCreatorHash();

  @override
  String toString() {
    return r'fanboxCreatorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<FanboxCreator> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<FanboxCreator> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxCreator(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxCreatorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxCreatorHash() => r'7c4ef72daa3f442990525609dc3c2d1125536c7a';

final class FanboxCreatorFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<FanboxCreator>, String> {
  FanboxCreatorFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxCreatorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxCreatorProvider call(String id) =>
      FanboxCreatorProvider._(argument: id, from: this);

  @override
  String toString() => r'fanboxCreatorProvider';
}

@ProviderFor(fanboxPlans)
final fanboxPlansProvider = FanboxPlansFamily._();

final class FanboxPlansProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FanboxPlan>>,
          List<FanboxPlan>,
          FutureOr<List<FanboxPlan>>
        >
    with $FutureModifier<List<FanboxPlan>>, $FutureProvider<List<FanboxPlan>> {
  FanboxPlansProvider._({
    required FanboxPlansFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxPlansProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxPlansHash();

  @override
  String toString() {
    return r'fanboxPlansProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FanboxPlan>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FanboxPlan>> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxPlans(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxPlansProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxPlansHash() => r'c099f93858d5b804095d1235766317282df3490b';

final class FanboxPlansFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FanboxPlan>>, String> {
  FanboxPlansFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxPlansProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxPlansProvider call(String creatorId) =>
      FanboxPlansProvider._(argument: creatorId, from: this);

  @override
  String toString() => r'fanboxPlansProvider';
}

@ProviderFor(fanboxTags)
final fanboxTagsProvider = FanboxTagsFamily._();

final class FanboxTagsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FanboxTag>>,
          List<FanboxTag>,
          FutureOr<List<FanboxTag>>
        >
    with $FutureModifier<List<FanboxTag>>, $FutureProvider<List<FanboxTag>> {
  FanboxTagsProvider._({
    required FanboxTagsFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxTagsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxTagsHash();

  @override
  String toString() {
    return r'fanboxTagsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FanboxTag>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FanboxTag>> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxTags(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxTagsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxTagsHash() => r'1aa9c4831bc763545570dad5050111167f535553';

final class FanboxTagsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FanboxTag>>, String> {
  FanboxTagsFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxTagsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxTagsProvider call(String creatorId) =>
      FanboxTagsProvider._(argument: creatorId, from: this);

  @override
  String toString() => r'fanboxTagsProvider';
}

@ProviderFor(fanboxSupport)
final fanboxSupportProvider = FanboxSupportFamily._();

final class FanboxSupportProvider
    extends
        $FunctionalProvider<
          AsyncValue<FanboxSupport>,
          FanboxSupport,
          FutureOr<FanboxSupport>
        >
    with $FutureModifier<FanboxSupport>, $FutureProvider<FanboxSupport> {
  FanboxSupportProvider._({
    required FanboxSupportFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxSupportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxSupportHash();

  @override
  String toString() {
    return r'fanboxSupportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<FanboxSupport> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<FanboxSupport> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxSupport(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxSupportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxSupportHash() => r'903b077b4e40c5864a004e4cbe35393ba9266206';

final class FanboxSupportFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<FanboxSupport>, String> {
  FanboxSupportFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxSupportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxSupportProvider call(String creatorId) =>
      FanboxSupportProvider._(argument: creatorId, from: this);

  @override
  String toString() => r'fanboxSupportProvider';
}

@ProviderFor(fanboxMedia)
final fanboxMediaProvider = FanboxMediaFamily._();

final class FanboxMediaProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  FanboxMediaProvider._({
    required FanboxMediaFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fanboxMediaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxMediaHash();

  @override
  String toString() {
    return r'fanboxMediaProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as String;
    return fanboxMedia(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FanboxMediaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxMediaHash() => r'4500560c95fadb3c7b00960d4e902aba0d8b003a';

final class FanboxMediaFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, String> {
  FanboxMediaFamily._()
    : super(
        retry: null,
        name: r'fanboxMediaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxMediaProvider call(String url) =>
      FanboxMediaProvider._(argument: url, from: this);

  @override
  String toString() => r'fanboxMediaProvider';
}

@ProviderFor(FanboxComments)
final fanboxCommentsProvider = FanboxCommentsFamily._();

final class FanboxCommentsProvider
    extends $AsyncNotifierProvider<FanboxComments, FanboxCommentPage> {
  FanboxCommentsProvider._({
    required FanboxCommentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: fanboxRetry,
         name: r'fanboxCommentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fanboxCommentsHash();

  @override
  String toString() {
    return r'fanboxCommentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FanboxComments create() => FanboxComments();

  @override
  bool operator ==(Object other) {
    return other is FanboxCommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fanboxCommentsHash() => r'9e30b646c97f98fcd13edc38fda99bbec3943df6';

final class FanboxCommentsFamily extends $Family
    with
        $ClassFamilyOverride<
          FanboxComments,
          AsyncValue<FanboxCommentPage>,
          FanboxCommentPage,
          FutureOr<FanboxCommentPage>,
          String
        > {
  FanboxCommentsFamily._()
    : super(
        retry: fanboxRetry,
        name: r'fanboxCommentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FanboxCommentsProvider call(String postId) =>
      FanboxCommentsProvider._(argument: postId, from: this);

  @override
  String toString() => r'fanboxCommentsProvider';
}

abstract class _$FanboxComments extends $AsyncNotifier<FanboxCommentPage> {
  late final _$args = ref.$arg as String;
  String get postId => _$args;

  FutureOr<FanboxCommentPage> build(String postId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<FanboxCommentPage>, FanboxCommentPage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FanboxCommentPage>, FanboxCommentPage>,
              AsyncValue<FanboxCommentPage>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(FanboxBookmarks)
final fanboxBookmarksProvider = FanboxBookmarksProvider._();

final class FanboxBookmarksProvider
    extends $AsyncNotifierProvider<FanboxBookmarks, List<String>> {
  FanboxBookmarksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxBookmarksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxBookmarksHash();

  @$internal
  @override
  FanboxBookmarks create() => FanboxBookmarks();
}

String _$fanboxBookmarksHash() => r'32f8cc69a8a9dfe42c0dc70c9e94527055a19a61';

abstract class _$FanboxBookmarks extends $AsyncNotifier<List<String>> {
  FutureOr<List<String>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<String>>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<String>>, List<String>>,
              AsyncValue<List<String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The names of the saved posts by post id, kept beside [FanboxBookmarks]. A
/// post saved before names were kept has none until it loads once.

@ProviderFor(FanboxSavedPosts)
final fanboxSavedPostsProvider = FanboxSavedPostsProvider._();

/// The names of the saved posts by post id, kept beside [FanboxBookmarks]. A
/// post saved before names were kept has none until it loads once.
final class FanboxSavedPostsProvider
    extends
        $AsyncNotifierProvider<FanboxSavedPosts, Map<String, FanboxSavedPost>> {
  /// The names of the saved posts by post id, kept beside [FanboxBookmarks]. A
  /// post saved before names were kept has none until it loads once.
  FanboxSavedPostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxSavedPostsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxSavedPostsHash();

  @$internal
  @override
  FanboxSavedPosts create() => FanboxSavedPosts();
}

String _$fanboxSavedPostsHash() => r'aa9f7e41eb71305a1a159598f063bd67fc843086';

/// The names of the saved posts by post id, kept beside [FanboxBookmarks]. A
/// post saved before names were kept has none until it loads once.

abstract class _$FanboxSavedPosts
    extends $AsyncNotifier<Map<String, FanboxSavedPost>> {
  FutureOr<Map<String, FanboxSavedPost>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Map<String, FanboxSavedPost>>,
              Map<String, FanboxSavedPost>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Map<String, FanboxSavedPost>>,
                Map<String, FanboxSavedPost>
              >,
              AsyncValue<Map<String, FanboxSavedPost>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// FANBOX downloads, run by the download manager like every other download.
///
/// Downloading a creator whole first collects their posts page by page,
/// queueing each post's files as soon as the post is read. The state is the
/// creators still being collected, by creator id, with how many posts were
/// read so far.

@ProviderFor(FanboxDownloads)
final fanboxDownloadsProvider = FanboxDownloadsProvider._();

/// FANBOX downloads, run by the download manager like every other download.
///
/// Downloading a creator whole first collects their posts page by page,
/// queueing each post's files as soon as the post is read. The state is the
/// creators still being collected, by creator id, with how many posts were
/// read so far.
final class FanboxDownloadsProvider
    extends $NotifierProvider<FanboxDownloads, Map<String, FanboxCollecting>> {
  /// FANBOX downloads, run by the download manager like every other download.
  ///
  /// Downloading a creator whole first collects their posts page by page,
  /// queueing each post's files as soon as the post is read. The state is the
  /// creators still being collected, by creator id, with how many posts were
  /// read so far.
  FanboxDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fanboxDownloadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fanboxDownloadsHash();

  @$internal
  @override
  FanboxDownloads create() => FanboxDownloads();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, FanboxCollecting> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, FanboxCollecting>>(
        value,
      ),
    );
  }
}

String _$fanboxDownloadsHash() => r'73734b626720641a7b1cc9bcaa80cb1078d61c9d';

/// FANBOX downloads, run by the download manager like every other download.
///
/// Downloading a creator whole first collects their posts page by page,
/// queueing each post's files as soon as the post is read. The state is the
/// creators still being collected, by creator id, with how many posts were
/// read so far.

abstract class _$FanboxDownloads
    extends $Notifier<Map<String, FanboxCollecting>> {
  Map<String, FanboxCollecting> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Map<String, FanboxCollecting>,
              Map<String, FanboxCollecting>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, FanboxCollecting>,
                Map<String, FanboxCollecting>
              >,
              Map<String, FanboxCollecting>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
