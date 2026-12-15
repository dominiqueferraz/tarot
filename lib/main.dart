import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'artwork.dart';
import 'campaign/campaign_page.dart';
import 'card_edition_page.dart';
import 'dialogs.dart';
import 'fool/chapter_painting.dart';
import 'display_card.dart';
import 'fool/arcana_reserve.dart';
import 'fool/help_progress.dart';
import 'fool/puzzle_definition.dart';
import 'game_audio.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'licenses_page.dart';
import 'lives.dart';
import 'visuals.dart';

const _languageKey = 'language';
const _progressKey = 'unlockedPuzzle25';
const _legacyProgressKey = 'unlockedPuzzle';
const _oldFarBankClearKey = 'clearedOptionalPuzzles';
const _helpProgressKey = 'revealedHelpMechanics';
const _reserveKey = 'elementArcanaReserve';
const _livesKey = 'lives';
const _fastModeKey = 'fastMode';
const _deckTraditionKey = 'deckTradition';
const _cardEditionKey = 'cardEdition';
const _debugOptionsEnabled = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  var volumes = silentLevels;
  String? savedLanguage;
  CardEdition? savedEdition;
  var savedTradition = DeckTradition.marseille;
  var fastMode = GameMotion.defaultFast;
  String? unlockedPuzzle;
  var savedStars = <String, int>{};
  List<String>? savedHelp;
  List<String>? savedLives;
  List<String>? savedReserve;
  final catalog = PuzzleCatalog.parse(
    await rootBundle.loadString(PuzzleCatalog.assetPath),
  );
  final redesigned = catalog.puzzles.first.elements != null;
  final progressKey = redesigned ? 'elementCampaignProgress' : _progressKey;
  final helpKey = redesigned ? 'elementCampaignHelp' : _helpProgressKey;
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
    final oldClears = await preferences.getStringList(_oldFarBankClearKey);
    if (!redesigned && unlockedPuzzle == null) {
      unlockedPuzzle = migrateFoolProgress(
        await preferences.getString(_legacyProgressKey),
        optionalClears: oldClears ?? const [],
      );
      if (unlockedPuzzle case final progress?) {
        await preferences.setString(_progressKey, progress);
      }
    }
    if (!redesigned && oldClears != null && unlockedPuzzle != null) {
      await preferences.remove(_oldFarBankClearKey);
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
    if (redesigned) savedReserve = await preferences.getStringList(_reserveKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the Arcana reserve: ${error.code}');
  }
  try {
    savedLives = await preferences.getStringList(_livesKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read lives: ${error.code}');
  }
  try {
    final savedId = await preferences.getString(_cardEditionKey);
    savedEdition = CardEdition.fromId(savedId);
    if (savedEdition != null && savedEdition.id != savedId) {
      await preferences.setString(_cardEditionKey, savedEdition.id);
    }
  } on PlatformException catch (error) {
    debugPrint('Could not read the card theme: ${error.code}');
  }
  try {
    final id = await preferences.getString(_deckTraditionKey);
    savedTradition =
        DeckTradition.values
            .where((tradition) => tradition.name == id)
            .firstOrNull ??
        DeckTradition.marseille;
  } on PlatformException catch (error) {
    debugPrint('Could not read deck type: ${error.code}');
  }
  try {
    fastMode =
        await preferences.getBool(_fastModeKey) ?? GameMotion.defaultFast;
  } on PlatformException catch (error) {
    debugPrint('Could not read Fast Mode: ${error.code}');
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
      initialVolumes: volumes,
      saveVolumes: (v) => preferences.setStringList('audioVolumes', [
        v.music.toString(),
        v.effects.toString(),
      ]),
      initialFastMode: fastMode,
      saveFastMode: (enabled) => preferences.setBool(_fastModeKey, enabled),
      initialDeckTradition: savedTradition,
      saveDeckTradition: (tradition) =>
          preferences.setString(_deckTraditionKey, tradition.name),
      initialCardEdition: savedEdition,
      saveCardEdition: (edition) =>
          preferences.setString(_cardEditionKey, edition.id),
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
        allowList: {
          progressKey,
          if (!redesigned) _legacyProgressKey,
          if (!redesigned) _oldFarBankClearKey,
          helpKey,
          if (redesigned) _reserveKey,
        },
      ),
      reserve: ArcanaReserve(
        saved: savedReserve,
        save: (state) => preferences.setStringList(_reserveKey, state),
      ),
      savedLives: savedLives,
      saveLives: (state) => preferences.setStringList(_livesKey, state),
    ),
  );
}

