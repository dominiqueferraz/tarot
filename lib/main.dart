import 'dart:convert';
import 'dart:io' show FileSystemException;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'artwork.dart';
import 'fool/active_deal.dart';
import 'campaign/campaign_page.dart';
import 'dialogs.dart';
import 'diagnostics/playthrough_export.dart';
import 'diagnostics/playthrough_log.dart';
import 'fool/chapter_painting.dart';
import 'display_card.dart';
import 'fool/arcana_reserve.dart';
import 'fool/campaign_pace.dart';
import 'fool/campaign_progress.dart';
import 'fool/help_progress.dart';
import 'fool/puzzle_definition.dart';
import 'fool/shape_feedback.dart';
import 'game_audio.dart';
import 'home_title.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'licenses_page.dart';
import 'lives.dart';
import 'visuals.dart';

const _languageKey = 'language';
const _paceKey = 'elementCampaignPace';
const _reserveKey = 'elementArcanaReserve';
const _livesKey = 'lives';
const _fastModeKey = 'fastMode';
const _hapticsKey = 'hapticsEnabled';
const _elementSymbolsKey = 'showElementSymbols';
const _debugOptionsEnabled = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  var volumes = silentLevels;
  String? savedLanguage;
  var fastMode = GameMotion.defaultFast;
  var hapticsEnabled = true;
  var showElementSymbols = true;
  String? unlockedPuzzle;
  var savedStars = <String, int>{};
  List<String>? savedHelp;
  List<String>? savedLives;
  List<String>? savedReserve;
  List<String>? savedPace;
  final catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
  final catalog = PuzzleCatalog.parse(catalogSource);
  final activeKey = 'activeDeal.${PuzzleCatalog.assetPath}';
  String? savedDeal;
  try {
    savedDeal = await preferences.getString(activeKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read active deal: ${error.code}');
  }
  const progressKey = 'elementCampaignProgress';
  const helpKey = 'elementCampaignHelp';
  try {
    savedLanguage = await preferences.getString(_languageKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the app language: ${error.code}');
  }
  try {
    final savedProgress = await preferences.getString(progressKey);
    if (savedProgress != null && savedProgress.startsWith('{')) {
      if (jsonDecode(savedProgress) case {
        'unlockedPuzzle': final String progress,
        'stars': final Map<String, dynamic> stars,
      }) {
        unlockedPuzzle = progress;
        savedStars = {
          for (final MapEntry(:key, :value) in stars.entries)
            if (value case int rating when rating >= 1 && rating <= 3)
              key: rating,
        };
      }
    } else {
      unlockedPuzzle = savedProgress;
    }
  } on PlatformException catch (error) {
    debugPrint('Could not read puzzle progress: ${error.code}');
  } on FormatException {
    debugPrint('Could not read puzzle progress: invalid format');
  }
  try {
    savedHelp = await preferences.getStringList(helpKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read help progress: ${error.code}');
  }
  try {
    savedReserve = await preferences.getStringList(_reserveKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the Arcana reserve: ${error.code}');
  }
  try {
    savedPace = await preferences.getStringList(_paceKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read campaign pace: ${error.code}');
  }
  try {
    savedLives = await preferences.getStringList(_livesKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read lives: ${error.code}');
  }
  try {
    fastMode =
        await preferences.getBool(_fastModeKey) ?? GameMotion.defaultFast;
  } on PlatformException catch (error) {
    debugPrint('Could not read Fast Mode: ${error.code}');
  }
  try {
    hapticsEnabled = await preferences.getBool(_hapticsKey) ?? true;
    showElementSymbols = await preferences.getBool(_elementSymbolsKey) ?? true;
  } on PlatformException catch (error) {
    debugPrint('Could not read element symbols: ${error.code}');
  }
  try {
    final saved = await preferences.getStringList('audioVolumes');
    if (saved case [final music, final effects]) {
      volumes = (
        music: (int.tryParse(music) ?? 0).clamp(0, 100),
        effects: (int.tryParse(effects) ?? 0).clamp(0, 100),
      );
    }
  } on PlatformException catch (error) {
    debugPrint('Could not read audio volumes: ${error.code}');
  }
  final artwork = await Artwork.load();
  runApp(
    TarotSquaredApp(
      initialLanguage: savedLanguage,
      playthroughs: PlaythroughLog(
        build: {
          'catalog': PuzzleCatalog.assetPath,
          'catalogSha256': sha256
              .convert(utf8.encode(catalogSource))
              .toString(),
          'version': appBuildName,
          'buildNumber': appBuildNumber,
          'platform': defaultTargetPlatform.name,
        },
      ),
      refillRandom: math.Random(),
      initialVolumes: volumes,
      saveVolumes: (v) => preferences.setStringList('audioVolumes', [
        v.music.toString(),
        v.effects.toString(),
      ]),
      initialHaptics: hapticsEnabled,
      saveHaptics: (enabled) => preferences.setBool(_hapticsKey, enabled),
      initialElementSymbols: showElementSymbols,
      saveElementSymbols: (enabled) =>
          preferences.setBool(_elementSymbolsKey, enabled),
      initialFastMode: fastMode,
      saveFastMode: (enabled) => preferences.setBool(_fastModeKey, enabled),
      saveLanguage: (language) => preferences.setString(_languageKey, language),
      catalog: catalog,
      artwork: artwork,
      unlockedPuzzle: unlockedPuzzle,
      savedStars: savedStars,
      saveProgress: (id, stars) => preferences.setString(
        progressKey,
        jsonEncode({'unlockedPuzzle': id, 'stars': stars}),
      ),
      savedHelp: savedHelp ?? const [],
      saveHelp: (mechanics) => preferences.setStringList(helpKey, mechanics),
      resetProgress: () => preferences.clear(
        allowList: {activeKey, progressKey, helpKey, _reserveKey, _paceKey},
      ),
      history: CampaignPace(
        saved: savedPace,
        save: (state) async {
          try {
            await preferences.setStringList(_paceKey, state);
          } on PlatformException catch (error) {
            debugPrint('Could not save campaign pace: ${error.code}');
          }
        },
      ),
      reserve: ArcanaReserve(
        saved: savedReserve,
        save: (state) => preferences.setStringList(_reserveKey, state),
      ),
      savedDeal: savedDeal,
      saveDeal: (value) => value == null
          ? preferences.remove(activeKey)
          : preferences.setString(activeKey, value),
      savedLives: savedLives,
      saveLives: (state) => preferences.setStringList(_livesKey, state),
    ),
  );
}

class TarotSquaredApp extends StatefulWidget {
  const TarotSquaredApp({
    this.initialLanguage,
    this.initialVolumes = silentLevels,
    this.saveVolumes,
    this.initialFastMode = GameMotion.defaultFast,
    this.saveFastMode,
    this.initialHaptics = true,
    this.saveHaptics,
    this.initialElementSymbols = true,
    this.saveElementSymbols,
    this.saveLanguage,
    this.initialCardEdition = CardEdition.engraved,
    required this.catalog,
    required this.artwork,
    this.unlockedPuzzle,
    this.savedStars = const {},
    this.saveProgress,
    this.savedHelp = const [],
    this.saveHelp,
    this.resetProgress,
    this.reserve,
    this.history,
    this.savedDeal,
    this.saveDeal,
    this.playthroughs,
    this.refillRandom,
    this.savedLives,
    this.saveLives,
    this.lifeClock,
    super.key,
  });

  final String? initialLanguage;
  final AudioLevels initialVolumes;
  final Future<void> Function(AudioLevels)? saveVolumes;
  final bool initialHaptics;
  final Future<void> Function(bool)? saveHaptics;
  final bool initialElementSymbols;
  final Future<void> Function(bool)? saveElementSymbols;
  final bool initialFastMode;
  final Future<void> Function(bool)? saveFastMode;
  final Future<void> Function(String)? saveLanguage;
  final CardEdition initialCardEdition;
  final PuzzleCatalog catalog;
  final Artwork artwork;
  final String? unlockedPuzzle;
  final Map<String, int> savedStars;
  final Future<void> Function(String, Map<String, int>)? saveProgress;
  final List<String> savedHelp;
  final Future<void> Function(List<String>)? saveHelp;
  final Future<void> Function()? resetProgress;
  final CampaignPace? history;
  final ArcanaReserve? reserve;
  final String? savedDeal;
  final PlaythroughLog? playthroughs;
  final Future<void> Function(String?)? saveDeal;
  final math.Random? refillRandom;
  final List<String>? savedLives;
  final Future<void> Function(List<String>)? saveLives;
  final DateTime Function()? lifeClock;

  @override
  State<TarotSquaredApp> createState() => _TarotSquaredAppState();
}

class _TarotSquaredAppState extends State<TarotSquaredApp> {
  Locale? _locale;
  late final _audio = GameAudio(widget.initialVolumes, widget.saveVolumes);
  late bool _hapticsEnabled = widget.initialHaptics;
  Future<void> _pendingHapticsSave = Future.value();
  late bool _showElementSymbols = widget.initialElementSymbols;
  Future<void> _pendingSymbolsSave = Future.value();
  late bool _fastMode = widget.initialFastMode;
  Future<void> _pendingFastModeSave = Future.value();
  final _playLockedLevels = _debugOptionsEnabled ? ValueNotifier(true) : null;
  late final _reserve = widget.reserve ?? ArcanaReserve();
  late String? _pendingDeal = widget.savedDeal;
  late final LifePool _lives;
  late final AppLifecycleListener _lifecycle;
  late final _progress = ValueNotifier(
    CampaignProgress(
      widget.catalog,
      widget.catalog.unlockedIndex(widget.unlockedPuzzle),
      widget.savedStars,
    ),
  );
  late final _helpProgress = HelpProgress(
    catalog: widget.catalog,
    clearedCount: _progress.value.unlockedIndex,
    savedStars: widget.savedStars,
    allowLockedLevels: _debugOptionsEnabled,
    saved: widget.savedHelp,
    save: widget.saveHelp,
  );
  Future<void> _pendingProgressSave = Future.value();

  @override
  void initState() {
    super.initState();
    _lives = LifePool(
      saved: widget.savedLives,
      save: widget.saveLives,
      clock: widget.lifeClock,
    );
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _audio.foreground(
      lifecycle == null || lifecycle == AppLifecycleState.resumed,
    );
    _lifecycle = AppLifecycleListener(
      onPause: () => widget.playthroughs?.background(),
      onResume: () {
        widget.playthroughs?.foreground();
        _lives.refresh();
      },
      onStateChange: (state) =>
          _audio.foreground(state == AppLifecycleState.resumed),
    );
    final initial = widget.initialLanguage;
    if (AppLocalizations.supportedLocales.any(
      (locale) => locale.languageCode == initial,
    )) {
      _locale = Locale(initial!);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _audio.dispose();
    _lives.dispose();
    _progress.dispose();
    _playLockedLevels?.dispose();
    super.dispose();
  }

  Future<void> _selectLanguage(Locale locale) async {
    setState(() => _locale = locale);
    try {
      await widget.saveLanguage?.call(locale.languageCode);
    } on PlatformException catch (error) {
      debugPrint('Could not save the app language: ${error.code}');
    }
  }

  void _setHaptics(bool enabled) {
    if (_hapticsEnabled == enabled) return;
    setState(() => _hapticsEnabled = enabled);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      BoardFeedback.impact(enabled ? BoardImpact.heavy : BoardImpact.medium);
    }
    _pendingHapticsSave = _pendingHapticsSave.then((_) async {
      try {
        await widget.saveHaptics?.call(enabled);
      } on PlatformException catch (error) {
        debugPrint('Could not save haptics: ${error.code}');
      }
    });
  }

  void _setElementSymbols(bool enabled) {
    if (_showElementSymbols == enabled) return;
    setState(() => _showElementSymbols = enabled);
    _pendingSymbolsSave = _pendingSymbolsSave.then((_) async {
      try {
        await widget.saveElementSymbols?.call(enabled);
      } on PlatformException catch (error) {
        debugPrint('Could not save element symbols: ${error.code}');
      }
    });
  }

  void _setFastMode(bool enabled) {
    if (_fastMode == enabled) return;
    setState(() => _fastMode = enabled);
    _pendingFastModeSave = _pendingFastModeSave.then((_) async {
      try {
        await widget.saveFastMode?.call(enabled);
      } on PlatformException catch (error) {
        debugPrint('Could not save Fast Mode: ${error.code}');
      }
    });
  }

  void _recordClear(PuzzleDefinition puzzle, int stars) {
    final updated = _progress.value.record(puzzle, stars);
    if (identical(updated, _progress.value)) return;
    _progress.value = updated;
    _pendingProgressSave = _pendingProgressSave.then((_) async {
      try {
        await widget.saveProgress?.call(updated.checkpoint, updated.stars);
      } on PlatformException catch (error) {
        debugPrint('Could not save puzzle progress: ${error.code}');
      }
    });
  }

  Future<void> _showSettings(BuildContext context) async {
    final chosen = await showDeckDialog<Locale>(
      context: context,
      chapter: ChapterPainting.fool,
      builder: (context) => ChapterTheme(
        chapter: ChapterPainting.fool,
        child: _SettingsDialog(
          audio: _audio,
          onResetLevels: _resetLevels,
          playLockedLevels: _playLockedLevels,
          playthroughs: widget.playthroughs,
        ),
      ),
    );
    _audio.stopPreview();
    if (mounted && chosen != null) await _selectLanguage(chosen);
  }

  void _openCampaign(BuildContext context) {
    final saved = _pendingDeal;
    _pendingDeal = null;
    final resume = saved == null
        ? null
        : ActiveDeal.restore(
            saved,
            widget.catalog,
            _progress.value.unlockedIndex,
            widget.saveDeal,
            savedStars: _progress.value.stars,
            allowLockedLevels: _playLockedLevels?.value ?? false,
            history: widget.history,
            refillRandom: widget.refillRandom,
          );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ValueListenableBuilder<bool>(
          valueListenable:
              _playLockedLevels ?? const AlwaysStoppedAnimation(false),
          builder: (context, allowLockedLevels, _) => CampaignPage(
            resume: resume,
            history: widget.history,
            saveDeal: widget.saveDeal,
            playthroughs: widget.playthroughs,
            refillRandom: widget.refillRandom,
            audio: _audio,
            catalog: widget.catalog,
            artwork: widget.artwork,
            lives: _lives,
            progress: _progress,
            helpProgress: _helpProgress,
            reserve: _reserve,
            onClear: _recordClear,
            allowLockedLevels: allowLockedLevels,
          ),
        ),
      ),
    );
  }

  Future<bool> _resetLevels() async {
    await Future.wait([
      _pendingProgressSave,
      _helpProgress.pendingSave,
      _reserve.pendingSave,
      if (widget.history case final history?) history.pending,
    ]);
    try {
      await widget.playthroughs?.clear();
      await widget.resetProgress?.call();
    } on FileSystemException catch (error) {
      debugPrint('Could not clear playthroughs: ${error.osError?.errorCode}');
      return false;
    } on PlatformException catch (error) {
      debugPrint('Could not reset puzzle progress: ${error.code}');
      return false;
    }
    if (mounted) {
      _pendingDeal = null;
      _helpProgress.reset();
      _reserve.reset();
      widget.history?.reset();
      _lives.reset();
      _progress.value = CampaignProgress(widget.catalog, 0, const {});
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: appSerif,
        fontFamilyFallback: serifFallbacks,
        colorScheme: const ColorScheme.light(
          primary: ink,
          onPrimary: paper,
          secondary: rust,
          surface: paper,
          onSurface: ink,
        ),
        tooltipTheme: TooltipThemeData(
          textStyle: tooltipType.copyWith(color: paper),
          padding: BoardStyle.hintPadding,
          constraints: const BoxConstraints(maxWidth: BoardStyle.hintWidth),
        ),
        scaffoldBackgroundColor: paper,
        splashFactory: InkRipple.splashFactory,
      ),
      builder: (context, child) => _GameViewport(
        child: CardEditionScope(
          edition: widget.initialCardEdition,
          child: GameMotion(
            fast: _fastMode,
            onFastModeChanged: _setFastMode,
            child: SettingsScope(
              open: _showSettings,
              hapticsEnabled: _hapticsEnabled,
              onHapticsChanged: _setHaptics,
              showElementSymbols: _showElementSymbols,
              onElementSymbolsChanged: _setElementSymbols,
              child: child!,
            ),
          ),
        ),
      ),
      home: ChapterTheme(
        chapter: ChapterPainting.fool,
        child: _HomePage(onPlay: _openCampaign),
      ),
    );
  }
}

class _GameViewport extends StatelessWidget {
  const _GameViewport({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final needsPortraitFrame =
        !GameViewport.isLarge(media.size) &&
        media.size.width > media.size.height;
    final height = math.max(640.0, media.size.height);
    final viewport = needsPortraitFrame
        ? media
              .removePadding(removeLeft: true, removeRight: true)
              .removeViewPadding(removeLeft: true, removeRight: true)
              .removeViewInsets(removeLeft: true, removeRight: true)
              .copyWith(
                size: Size(height * 2 / 3, height),
                displayFeatures: const [],
              )
        : media;

    return ColoredBox(
      color: ink,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox.fromSize(
          size: viewport.size,
          child: ClipRect(
            child: MediaQuery(data: viewport, child: child),
          ),
        ),
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.onPlay});

  final void Function(BuildContext) onPlay;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, viewport) {
          final size = viewport.biggest;
          final safe = MediaQuery.paddingOf(context);
          final width = size.width - safe.horizontal;
          final playBottom = math.max(safe.bottom + 8, size.height * .065);
          final playTop = size.height - playBottom - PlayAction.height;
          final titleWidth = math
              .min(width * .85, size.height * .45)
              .clamp(150.0, 510.0);
          final titleHeight = titleWidth / HomeTitle.size.aspectRatio;

          const door = .368;
          const landing = .8;
          const sceneSpan = landing - door;
          const sceneMiddle = (landing + door) / 2;
          final gap = size.height * .04;
          final titleTop = math.max(
            safe.top + math.max(4.0, 62 - titleWidth * HomeTitle.plaqueTop),
            math.min(
              size.height * .115,
              playTop - titleHeight - size.width * 2 * sceneSpan - 2 * gap,
            ),
          );
          final titleBottom = titleTop + titleHeight;
          final opticalLift = gap * .3;
          final center = (titleBottom + playTop) / 2 - opticalLift;
          final availableHeight = (playTop - titleBottom - 2 * gap) / sceneSpan;
          final artHeight = math.max(
            math.min(size.width * 2, availableHeight),
            math.max(
              center / sceneMiddle,
              (size.height - center) / (1 - sceneMiddle),
            ),
          );
          final artTop = center - artHeight * sceneMiddle;
          final ground = artTop + artHeight * landing;
          final foolWidth = math.min(width * .49, size.height * .27);
          const walking = Art.walkingFool;
          final footOffset =
              walking.pivot.dy * foolWidth / walking.rasterSize.width;

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: artTop,
                height: artHeight,
                left: 0,
                right: 0,
                child: IllustratedWorld(
                  landscape: StoryLandscape.titleScreen,
                  fit: artHeight < size.width * 2 ? BoxFit.fill : BoxFit.cover,
                  alignment: Alignment.center,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                left: safe.left + width * .055,
                top: ground - footOffset,
                child: FoolSprite(width: foolWidth, art: walking),
              ),
              Positioned(
                top: titleTop,
                left: safe.left + (width - titleWidth) / 2,
                width: titleWidth,
                child: HomeTitle(title: strings.appTitle),
              ),
              Positioned(
                top: titleTop + titleWidth * HomeTitle.plaqueTop - 50,
                right: safe.right + (width - titleWidth) / 2 - 8,
                child: IconButton(
                  tooltip: strings.settings,
                  onPressed: () => SettingsScope.show(context),
                  icon: const PaintedIcon(TrailArt.settings, size: 29),
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(48),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
              Positioned(
                bottom: playBottom,
                left: safe.left,
                right: safe.right,
                child: Center(
                  child: SizedBox(
                    width: (width * .54).clamp(160.0, 270.0),
                    child: PlayAction(
                      label: strings.play,
                      onPressed: () => onPlay(context),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsDialog extends StatelessWidget {
  final GameAudio audio;
  const _SettingsDialog({
    required this.audio,
    required this.onResetLevels,
    required this.playLockedLevels,
    required this.playthroughs,
  });

  final Future<bool> Function() onResetLevels;
  final ValueNotifier<bool>? playLockedLevels;
  final PlaythroughLog? playthroughs;

  static const languageNames = {
    'en': 'English',
    'pt': 'Português',
    'es': 'Español',
  };

  void _showAbout(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final version = [
      ?appBuildName,
      if (appBuildNumber != null) '($appBuildNumber)',
    ].join(' ');
    showDeckDialog<void>(
      context: context,
      builder: (context) => PaperDialog(
        title: strings.appTitle,
        showDeck: true,
        icon: TrailArt.cards,
        subtitle: version.isEmpty ? null : strings.aboutVersion(version),
        content: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(strings.aboutDescription),
        ),
        actions: [
          DialogAction(
            label: MaterialLocalizations.of(context).viewLicensesButtonLabel,
            onPressed: () => showDeckDialog<void>(
              context: context,
              builder: (context) => LicensesPage(
                applicationName: strings.appTitle,
                applicationVersion: version,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final strings = AppLocalizations.of(context)!;
    var saving = false;
    var failed = false;
    final reset = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => PopScope(
          canPop: !saving,
          child: PaperDialog(
            title: strings.resetLevelsTitle,
            closeEnabled: !saving,
            icon: TrailArt.reset,
            content: StoryReadout(
              padding: const EdgeInsets.all(9),
              child: Text(
                failed ? strings.resetLevelsFailed : strings.resetLevelsWarning,
              ),
            ),
            actions: [
              DialogAction(
                label: MaterialLocalizations.of(context).cancelButtonLabel,
                kind: DialogActionKind.secondary,
                onPressed: saving ? null : () => Navigator.of(context).pop(),
              ),
              DialogAction(
                label: strings.resetLevels,
                kind: DialogActionKind.destructive,
                onPressed: saving
                    ? null
                    : () async {
                        if (saving) return;
                        setState(() => saving = true);
                        final reset = await onResetLevels();
                        if (!context.mounted) return;
                        if (reset) {
                          Navigator.of(context).pop(true);
                        } else {
                          setState(() {
                            saving = false;
                            failed = true;
                          });
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
    if (reset == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final motion = GameMotion.of(context);
    const rowPadding = EdgeInsets.symmetric(horizontal: 10);
    final game = ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        SwitchListTile(
          activeTrackColor: ChapterTheme.of(context).ink,
          activeThumbColor: ricePaper,
          contentPadding: rowPadding,
          title: Text(strings.slowMode, style: controlType(18)),
          subtitle: Text(
            strings.slowModeDescription,
            style: labelType.copyWith(
              color: mutedInk,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
          value: !motion.fast,
          onChanged: (slow) => motion.onFastModeChanged(!slow),
        ),
        if (playLockedLevels case final setting?) ...[
          const Divider(height: 1, color: rule),
          ValueListenableBuilder(
            valueListenable: setting,
            builder: (context, value, child) => SwitchListTile(
              activeTrackColor: ChapterTheme.of(context).ink,
              activeThumbColor: ricePaper,
              contentPadding: rowPadding,
              title: child,
              value: value,
              onChanged: (value) => setting.value = value,
            ),
            child: Text(strings.playLockedLevels, style: controlType(18)),
          ),
        ],
        if (playthroughs case final log?)
          PlaythroughExport(log: log, padding: rowPadding),
        const Divider(height: 1, color: rule),
        ListTile(
          contentPadding: rowPadding,
          title: Text(
            MaterialLocalizations.of(context)
                .aboutListTileTitle(strings.appTitle),
            style: controlType(18),
          ),
          trailing: const PaintedIcon(TrailArt.next, size: 21),
          onTap: () => _showAbout(context),
        ),
        const Divider(height: 1, color: rule),
        ListTile(
          contentPadding: rowPadding,
          title: Text(strings.resetLevels, style: controlType(18, color: rust)),
          trailing: const PaintedIcon(TrailArt.reset, size: 23),
          onTap: () => _confirmReset(context),
        ),
      ],
    );
    final settings = SettingsScope.maybeOf(context)!;
    final display = ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        SwitchListTile(
          activeTrackColor: ChapterTheme.of(context).ink,
          activeThumbColor: ricePaper,
          contentPadding: rowPadding,
          title: Text(strings.showElementSymbols, style: controlType(18)),
          value: settings.showElementSymbols,
          onChanged: settings.onElementSymbolsChanged,
        ),
        const Divider(height: 1, color: rule),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 5),
          child: Text(strings.language, style: headingType(20)),
        ),
        Padding(
          padding: rowPadding,
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: ChapterTheme.of(context).accent),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              children: [
                for (final entry in languageNames.entries) ...[
                  if (entry.key != languageNames.keys.first)
                    const Divider(height: 1, color: rule),
                  ListTile(
                    minTileHeight: 48,
                    contentPadding: rowPadding,
                    title: Text(
                      entry.value,
                      locale: Locale(entry.key),
                      style: controlType(18),
                    ),
                    selected: entry.key == language,
                    selectedColor: ChapterTheme.of(context).ink,
                    selectedTileColor: ChapterTheme.of(context).mist,
                    trailing: entry.key == language
                        ? const PaintedIcon(TrailArt.check, size: 21)
                        : null,
                    onTap: () => Navigator.of(context).pop(Locale(entry.key)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
    final sound = ValueListenableBuilder<AudioLevels>(
      valueListenable: audio,
      builder: (context, levels, _) => LayoutBuilder(
        builder: (context, constraints) {
          final rowHeight = math.max(76.0, (constraints.maxHeight - 2) / 3);
          return ListView(
            primary: false,
            padding: rowPadding,
            children: [
              for (final music in [true, false]) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: rowHeight),
                  child: _VolumeControl(
                    label: music ? strings.musicVolume : strings.effectsVolume,
                    volume: music ? levels.music : levels.effects,
                    onChanged: (n) => audio.setLevels((
                      music: music ? n : audio.value.music,
                      effects: music ? audio.value.effects : n,
                    )),
                    onChangeEnd: () => audio.preview(music: music),
                  ),
                ),
                const Divider(height: 1, color: rule),
              ],
              SwitchListTile(
                minTileHeight: rowHeight,
                activeTrackColor: ChapterTheme.of(context).ink,
                activeThumbColor: ricePaper,
                contentPadding: EdgeInsets.zero,
                title: Text(strings.haptics, style: controlType(18)),
                value: settings.hapticsEnabled,
                onChanged: settings.onHapticsChanged,
              ),
            ],
          );
        },
      ),
    );
    return DefaultTabController(
      length: 3,
      child: PaperDialog(
        title: strings.settings,
        showDeck: true,
        icon: TrailArt.settings,
        pinHeader: true,
        scrollContent: false,
        headerExtra: DecoratedBox(
          decoration: BoxDecoration(
            color: ChapterTheme.of(context).mist,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: ChapterTheme.of(context).accent),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: TabBar(
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              labelColor: ricePaper,
              unselectedLabelColor: ink,
              labelStyle: buttonType(context, 17),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: ChapterTheme.of(context).ink,
                borderRadius: BorderRadius.circular(6),
              ),
              tabs: [
                Tab(text: strings.settingsGame, height: 44),
                Tab(text: strings.settingsDisplay, height: 44),
                Tab(text: strings.settingsSound, height: 44),
              ],
            ),
          ),
        ),
        content: _SettingsTabs([game, display, sound]),
      ),
    );
  }
}

class _SettingsTabs extends StatefulWidget {
  const _SettingsTabs(this.tabs);

  final List<Widget> tabs;

  @override
  State<_SettingsTabs> createState() => _SettingsTabsState();
}

class _SettingsTabsState extends State<_SettingsTabs> {
  final heights = [186.0, 240.0, 230.0];

  @override
  Widget build(BuildContext context) {
    final animation = DefaultTabController.of(context).animation!;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final index = animation.value;
        final height = lerpDouble(
          heights[index.floor()],
          heights[index.ceil()],
          index.remainder(1),
        )!;
        return SizedBox(height: height, child: child);
      },
      child: TabBarView(
        children: [
          for (final (index, tab) in widget.tabs.indexed)
            NotificationListener<ScrollMetricsNotification>(
              onNotification: (notification) {
                final metrics = notification.metrics;
                final height = metrics.extentTotal;
                if (animation.value == index &&
                    notification.depth == 0 &&
                    metrics.axis == Axis.vertical &&
                    height.isFinite &&
                    metrics.maxScrollExtent > 0 &&
                    (height - heights[index]).abs() > .1) {
                  setState(() => heights[index] = height);
                }
                return false;
              },
              child: tab,
            ),
        ],
      ),
    );
  }
}

class _VolumeControl extends StatelessWidget {
  const _VolumeControl({
    required this.label,
    required this.volume,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final int volume;
  final ValueChanged<int> onChanged;
  final VoidCallback onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final percentage = '$volume%';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(
            children: [
              Expanded(child: Text(label, style: controlType(18))),
              Text(percentage, style: boardValueType(15)),
            ],
          ),
        ),
        Semantics(
          label: label,
          child: SizedBox(
            height: 48,
            child: Slider(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              value: volume.toDouble(),
              max: 100,
              divisions: 20,
              activeColor: ChapterTheme.of(context).ink,
              semanticFormatterCallback: (value) => '${value.round()}%',
              onChanged: (value) => onChanged(value.round()),
              onChangeEnd: (_) => onChangeEnd(),
            ),
          ),
        ),
      ],
    );
  }
}
