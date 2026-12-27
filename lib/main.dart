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

part 'settings_dialog.dart';
part 'app_startup.dart';

const _languageKey = 'language';
const _paceKey = 'elementCampaignPace';
const _reserveKey = 'elementArcanaReserve';
const _livesKey = 'lives';
const _fastModeKey = 'fastMode';
const _hapticsKey = 'hapticsEnabled';
const _elementSymbolsKey = 'showElementSymbols';
const _debugOptionsEnabled = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');

Future<void> main() => _startApp();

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