String? migrateFoolProgress(
  String? previous, {
  List<String> optionalClears = const [],
}) {
  if (previous == null) return null;
  if (previous == 'cleared:014' && optionalClears.contains('015')) {
    return '025';
  }
  const prefix = 'cleared:';
  final cleared = previous.startsWith(prefix);
  final oldId = cleared ? previous.substring(prefix.length) : previous;
  final oldLevel = int.tryParse(oldId);
  final nextId = switch (oldLevel) {
    int level when level >= 12 && level <= 17 => (level + 5).toString().padLeft(
      3,
      '0',
    ),
    18 => '024',
    19 => '025',
    11 when cleared => '016',
    _ => oldId,
  };
  return cleared ? '$prefix$nextId' : nextId;
}

class TarotSquaredApp extends StatefulWidget {
  const TarotSquaredApp({
    this.initialLanguage,
    this.initialVolumes = silentLevels,
    this.saveVolumes,
    this.initialFastMode = GameMotion.defaultFast,
    this.saveFastMode,
    this.saveLanguage,
    this.initialDeckTradition = DeckTradition.marseille,
    this.saveDeckTradition,
    this.initialCardEdition,
    this.saveCardEdition,
    required this.catalog,
    required this.artwork,
    this.unlockedPuzzle,
    this.savedStars = const {},
    this.saveProgress,
    this.savedHelp = const [],
    this.saveHelp,
    this.resetProgress,
    this.reserve,
    this.savedLives,
    this.saveLives,
    this.lifeClock,
    super.key,
  });

  final String? initialLanguage;
  final AudioLevels initialVolumes;
  final Future<void> Function(AudioLevels)? saveVolumes;
  final bool initialFastMode;
  final Future<void> Function(bool)? saveFastMode;
  final Future<void> Function(String)? saveLanguage;
  final DeckTradition initialDeckTradition;
  final Future<void> Function(DeckTradition)? saveDeckTradition;
  final CardEdition? initialCardEdition;
  final Future<void> Function(CardEdition)? saveCardEdition;
  final PuzzleCatalog catalog;
  final Artwork artwork;
  final String? unlockedPuzzle;
  final Map<String, int> savedStars;
  final Future<void> Function(String, Map<String, int>)? saveProgress;
  final List<String> savedHelp;
  final Future<void> Function(List<String>)? saveHelp;
  final Future<void> Function()? resetProgress;
  final ArcanaReserve? reserve;
  final List<String>? savedLives;
  final Future<void> Function(List<String>)? saveLives;
  final DateTime Function()? lifeClock;

  @override
  State<TarotSquaredApp> createState() => _TarotSquaredAppState();
}

class _TarotSquaredAppState extends State<TarotSquaredApp> {
  Locale? _locale;
  late final _audio = GameAudio(widget.initialVolumes, widget.saveVolumes);
  late bool _fastMode = widget.initialFastMode;
  Future<void> _pendingFastModeSave = Future.value();
  final _playLockedLevels = _debugOptionsEnabled ? ValueNotifier(true) : null;
  late DeckTradition _tradition = widget.initialDeckTradition;
  Future<void> _pendingTraditionSave = Future.value();
  late CardEdition? _cardEdition = widget.initialCardEdition;
  late final _reserve = widget.reserve ?? ArcanaReserve();
  late final LifePool _lives;
  late final AppLifecycleListener _lifecycle;
  late final _progress = ValueNotifier<CampaignProgress>((
    unlockedIndex: widget.catalog.unlockedIndex(widget.unlockedPuzzle),
    stars: Map.unmodifiable(widget.savedStars),
  ));
  late final _helpProgress = HelpProgress(
    catalog: widget.catalog,
    clearedCount: _progress.value.unlockedIndex,
    saved: widget.savedHelp,
    save: widget.saveHelp,
  );
  Future<void> _pendingProgressSave = Future.value();
  Future<void> _pendingCardEditionSave = Future.value();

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
      onResume: _lives.refresh,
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

  void _selectTradition(DeckTradition tradition) {
    if (_tradition == tradition) return;
    setState(() => _tradition = tradition);
    _pendingTraditionSave = _pendingTraditionSave.then((_) async {
      try {
        await widget.saveDeckTradition?.call(tradition);
      } on PlatformException catch (error) {
        debugPrint('Could not save deck type: ${error.code}');
      }
    });
  }

