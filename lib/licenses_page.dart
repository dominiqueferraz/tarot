import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

class LicensesPage extends StatefulWidget {
  const LicensesPage({
    required this.applicationName,
    required this.applicationVersion,
    super.key,
  });

  final String applicationName;
  final String applicationVersion;

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  late final _packages = _loadPackages();

  Future<List<MapEntry<String, List<LicenseEntry>>>> _loadPackages() async {
    final packages = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final name in entry.packages.toSet()) {
        (packages[name] ??= []).add(entry);
      }
    }
    if (packages.isEmpty) return [];

    final remaining = packages.entries.toList();
    final first = remaining.removeAt(0);
    remaining.sort(
      (a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()),
    );
    return [first, ...remaining];
  }

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final strings = AppLocalizations.of(context)!;
    final version = widget.applicationVersion;
    return _LicenseFrame(
      title: material.licensesPageTitle,
      subtitle: version.isEmpty
          ? widget.applicationName
          : '${widget.applicationName} · $version',
      child: FutureBuilder(
        future: _packages,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LicenseMessage(text: strings.licensesLoadFailed);
          }
          final packages = snapshot.data;
          if (packages == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (packages.isEmpty) {
            return _LicenseMessage(text: material.licensesPackageDetailText(0));
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: packages.length,
            separatorBuilder: (context, index) => const Divider(
              color: rule,
              height: 1,
              indent: 16,
              endIndent: 16,
            ),
            itemBuilder: (context, index) {
              final MapEntry(key: name, value: entries) = packages[index];
              return ListTile(
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  16,
                  6,
                  14,
                  6,
                ),
                title: Text(name, style: boardValueType(21)),
                subtitle: Text(
                  material.licensesPackageDetailText(entries.length),
                  style: labelType.copyWith(color: mutedInk),
                ),
                trailing: const PaintedIcon(TrailArt.next, size: 21),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        _PackageLicensesPage(name: name, entries: entries),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PackageLicensesPage extends StatelessWidget {
  const _PackageLicensesPage({required this.name, required this.entries});

  final String name;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) => _LicenseFrame(
    title: name,
    subtitle: MaterialLocalizations.of(context)
        .licensesPackageDetailText(entries.length),
    child: SelectionArea(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
        itemCount: entries.length,
        separatorBuilder: (context, index) =>
            const Divider(color: rule, height: 36),
        itemBuilder: (context, index) => Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final paragraph in entries[index].paragraphs)
              if (paragraph.indent == LicenseParagraph.centeredIndent)
                Text(
                  paragraph.text,
                  style: boardValueType(17),
                  textAlign: TextAlign.center,
                )
              else
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: 10.0 * paragraph.indent.clamp(0, 4),
                  ),
                  child: Text(
                    paragraph.text,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}

class _LicenseFrame extends StatelessWidget {
  const _LicenseFrame({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaperSurface(
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 510),
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      TrailButton(
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const PaintedIcon(TrailArt.previous),
                      ),
                      Expanded(
                        child: StoryPlaque(
                          title: title,
                          subtitle: subtitle,
                          titleSize: 29,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Material(
                      color: ricePaper,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                        side: const BorderSide(color: rule),
                      ),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LicenseMessage extends StatelessWidget {
  const _LicenseMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: labelType, textAlign: TextAlign.center),
    ),
  );
}
