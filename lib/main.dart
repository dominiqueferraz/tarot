import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'artwork.dart';
import 'campaign/campaign_page.dart';
import 'card_edition_page.dart';
import 'dialogs.dart';
import 'display_card.dart';
import 'fool/help_progress.dart';
import 'fool/puzzle_definition.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'lives.dart';
import 'tarot_card_face.dart';
import 'visuals.dart';

part 'minimalist_home.dart';

const _languageKey = 'language';
const _progressKey = 'unlockedPuzzle25';
const _legacyProgressKey = 'unlockedPuzzle';
const _oldFarBankClearKey = 'clearedOptionalPuzzles';
const _helpProgressKey = 'revealedHelpMechanics';
const _livesKey = 'lives';
const _fastModeKey = 'fastMode';
const _cardEditionKey = 'cardEdition';
const _debugOptionsEnabled = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  String? savedLanguage;
  CardEdition? savedEdition;
  var fastMode = false;
  String? unlockedPuzzle;
  var savedStars = <String, int>{};
  List<String>? savedHelp;
  List<String>? savedLives;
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
    savedLives = await preferences.getStringList(_livesKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read lives: ${error.code}');
  }
  try {
    savedEdition = CardEdition.fromId(
      await preferences.getString(_cardEditionKey),
    );
  } on PlatformException catch (error) {
    debugPrint('Could not read the card theme: ${error.code}');
  }
  try {
    fastMode = await preferences.getBool(_fastModeKey) ?? false;
  } on PlatformException catch (error) {
    debugPrint('Could not read Fast Mode: ${error.code}');
  }
  final artwork = await Artwork.load();
  runApp(
    TarotSquaredApp(
      initialLanguage: savedLanguage,
      initialFastMode: fastMode,
      saveFastMode: (enabled) => preferences.setBool(_fastModeKey, enabled),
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
        },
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
    this.initialFastMode = false,
    this.saveFastMode,
    this.saveLanguage,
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
    this.savedLives,
    this.saveLives,
    this.lifeClock,
    super.key,
  });

  final String? initialLanguage;
  final bool initialFastMode;
  final Future<void> Function(bool)? saveFastMode;
  final Future<void> Function(String)? saveLanguage;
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
  final List<String>? savedLives;
  final Future<void> Function(List<String>)? saveLives;
  final DateTime Function()? lifeClock;

  @override
  State<TarotSquaredApp> createState() => _TarotSquaredAppState();
}

