import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../visuals.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import 'playthrough_log.dart';

class PlaythroughExport extends StatefulWidget {
  const PlaythroughExport({
    required this.log,
    required this.padding,
    super.key,
  });

  final PlaythroughLog log;
  final EdgeInsetsGeometry padding;

  @override
  State<PlaythroughExport> createState() => _PlaythroughExportState();
}

class _PlaythroughExportState extends State<PlaythroughExport> {
  bool _busy = false;
  String? _status;

  Future<void> _export(AppLocalizations strings) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    String? status;
    try {
      status = switch (await widget.log.export()) {
        true => strings.playthroughsExported,
        false => null,
        null => strings.noPlaythroughs,
      };
    } on PlatformException {
      status = strings.exportPlaythroughsFailed;
    } on MissingPluginException {
      status = strings.exportPlaythroughsFailed;
    } on FileSystemException {
      status = strings.exportPlaythroughsFailed;
    } on FormatException {
      status = strings.exportPlaythroughsFailed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, color: rule),
        ListTile(
          contentPadding: widget.padding,
          enabled: !_busy,
          title: Text(strings.exportPlaythroughs, style: controlType(18)),
          subtitle: _status == null
              ? null
              : Semantics(liveRegion: true, child: Text(_status!)),
          trailing: _busy
              ? const SizedBox.square(
                  dimension: 19,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const PaintedIcon(TrailArt.next, size: 21),
          onTap: () => _export(strings),
        ),
      ],
    );
  }
}