  void _selectCardEdition(CardEdition edition) {
    if (_cardEdition == edition) return;
    setState(() => _cardEdition = edition);
    _pendingCardEditionSave = _pendingCardEditionSave.then((_) async {
      try {
        await widget.saveCardEdition?.call(edition);
      } on PlatformException catch (error) {
        debugPrint('Could not save the card theme: ${error.code}');
      }
    });
  }

  void _recordClear(PuzzleDefinition puzzle, int stars) {
    final index = widget.catalog.puzzles.indexOf(puzzle);
    final progress = _progress.value;
    if (index < 0 || index > progress.unlockedIndex) return;
    final unlockedIndex = math.max(index + 1, progress.unlockedIndex);
    final previousStars = progress.stars[puzzle.id] ?? 0;
    if (unlockedIndex == progress.unlockedIndex && stars <= previousStars) {
      return;
    }
    final bestStars = Map<String, int>.unmodifiable({
      ...progress.stars,
      puzzle.id: math.max(stars, previousStars),
    });
    _progress.value = (unlockedIndex: unlockedIndex, stars: bestStars);
    final savedProgress = widget.catalog.progressAfter(
      widget.catalog.puzzles[unlockedIndex - 1],
    );
    _pendingProgressSave = _pendingProgressSave.then((_) async {
      try {
        await widget.saveProgress?.call(savedProgress, bestStars);
      } on PlatformException catch (error) {
        debugPrint('Could not save puzzle progress: ${error.code}');
      }
    });
  }