class _TarotSquaredAppState extends State<TarotSquaredApp> {
  Locale? _locale;
  late bool _fastMode = widget.initialFastMode;
  Future<void> _pendingFastModeSave = Future.value();
  final _routes = RouteObserver<PageRoute<dynamic>>();
  final _playLockedLevels = _debugOptionsEnabled ? ValueNotifier(false) : null;
  late CardEdition? _cardEdition = widget.initialCardEdition;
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
    _lifecycle = AppLifecycleListener(onResume: _lives.refresh);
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
    await Future.wait([_pendingProgressSave, _helpProgress.pendingSave]);
    try {
      await widget.resetProgress?.call();
    } on PlatformException catch (error) {
      debugPrint('Could not reset puzzle progress: ${error.code}');
      return false;
    }
    if (mounted) {
      _helpProgress.reset();
      _lives.reset();
      _progress.value = (unlockedIndex: 0, stars: const {});
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [_routes],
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
          edition: _cardEdition ?? CardEdition.scenic,
          child: GameMotion(fast: _fastMode, child: child!),
        ),
      ),
      home: _cardEdition == null
          ? CardEditionPage(onSelected: _selectCardEdition)
          : _HomePage(
              routes: _routes,
              onFastModeChanged: _setFastMode,
              onLanguageSelected: _selectLanguage,
              onCardEditionSelected: _selectCardEdition,
              onResetLevels: _resetLevels,
              playLockedLevels: _playLockedLevels,
              onPlay: (context) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => CampaignPage(
                    catalog: widget.catalog,
                    artwork: _cardEdition!.isAbstract
                        ? widget.artwork.minimalist
                        : widget.artwork,
                    routes: _routes,
                    lives: _lives,
                    progress: _progress,
                    helpProgress: _helpProgress,
                    onClear: _recordClear,
                    allowLockedLevels: _playLockedLevels?.value ?? false,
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
  const _HomePage({
    required this.routes,
    required this.onLanguageSelected,
    required this.onCardEditionSelected,
    required this.onFastModeChanged,
    required this.onResetLevels,
    required this.playLockedLevels,
    required this.onPlay,
  });

  final RouteObserver<PageRoute<dynamic>> routes;
  final Future<void> Function(Locale) onLanguageSelected;
  final ValueChanged<CardEdition> onCardEditionSelected;
  final ValueChanged<bool> onFastModeChanged;
  final Future<bool> Function() onResetLevels;
  final ValueNotifier<bool>? playLockedLevels;
  final void Function(BuildContext) onPlay;

  Future<void> _showSettings(BuildContext context) async {
    final chosen = await showModalBottomSheet<Locale>(
      context: context,
      useSafeArea: true,
      isScrollControlled: !CardEditionScope.of(context).isAbstract,
      backgroundColor: Colors.transparent,
      builder: (context) => _SettingsSheet(
        onResetLevels: onResetLevels,
        onCardEditionSelected: onCardEditionSelected,
        onFastModeChanged: onFastModeChanged,
        playLockedLevels: playLockedLevels,
      ),
    );
    if (context.mounted && chosen != null) await onLanguageSelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    if (CardEditionScope.of(context).isAbstract) {
      return _MinimalistHomePage(
        routes: routes,
        onSettings: _showSettings,
        onPlay: onPlay,
      );
    }
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: IllustratedWorld(
        landscape: StoryLandscape.titleScreen,
        alignment: const Alignment(0, -.30),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: LayoutBuilder(
            builder: (context, viewport) {
              final titleWidth = (viewport.maxWidth * .91).clamp(150.0, 420.0);
              final foolWidth = math.min(
                viewport.maxWidth * .49,
                viewport.maxHeight * .27,
              );
              final title = SizedBox(
                width: titleWidth,
                child: _HomeTitle(
                  title: strings.appTitle,
                  size: (titleWidth * .145).clamp(30.0, 58.0),
                ),
              );
              final play = SizedBox(
                width: (titleWidth * .61).clamp(146.0, 224.0),
                child: _HomePlay(
                  label: strings.play,
                  onPressed: () => onPlay(context),
                ),
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: const Alignment(-.59, .24),
                    child: FoolSprite(width: foolWidth),
                  ),
                  Align(alignment: const Alignment(0, -.83), child: title),
                  Align(alignment: const Alignment(0, .75), child: play),
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: TrailButton(
                      tooltip: strings.settings,
                      onPressed: () => _showSettings(context),
                      icon: const Icon(Icons.settings_outlined, size: 22),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HomeTitle extends StatelessWidget {
  const _HomeTitle({required this.title, required this.size});

  final String title;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: CustomPaint(
      painter: const _HomeScrollPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 19),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: displayType(size).copyWith(
              color: const Color(0xFF523221),
              fontWeight: FontWeight.w700,
              height: 1.04,
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeScrollPainter extends CustomPainter {
  const _HomeScrollPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final scroll = Path()
      ..moveTo(14, 11)
      ..quadraticBezierTo(w * .5, -3, w - 14, 11)
      ..quadraticBezierTo(w - 15, h * .26, w - 3, h * .41)
      ..quadraticBezierTo(w - 16, h * .63, w - 13, h - 9)
      ..quadraticBezierTo(w * .5, h + 1, 13, h - 9)
      ..quadraticBezierTo(16, h * .63, 3, h * .41)
      ..quadraticBezierTo(15, h * .26, 14, 11)
      ..close();
    canvas.drawPath(
      scroll.shift(const Offset(0, 4)),
      Paint()..color = const Color(0x83523B2C),
    );
    canvas.drawPath(scroll, Paint()..color = const Color(0xFFF5E0AB));
    canvas.drawPath(
      scroll,
      Paint()
        ..color = const Color(0xFF6E4A30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final inner = Path()
      ..moveTo(22, 14)
      ..quadraticBezierTo(w * .5, 3, w - 22, 14)
      ..moveTo(22, h - 14)
      ..quadraticBezierTo(w * .5, h - 6, w - 22, h - 14);
    canvas.drawPath(
      inner,
      Paint()
        ..color = const Color(0xFFC2985D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HomeScrollPainter oldDelegate) => false;
}

class _HomePlay extends StatelessWidget {
  const _HomePlay({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      shape: StadiumBorder(),
      shadows: [BoxShadow(color: Color(0xB3553524), offset: Offset(0, 4))],
    ),
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 57),
        backgroundColor: const Color(0xFFB54C31),
        foregroundColor: const Color(0xFFFFEDC0),
        shape: const StadiumBorder(
          side: BorderSide(color: Color(0xFFE8BB6A), width: 2.5),
        ),
        textStyle: displayType(27).copyWith(fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    ),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({
    required this.onResetLevels,
    required this.onCardEditionSelected,
    required this.onFastModeChanged,
    required this.playLockedLevels,
  });

  final Future<bool> Function() onResetLevels;
  final ValueChanged<CardEdition> onCardEditionSelected;
  final ValueChanged<bool> onFastModeChanged;
  final ValueNotifier<bool>? playLockedLevels;

  static const names = {'en': 'English', 'pt': 'Português', 'es': 'Español'};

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
              icon: const Icon(Icons.restart_alt_rounded, size: 22, color: ink),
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
    final edition = CardEditionScope.of(context);
    final header = Row(
      spacing: 8,
      children: [
        Expanded(
          child: edition.isAbstract
              ? Text(strings.settings, style: displayType(31))
              : StoryPlaque(title: strings.settings, titleSize: 28),
        ),
        const DialogCloseButton(),
      ],
    );
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const StoryCards(),
          title: Text(strings.cardTheme, style: boardValueType(18)),
          subtitle: Text(edition.label(strings), style: labelType),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _chooseEdition(context, edition),
        ),
        const Divider(height: 1, color: rule),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.fast_forward_rounded),
          title: Text(strings.fastMode, style: boardValueType(18)),
          subtitle: Text(strings.fastModeDescription, style: labelType),
          value: GameMotion.isFast(context),
          onChanged: onFastModeChanged,
        ),
        const Divider(height: 1, color: rule),
        const SizedBox(height: 12),
        Text(
          strings.language,
          style: edition.isAbstract ? labelType : boardValueType(18),
        ),
        const SizedBox(height: 8),
        for (final entry in names.entries) ...[
          const Divider(height: 1, color: rule),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              entry.value,
              style: edition.isAbstract
                  ? null
                  : labelType.copyWith(fontSize: 15),
            ),
            selected: entry.key == language,
            trailing: Icon(
              entry.key == language
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: entry.key == language ? rust : mutedInk,
              size: 20,
            ),
            onTap: () => Navigator.of(context).pop(Locale(entry.key)),
          ),
        ],
        if (playLockedLevels case final setting?) ...[
          const Divider(height: 1, color: rule),
          ValueListenableBuilder(
            valueListenable: setting,
            builder: (context, value, child) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: child,
              value: value,
              onChanged: (value) => setting.value = value,
            ),
            child: Text(
              strings.playLockedLevels,
              style: edition.isAbstract ? null : boardValueType(17),
            ),
          ),
        ],
        const Divider(height: 1, color: rule),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          textColor: rust,
          iconColor: rust,
          title: Text(
            strings.resetLevels,
            style: edition.isAbstract ? null : boardValueType(17, color: rust),
          ),
          trailing: const Icon(Icons.restart_alt),
          onTap: () => _confirmReset(context),
        ),
      ],
    );
    return SafeArea(
      top: false,
      child: edition.isAbstract
          ? PaperSurface(
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [header, rows],
                  ),
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
              child: Center(
                heightFactor: 1,
                child: DialogPanel(
                  header: header,
                  content: rows,
                  actions: const [],
                ),
              ),
            ),
    );
  }
}
