import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../hint_bubble.dart';
import '../chapter_icon.dart';
import '../dialogs.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'chapter_painting.dart';

class MechanicPages extends StatefulWidget {
  const MechanicPages(
    this.lessons, {
    this.initialPage = 0,
    this.onRead,
    super.key,
  });
  final List<(String, Widget)> lessons;
  final int initialPage;
  final ValueChanged<int>? onRead;
  @override
  State<MechanicPages> createState() => _MechanicPagesState();
}

class _MechanicPagesState extends State<MechanicPages> {
  late var pages = PageController(
    initialPage: widget.initialPage,
    keepPage: false,
  );
  late int selected = widget.initialPage;
  bool indexOpen = false;

  @override
  void initState() {
    super.initState();
    widget.onRead?.call(selected);
  }

  void select(int page) {
    if (indexOpen) {
      widget.onRead?.call(page);
      pages.dispose();
      pages = PageController(initialPage: page, keepPage: false);
      setState(() {
        selected = page;
        indexOpen = false;
      });
    } else if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(page);
    } else {
      pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final lessons = widget.lessons;
    final chapter = ChapterTheme.of(context);
    return PaperDialog(
      icon: TrailArt.help,
      title: s.howToPlay,
      showDeck: true,
      pinHeader: true,
      scrollContent: false,
      bodyHeight: 375,
      content: Column(
        children: [
          Expanded(
            child: indexOpen
                ? _GuideScrollView(
                    child: Column(
                      children: [
                        for (final (i, lesson) in lessons.indexed)
                          ListTile(
                            title: Text(lesson.$1, style: controlType(17)),
                            selected: i == selected,
                            trailing: i == selected
                                ? const PaintedIcon(TrailArt.check, size: 21)
                                : null,
                            onTap: () => select(i),
                          ),
                      ],
                    ),
                  )
                : PageView.builder(
                    controller: pages,
                    itemCount: lessons.length,
                    onPageChanged: (i) {
                      if (i != selected) widget.onRead?.call(i);
                      setState(() => selected = i);
                    },
                    itemBuilder: (context, i) => _GuideScrollView(
                      key: PageStorageKey(lessons[i].$1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              lessons[i].$1,
                              textAlign: TextAlign.center,
                              style: headingType(21, color: chapter.ink),
                            ),
                          ),
                          const SizedBox(height: 10),
                          LessonMotion(
                            active: i == selected,
                            child: lessons[i].$2,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          const Divider(height: 8, color: rule),
          Row(
            children: [
              HintBubble.tooltip(
                message: s.helpIndex,
                child: IconButton(
                  isSelected: indexOpen,
                  icon: const PaintedIcon(TrailArt.helpIndex),
                  onPressed: () => indexOpen
                      ? select(selected)
                      : setState(() => indexOpen = true),
                ),
              ),
              const Spacer(),
              HintBubble.tooltip(
                message: material.previousPageTooltip,
                child: IconButton(
                  onPressed: selected > 0 ? () => select(selected - 1) : null,
                  icon: PaintedIcon(TrailArt.previous, enabled: selected > 0),
                ),
              ),
              Flexible(
                flex: 5,
                child: Semantics(
                  liveRegion: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${s.puzzleIndex(selected + 1)} / ${s.puzzleIndex(lessons.length)}',
                      style: boardValueType(16),
                    ),
                  ),
                ),
              ),
              HintBubble.tooltip(
                message: material.nextPageTooltip,
                child: IconButton(
                  onPressed: selected + 1 < lessons.length
                      ? () => select(selected + 1)
                      : null,
                  icon: PaintedIcon(
                    TrailArt.next,
                    enabled: selected + 1 < lessons.length,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuideScrollView extends StatefulWidget {
  const _GuideScrollView({super.key, required this.child});

  final Widget child;

  @override
  State<_GuideScrollView> createState() => _GuideScrollViewState();
}

class _GuideScrollViewState extends State<_GuideScrollView> {
  final controller = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      thickness: 5,
      radius: const Radius.circular(3),
      trackRadius: const Radius.circular(3),
      thumbColor: chapter.ink.withValues(alpha: .72),
      trackColor: chapter.ink.withValues(alpha: .10),
      child: SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: widget.child,
      ),
    );
  }
}

class LessonMotion extends StatefulWidget {
  const LessonMotion({required this.active, required this.child, super.key});
  final bool active;
  final Widget child;
  static double of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LessonTime>()!
      .notifier!
      .value;
  @override
  State<LessonMotion> createState() => _LessonMotionState();
}

class _LessonMotionState extends State<LessonMotion>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..addStatusListener(_status);
  Timer? pause;
  bool reduced = false;

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.active && !reduced) {
      pause?.cancel();
      pause = Timer(
        const Duration(milliseconds: 1050),
        () => controller.forward(from: 0),
      );
    }
  }

  void _start() {
    pause?.cancel();
    controller.stop();
    if (reduced || !widget.active) {
      controller.value = .50;
    } else {
      controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context);
    _start();
  }

  @override
  void didUpdateWidget(LessonMotion old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) _start();
  }

  @override
  void dispose() {
    pause?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _LessonTime(notifier: controller, child: widget.child);
}

class _LessonTime extends InheritedNotifier<Animation<double>> {
  const _LessonTime({required super.notifier, required super.child});
}
