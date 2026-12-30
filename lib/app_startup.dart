part of 'main.dart';

const _activeKey = 'activeDeal.${PuzzleCatalog.assetPath}';
const _progressKey = 'elementCampaignProgress';
const _helpKey = 'elementCampaignHelp';
const _versionKey = 'elementCampaignBoardVersion';
const _campaignKeys = {
  _activeKey,
  _progressKey,
  _helpKey,
  _reserveKey,
  _paceKey,
};

Future<String?> prepareCampaign(SharedPreferencesAsync preferences) async {
  final version = await preferences.getInt(_versionKey);
  if (version == PuzzleCatalog.boardVersion) {
    final deal = await preferences.getString(_activeKey);
    if (deal == null || ActiveDeal.isCurrentCheckpoint(deal)) return deal;
  }
  await preferences.clear(allowList: {..._campaignKeys, _livesKey});
  await preferences.setInt(_versionKey, PuzzleCatalog.boardVersion);
  return null;
}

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
  final catalog = PuzzleCatalog.parse(catalogSource)..validateGoalQuantities();
  String? savedDeal;
  SharedPreferencesAsync? campaign;
  try {
    savedDeal = await prepareCampaign(preferences);
    campaign = preferences;
  } on PlatformException catch (error) {
    debugPrint('Could not prepare campaign: ${error.code}');
  }
  try {
    savedLanguage = await preferences.getString(_languageKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the app language: ${error.code}');
  }
  try {
    final savedProgress = await campaign?.getString(_progressKey);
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
    savedHelp = await campaign?.getStringList(_helpKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read help progress: ${error.code}');
  }
  try {
    savedReserve = await campaign?.getStringList(_reserveKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read the Arcana reserve: ${error.code}');
  }
  try {
    savedPace = await campaign?.getStringList(_paceKey);
  } on PlatformException catch (error) {
    debugPrint('Could not read campaign pace: ${error.code}');
  }
  try {
    savedLives = await campaign?.getStringList(_livesKey);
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
        _progressKey,
        jsonEncode({'unlockedPuzzle': id, 'stars': stars}),
      ),
      savedHelp: savedHelp ?? const [],
      saveHelp: (mechanics) => preferences.setStringList(_helpKey, mechanics),
      resetProgress: () => preferences.clear(allowList: _campaignKeys),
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
          ? preferences.remove(_activeKey)
          : preferences.setString(_activeKey, value),
      savedLives: savedLives,
      saveLives: (state) => preferences.setStringList(_livesKey, state),
    ),
  );
}
