import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'artwork.dart';
import 'campaign/campaign_page.dart';
import 'dialogs.dart';
import 'display_card.dart';
import 'fool/puzzle_definition.dart';
import 'l10n/generated/app_localizations.dart';
import 'lives.dart';
import 'tarot_card_face.dart';
import 'visuals.dart';

const _languageKey = 'language';
const _progressKey = 'unlockedPuzzle';
const _livesKey = 'lives';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  String? savedLanguage;
  String? unlockedPuzzle;
  List<String>? savedLives;
  final catalog = PuzzleCatalog.parse(
    await rootBundle.loadString(PuzzleCatalog.assetPath),
  );
  try {
    savedLanguage = await preferences.getString(_languageKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the app language: ${error.code}');
  }
  try {
    unlockedPuzzle = await preferences.getString(_progressKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read puzzle progress: ${error.code}');
  }
  try {
    savedLives = await preferences.getStringList(_livesKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read lives: ${error.code}');
  }
  final artwork = await Artwork.load();
  runApp(
    TarotSquaredApp(
      initialLanguage: savedLanguage,
      saveLanguage: (language) => preferences.setString(_languageKey, language),
      catalog: catalog,
      artwork: artwork,
      unlockedPuzzle: unlockedPuzzle,
      saveUnlock: (id) => preferences.setString(_progressKey, id),
      resetProgress: () => preferences.remove(_progressKey),
      savedLives: savedLives,
      saveLives: (state) => preferences.setStringList(_livesKey, state),
    ),
  );
}

class TarotSquaredApp extends StatefulWidget {
  const TarotSquaredApp({
    this.initialLanguage,
    this.saveLanguage,
    required this.catalog,
    required this.artwork,
    this.unlockedPuzzle,
    this.saveUnlock,
    this.resetProgress,
    this.savedLives,
    this.saveLives,
    this.lifeClock,
    super.key,
  });

  final String? initialLanguage;
  final Future<void> Function(String)? saveLanguage;
  final PuzzleCatalog catalog;
  final Artwork artwork;
  final String? unlockedPuzzle;
  final Future<void> Function(String)? saveUnlock;
  final Future<void> Function()? resetProgress;
  final List<String>? savedLives;
  final Future<void> Function(List<String>)? saveLives;
  final DateTime Function()? lifeClock;

  @override
  State<TarotSquaredApp> createState() => _TarotSquaredAppState();
}

class _TarotSquaredAppState extends State<TarotSquaredApp> {
  Locale? _locale;
  final _routes = RouteObserver<PageRoute<dynamic>>();
  DisplayCard? _firstPathCard;
  late final LifePool _lives;
  late final AppLifecycleListener _lifecycle;
  late final _unlockedIndex = ValueNotifier(
    widget.catalog.unlockedIndex(widget.unlockedPuzzle),
  );
  Future<void> _pendingUnlockSave = Future.value();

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
    _unlockedIndex.dispose();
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

  void _recordClear(PuzzleDefinition puzzle) {
    final index = widget.catalog.puzzles.indexOf(puzzle);
    if (index != _unlockedIndex.value) return;
    _unlockedIndex.value = index + 1;
    _pendingUnlockSave = _pendingUnlockSave.then((_) async {
      try {
        await widget.saveUnlock?.call(widget.catalog.progressAfter(puzzle));
      } on PlatformException catch (error) {
        debugPrint('Could not save puzzle progress: ${error.code}');
      }
    });
  }

  Future<bool> _resetLevels() async {
    await _pendingUnlockSave;
    try {
      await widget.resetProgress?.call();
    } on PlatformException catch (error) {
      debugPrint('Could not reset puzzle progress: ${error.code}');
      return false;
    }
    if (mounted) _unlockedIndex.value = 0;
    return true;
  }

  List<DisplayCard> _dealPathCards() {
    final cards = DisplayCard.shuffled(previousFirst: _firstPathCard);
    _firstPathCard = cards.first;
    return cards;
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
      navigatorObservers: [_routes],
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
      home: _HomePage(
        routes: _routes,
        onLanguageSelected: _selectLanguage,
        onResetLevels: _resetLevels,
        onPlay: (context) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => CampaignPage(
              catalog: widget.catalog,
              artwork: widget.artwork,
              lives: _lives,
              unlockedIndex: _unlockedIndex,
              onClear: _recordClear,
              routes: _routes,
              dealCards: _dealPathCards,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomePage extends StatefulWidget {
  const _HomePage({
    required this.routes,
    required this.onLanguageSelected,
    required this.onResetLevels,
    required this.onPlay,
  });

  final RouteObserver<PageRoute<dynamic>> routes;
  final Future<void> Function(Locale) onLanguageSelected;
  final Future<bool> Function() onResetLevels;
  final void Function(BuildContext) onPlay;

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> with RouteAware {
  late final AppLifecycleListener _lifecycle;
  var _coverCards = DisplayCard.shuffled();
  late var _coverCard = _coverCards.removeAt(0);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ModalRoute.isCurrentOf(context) == true) _drawCover();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) widget.routes.subscribe(this, route);
  }

  @override
  void didPopNext() => _drawCover();

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.routes.unsubscribe(this);
    super.dispose();
  }

  void _drawCover() {
    setState(() {
      if (_coverCards.isEmpty) {
        _coverCards = DisplayCard.shuffled(previousFirst: _coverCard);
      }
      _coverCard = _coverCards.removeAt(0);
    });
  }

  Future<void> _showSettings(BuildContext context) async {
    final chosen = await showModalBottomSheet<Locale>(
      context: context,
      useSafeArea: true,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(side: BorderSide(color: ink)),
      builder: (context) => _SettingsSheet(onResetLevels: widget.onResetLevels),
    );
    if (mounted && chosen != null) await widget.onLanguageSelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: PaperSurface(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 480,
                      minHeight: box.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const ExcludeSemantics(child: _DeckMark()),
                            const SizedBox(width: 12),
                            const Expanded(child: Divider(color: rule)),
                            const SizedBox(width: 12),
                            IconButton.outlined(
                              tooltip: strings.settings,
                              style: IconButton.styleFrom(
                                shape: const RoundedRectangleBorder(),
                              ),
                              onPressed: () => _showSettings(context),
                              icon: const Icon(
                                Icons.settings_outlined,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 26),
                          child: _HomeCover(
                            title: strings.appTitle,
                            card: _coverCard,
                            maxHeight: (box.maxHeight * .57).clamp(230, 420),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: PlayAction(
                            label: strings.play,
                            onPressed: () => widget.onPlay(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeckMark extends StatelessWidget {
  const _DeckMark();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 38,
    child: DecoratedBox(
      decoration: const BoxDecoration(color: ink),
      child: Center(
        child: Transform.rotate(
          angle: .785398163,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              border: Border.all(color: paleGold, width: 1.5),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeCover extends StatelessWidget {
  const _HomeCover({
    required this.title,
    required this.card,
    required this.maxHeight,
  });

  final String title;
  final DisplayCard card;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: maxHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final cardWidth = (box.maxHeight * TarotCardFace.aspectRatio).clamp(
            0.0,
            box.maxWidth * .52,
          );
          final remaining = box.maxWidth - cardWidth - 4;
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned(
                right: 0,
                width: cardWidth,
                child: DisplayCardFace(
                  key: const Key('home-cover-card'),
                  card: card,
                ),
              ),
              SizedBox(
                width: remaining,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 34, height: 3, color: rust),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      label: title,
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title.replaceFirst(' ', '\n'),
                          style: displayType((remaining * .30).clamp(29, 74)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Icon(Icons.auto_awesome, size: 21, color: rust),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.onResetLevels});

  final Future<bool> Function() onResetLevels;

  static const names = {'en': 'English', 'pt': 'Português', 'es': 'Español'};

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
            content: Text(
              failed ? strings.resetLevelsFailed : strings.resetLevelsWarning,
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
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(strings.settings, style: displayType(31)),
                  ),
                ),
                IconButton(
                  tooltip: strings.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(strings.language, style: labelType),
            const SizedBox(height: 8),
            for (final entry in names.entries) ...[
              const Divider(height: 1, color: rule),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.value),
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
            const Divider(height: 1, color: rule),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              textColor: rust,
              iconColor: rust,
              title: Text(strings.resetLevels),
              trailing: const Icon(Icons.restart_alt),
              onTap: () => _confirmReset(context),
            ),
          ],
        ),
      ),
    );
  }
}
