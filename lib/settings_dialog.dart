part of 'main.dart';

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
