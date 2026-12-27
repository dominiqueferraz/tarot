part of 'main.dart';

Future<void> _startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (artwork, catalogSource) = await (
    Artwork.load(),
    rootBundle.loadString(PuzzleCatalog.assetPath),
  ).wait;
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