  Future<bool> _resetLevels() async {
    await Future.wait([
      _pendingProgressSave,
      _helpProgress.pendingSave,
      _reserve.pendingSave,
    ]);
    try {
      await widget.resetProgress?.call();
    } on PlatformException catch (error) {
      debugPrint('Could not reset puzzle progress: ${error.code}');
      return false;
    }
    if (mounted) {
      _helpProgress.reset();
      _reserve.reset();
      _lives.reset();
      _progress.value = (unlockedIndex: 0, stars: const {});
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
        fontFamily: Typography.material2021(platform: defaultTargetPlatform)
            .black
            .bodyMedium!
            .fontFamily,
        colorScheme: const ColorScheme.light(
          primary: ink,
          onPrimary: paper,
          secondary: rust,
          surface: paper,
          onSurface: ink,
        ),
        scaffoldBackgroundColor: paper,
        splashFactory: InkRipple.splashFactory,
      ),
      builder: (context, child) => _PortraitViewport(
        child: CardEditionScope(
          tradition: _tradition,
          onTraditionChanged: _selectTradition,
          edition: _cardEdition ?? CardEdition.scenic,
          child: GameMotion(
            fast: _fastMode,
            onFastModeChanged: _setFastMode,
            child: child!,
          ),
        ),
      ),
      home: _cardEdition == null
          ? CardEditionPage(onSelected: _selectCardEdition)
          : ChapterTheme(
              chapter: ChapterPainting.fool,
              child: _HomePage(
                audio: _audio,
                onLanguageSelected: _selectLanguage,
                onCardEditionSelected: _selectCardEdition,
                onResetLevels: _resetLevels,
                playLockedLevels: _playLockedLevels,
                onPlay: (context) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => CampaignPage(
                      audio: _audio,
                      catalog: widget.catalog,
                      artwork: widget.artwork,
                      lives: _lives,
                      progress: _progress,
                      helpProgress: _helpProgress,
                      reserve: _reserve,
                      onClear: _recordClear,
                      allowLockedLevels: _playLockedLevels?.value ?? false,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PortraitViewport extends StatelessWidget {
  const _PortraitViewport({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final needsPortraitFrame = media.size.width > media.size.height;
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
  final GameAudio audio;
  const _HomePage({
    required this.audio,
    required this.onLanguageSelected,
    required this.onCardEditionSelected,
    required this.onResetLevels,
    required this.playLockedLevels,
    required this.onPlay,
  });

  final Future<void> Function(Locale) onLanguageSelected;
  final ValueChanged<CardEdition> onCardEditionSelected;
  final Future<bool> Function() onResetLevels;
  final ValueNotifier<bool>? playLockedLevels;
  final void Function(BuildContext) onPlay;

  Future<void> _showSettings(BuildContext context) async {
    final chosen = await showDialog<Locale>(
      context: context,
      builder: (context) => _SettingsDialog(
        audio: audio,
        onResetLevels: onResetLevels,
        onCardEditionSelected: onCardEditionSelected,
        playLockedLevels: playLockedLevels,
      ),
    );
    audio.stopPreview();
    if (context.mounted && chosen != null) await onLanguageSelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    const alignment = Alignment(0, .32);
    return Scaffold(
      body: IllustratedWorld(
        landscape: StoryLandscape.titleScreen,
        alignment: alignment,
        child: LayoutBuilder(
          builder: (context, viewport) {
            final size = viewport.biggest;
            final safe = MediaQuery.paddingOf(context);
            final width = size.width - safe.horizontal;
            final artHeight = math.max(size.height, size.width * 2);
            final art = alignment.inscribe(
              Size(artHeight / 2, artHeight),
              Offset.zero & size,
            );
            final doorTop = art.top + art.height * .368;
            final ground = art.top + art.height * .8;
            final titleWidth = math
                .min(width * .85, size.height * .45)
                .clamp(150.0, 510.0);
            final crest = (titleWidth * .15).clamp(39.0, 65.0);
            final titleSize = titleWidth * .134;
            final titleTop = math.max(
              safe.top + 56 - crest / 2,
              math.min(
                size.height * .155,
                doorTop - titleSize - crest * 1.08 - 32,
              ),
            );
            final foolWidth = math.min(width * .49, size.height * .27);
            final spaceBelow = size.height - ground - foolWidth * .07;
            final playBottom = math.max(
              safe.bottom + 8,
              math.min(size.height * .065, spaceBelow - 72),
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: safe.left + width * .055,
                  bottom: math.max(spaceBelow, playBottom + 68),
                  child: FoolSprite(width: foolWidth, art: Art.walkingFool),
                ),
                Positioned(
                  top: titleTop,
                  left: (size.width - titleWidth) / 2,
                  width: titleWidth,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: crest / 2),
                        child: SizedBox(
                          width: titleWidth,
                          child: StoryPlaque(
                            title: strings.appTitle,
                            borderColor: ChapterPainting.fool.accent,
                            titleColor: ChapterPainting.fool.ink,
                            titleSize: titleSize,
                            topPadding: crest * .58,
                            singleLine: true,
                          ),
                        ),
                      ),
                      SizedBox.square(
                        dimension: crest,
                        child: ChapterMedallion(
                          chapter: ChapterPainting.fool,
                          child: CustomPaint(painter: const _HomeStar()),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: safe.top + 6,
                  right: safe.right + 14,
                  child: TrailButton(
                    tooltip: strings.settings,
                    onPressed: () => _showSettings(context),
                    icon: const PaintedIcon(TrailArt.settings, size: 29),
                    diameter: 42,
                  ),
                ),
                Positioned(
                  bottom: playBottom,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: (width * .54).clamp(160.0, 270.0),
                      child: _HomePlay(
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
      ),
    );
  }
}

class _HomeStar extends CustomPainter {
  const _HomeStar();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .39;
    final points = [
      for (var i = 0; i < 8; i++)
        center +
            Offset.fromDirection(
              i * math.pi / 4,
              i.isEven ? radius : radius * .32,
            ),
    ];
    final pen = Paint();
    for (var i = 0; i < 8; i++) {
      canvas.drawPath(
        Path()..addPolygon([center, points[i], points[(i + 1) % 8]], true),
        pen..color = i.isEven ? Colors.white : ChapterPainting.fool.tint,
      );
    }
  }

  @override
  bool shouldRepaint(_HomeStar oldDelegate) => false;
}

class _HomePlay extends StatelessWidget {
  const _HomePlay({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.all(5),
      backgroundColor: ChapterPainting.fool.ink,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ChapterPainting.fool.accent),
      ),
      textStyle: buttonType(context, 26),
    ),
    child: Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: ChapterPainting.fool.tint.withValues(alpha: .65),
          width: .8,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    ),
  );
}

class _SettingsDialog extends StatelessWidget {
  final GameAudio audio;
  const _SettingsDialog({
    required this.audio,
    required this.onResetLevels,
    required this.onCardEditionSelected,
    required this.playLockedLevels,
  });

  final Future<bool> Function() onResetLevels;
  final ValueChanged<CardEdition> onCardEditionSelected;
  final ValueNotifier<bool>? playLockedLevels;

  static const languageNames = {
    'en': 'English',
    'pt': 'Português',
    'es': 'Español',
  };

  Future<void> _chooseEdition(BuildContext context, CardEdition edition) async {
    final chosen = await Navigator.of(context).push<CardEdition>(
      MaterialPageRoute(
        builder: (context) => CardEditionPage(
          initialEdition: edition,
          onSelected: (value) => Navigator.of(context).pop(value),
        ),
      ),
    );
    if (context.mounted && chosen != null) onCardEditionSelected(chosen);
  }

  void _showAbout(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final version = [
      ?appBuildName,
      if (appBuildNumber != null) '($appBuildNumber)',
    ].join(' ');
    showDialog<void>(
      context: context,
      builder: (context) => PaperDialog(
        title: strings.appTitle,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(strings.aboutDescription),
            if (version.isNotEmpty)
              Text(strings.aboutVersion(version), style: labelType),
          ],
        ),
        actions: [
          DialogAction(
            label: MaterialLocalizations.of(context).viewLicensesButtonLabel,
            kind: DialogActionKind.secondary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => LicensesPage(
                  applicationName: strings.appTitle,
                  applicationVersion: version,
                ),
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
            content: DialogNote(
              icon: const PaintedIcon(TrailArt.reset, size: 23),
              text: failed
                  ? strings.resetLevelsFailed
                  : strings.resetLevelsWarning,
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
    if (reset == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final cards = context
        .dependOnInheritedWidgetOfExactType<CardEditionScope>()!;
    final edition = cards.edition;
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
    final display = ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        ListTile(
          contentPadding: rowPadding,
          leading: const StoryCards(),
          title: Text(strings.cardTheme, style: controlType(18)),
          subtitle: Text(
            edition.label(strings),
            style: labelType.copyWith(
              color: mutedInk,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
          trailing: const PaintedIcon(TrailArt.next, size: 21),
          onTap: () => _chooseEdition(context, edition),
        ),
        const Divider(height: 1, color: rule),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 13, 10, 5),
          child: Text(strings.language, style: headingType(20)),
        ),
        for (final entry in languageNames.entries)
          ListTile(
            minTileHeight: 48,
            contentPadding: rowPadding,
            title: Text(entry.value, style: bodyType),
            selected: entry.key == language,
            selectedColor: ChapterTheme.of(context).ink,
            selectedTileColor: celadonWash,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            trailing: entry.key == language
                ? const PaintedIcon(TrailArt.check, size: 21)
                : null,
            onTap: () => Navigator.of(context).pop(Locale(entry.key)),
          ),
        const Divider(height: 1, color: rule),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 13, 10, 5),
          child: Text(strings.deckType, style: headingType(20)),
        ),
        for (final tradition in DeckTradition.values)
          ListTile(
            key: ValueKey(tradition),
            contentPadding: rowPadding,
            title: Text(tradition.label(strings), style: bodyType),
            selected: cards.tradition == tradition,
            selectedColor: ChapterTheme.of(context).ink,
            selectedTileColor: celadonWash,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            trailing: cards.tradition == tradition
                ? const PaintedIcon(TrailArt.check, size: 21)
                : null,
            onTap: () => cards.onTraditionChanged?.call(tradition),
          ),
      ],
    );
    final sound = ValueListenableBuilder<AudioLevels>(
      valueListenable: audio,
      builder: (context, levels, _) => ListView(
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        children: [
          for (final music in [true, false])
            _VolumeControl(
              label: music ? strings.musicVolume : strings.effectsVolume,
              volume: music ? levels.music : levels.effects,
              onChanged: (n) => audio.setLevels((
                music: music ? n : audio.value.music,
                effects: music ? audio.value.effects : n,
              )),
              onChangeEnd: () => audio.preview(music: music),
            ),
        ],
      ),
    );
    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) {
          final animation = DefaultTabController.of(context).animation!;
          const displayHeight = 440.0;
          final gameHeight = playLockedLevels == null ? 240.0 : 296.0;
          return AnimatedBuilder(
            animation: animation,
            child: TabBarView(children: [game, display, sound]),
            builder: (context, pages) => PaperDialog(
              title: strings.settings,
              titleContent: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  strings.settings,
                  style: headingType(29, color: ChapterTheme.of(context).ink),
                ),
              ),
              pinHeader: true,
              scrollContent: false,
              bodyHeight: MediaQuery.textScalerOf(context).scale(
                animation.value <= 1
                    ? gameHeight +
                          (displayHeight - gameHeight) * animation.value
                    : displayHeight +
                          (190 - displayHeight) * (animation.value - 1),
              ),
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
              content: pages!,
            ),
          );
        },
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
          child: Slider(
            value: volume.toDouble(),
            max: 100,
            divisions: 20,
            activeColor: ChapterTheme.of(context).ink,
            semanticFormatterCallback: (value) => '${value.round()}%',
            onChanged: (value) => onChanged(value.round()),
            onChangeEnd: (_) => onChangeEnd(),
          ),
        ),
      ],
    );
  }
}
