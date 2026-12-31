import 'package:flutter/material.dart';

import '../content.dart';
import '../nav.dart';
import '../state.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show AsciiBar;

class ChaptersScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const ChaptersScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final chapters = state.content!.chapters;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: chapters.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return const ScreenHeader(
            eyebrow: 'Train',
            title: 'Curriculum',
          );
        }
        final chapter = chapters[i - 1];
        final done = state.chapterDoneCount(chapter);
        final total = chapter.briefs.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Reveal(
            index: i - 1,
            reduceMotion: state.reduceMotion,
            child: Pressable(
              reduceMotion: state.reduceMotion,
              semanticLabel: '${chapter.code} ${chapter.title}',
              onTap: () => nav.openChapter(chapter.id),
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          chapter.glyph,
                          style:
                              TypeScale.headlineSmall.copyWith(color: InkPalette.soft),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Eyebrow(
                                '${chapter.code} · ${chapter.tier}',
                              ),
                              const SizedBox(height: 3),
                              Text(
                                chapter.title,
                                style: TypeScale.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$done/$total',
                          style: TypeScale.body.copyWith(
                            color: done == total ? InkPalette.white : InkPalette.mid,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      chapter.tagline,
                      style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                    ),
                    const SizedBox(height: 10),
                    AsciiBar(
                      fraction: total == 0 ? 0 : done / total,
                      cells: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ChapterDetailScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final String chapterId;
  const ChapterDetailScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.chapterId,
  });

  @override
  Widget build(BuildContext context) {
    final chapter = state.content!.chapterById(chapterId);
    if (chapter == null) {
      return _missing(context, 'Chapter');
    }
    final done = state.chapterDoneCount(chapter);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: chapter.briefs.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return ScreenHeader(
            eyebrow: '${chapter.code} · ${chapter.tier}',
            title: chapter.title,
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          );
        }
        if (i == 1) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapter.tagline,
                  style: TypeScale.body.copyWith(color: InkPalette.soft),
                ),
                const SizedBox(height: 10),
                StatRow(
                  label: 'Briefs complete',
                  value: '$done / ${chapter.briefs.length}',
                ),
                if (state.chapterComplete(chapter))
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: GhostButton(
                      label: 'Chapter summary',
                      reduceMotion: state.reduceMotion,
                      onTap: () => nav.openChapterHub(chapter.id),
                    ),
                  ),
              ],
            ),
          );
        }
        final brief = chapter.briefs[i - 2];
        final isDone = state.completedBriefs.contains(brief.key);
        final accessible = state.isAccessible(brief.key);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Reveal(
            index: i - 2,
            reduceMotion: state.reduceMotion,
            child: Pressable(
              reduceMotion: state.reduceMotion,
              semanticLabel: brief.title,
              onTap: () {
                if (accessible) {
                  nav.openBrief(chapter.id, brief.id);
                } else {
                  final pre = state.prerequisiteFor(brief.key);
                  final preBrief =
                      pre == null ? null : state.content!.briefByKey(pre);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        preBrief == null
                            ? 'Locked. Complete the previous brief first.'
                            : 'Locked. Complete "${preBrief.title}" first.',
                      ),
                    ),
                  );
                }
              },
              child: Panel(
                borderColor: isDone ? InkPalette.rule : InkPalette.hairline,
                child: Row(
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        isDone ? '✓' : (accessible ? '▸' : '▢'),
                        style: TypeScale.title.copyWith(
                          color: isDone
                              ? InkPalette.white
                              : (accessible ? InkPalette.soft : InkPalette.dim),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            brief.title,
                            style: TypeScale.title.copyWith(
                              color: accessible ? InkPalette.white : InkPalette.dim,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            accessible
                                ? brief.summary
                                : 'Locked · ${brief.minutes} min',
                            style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${brief.minutes}m',
                      style: TypeScale.bodySmall.copyWith(color: InkPalette.dim),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _missing(BuildContext context, String what) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ScreenHeader(
          eyebrow: 'Train',
          title: '$what not found',
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        const Panel(
          child: Text(
            'This entry is not in the bundled curriculum.',
            style: TypeScale.body,
          ),
        ),
      ],
    );
  }
}

class BriefScreen extends StatefulWidget {
  final AppState state;
  final NavController nav;
  final String chapterId;
  final String briefId;
  const BriefScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.chapterId,
    required this.briefId,
  });

  @override
  State<BriefScreen> createState() => _BriefScreenState();
}

class _BriefScreenState extends State<BriefScreen> {
  late final TextEditingController _note;

  String get _key => '${widget.chapterId}/${widget.briefId}';

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: widget.state.notes[_key] ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _openReference(String url) async {
    final ok = await PlatformBridge.openUrl(url);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app on this device can open that link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final nav = widget.nav;
    final content = state.content!;
    final chapter = content.chapterById(widget.chapterId);
    final brief = content.briefByKey(_key);
    if (chapter == null || brief == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ScreenHeader(
            eyebrow: 'Train',
            title: 'Brief not found',
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          ),
        ],
      );
    }
    final isDone = state.completedBriefs.contains(brief.key);
    final bookmarked = state.bookmarks.contains(brief.key);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: '${chapter.code} · ${chapter.title} · ${brief.minutes} min',
          title: brief.title,
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Row(
          children: [
            GhostButton(
              label: bookmarked ? '★ Bookmarked' : '☆ Bookmark',
              reduceMotion: state.reduceMotion,
              onTap: () => state.toggleBookmark(brief.key),
            ),
            const SizedBox(width: 10),
            if (isDone)
              Text(
                '✓ COMPLETE',
                style: TypeScale.label.copyWith(color: InkPalette.soft),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          brief.summary,
          style: TypeScale.bodyLarge.copyWith(color: InkPalette.soft),
        ),
        const SizedBox(height: 20),
        for (final block in brief.blocks) ...[
          _BlockView(block: block),
          const SizedBox(height: 16),
        ],
        _BriefSection(
          title: 'Outcomes',
          items: brief.outcomes,
        ),
        _BriefSection(title: 'How to', items: brief.howTo),
        _BriefSection(title: 'Best practices', items: brief.bestPractices),
        _BriefSection(
          title: 'Cautions',
          items: brief.cautions,
          accent: InkPalette.warning,
        ),
        if (brief.references.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Eyebrow('References — verify yourself'),
          const SizedBox(height: 10),
          for (final ref in brief.references)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                reduceMotion: state.reduceMotion,
                semanticLabel: ref.title,
                onTap: () => _openReference(ref.url),
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ref.title, style: TypeScale.title),
                      if (ref.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          ref.note,
                          style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        ref.url,
                        style: TypeScale.bodySmall.copyWith(color: InkPalette.dim),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
        const SizedBox(height: 10),
        const Eyebrow('Private note — this device only'),
        const SizedBox(height: 8),
        TextField(
          controller: _note,
          style: TypeScale.body,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'One line for future you. Never shared, never on your certificate.',
          ),
        ),
        const SizedBox(height: 10),
        GhostButton(
          label: 'Save note',
          reduceMotion: state.reduceMotion,
          onTap: () {
            state.setNote(brief.key, _note.text);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Note saved on this device.')),
            );
          },
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: isDone ? 'Brief complete — open hub' : 'Mark complete',
          reduceMotion: state.reduceMotion,
          onTap: () {
            state.markBriefComplete(brief.key);
            state.setLastPosition(brief.key);
            nav.openHub(chapter.id, brief.id);
          },
        ),
      ],
    );
  }
}

class _BriefSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final Color accent;
  const _BriefSection({
    required this.title,
    required this.items,
    this.accent = InkPalette.soft,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(title, color: accent),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('▸ ', style: TypeScale.body.copyWith(color: InkPalette.mid)),
                  Expanded(
                    child: Text(
                      item,
                      style: TypeScale.body.copyWith(color: InkPalette.soft),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BlockView extends StatelessWidget {
  final BriefBlock block;
  const _BlockView({required this.block});

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case 'heading':
        return Text(
          block.glyph.isEmpty ? block.text : '${block.glyph} ${block.text}',
          style: TypeScale.headlineSmall,
        );
      case 'bullets':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in block.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('▸ ', style: TypeScale.body.copyWith(color: InkPalette.mid)),
                    Expanded(
                      child: Text(
                        item,
                        style: TypeScale.body.copyWith(color: InkPalette.soft),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case 'numbered':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < block.items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${i + 1}.',
                        style: TypeScale.body.copyWith(color: InkPalette.mid),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        block.items[i],
                        style: TypeScale.body.copyWith(color: InkPalette.soft),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case 'field':
        return Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(block.label),
              const SizedBox(height: 8),
              Text(block.text, style: TypeScale.body.copyWith(color: InkPalette.soft)),
            ],
          ),
        );
      case 'warning':
        return Panel(
          borderColor: InkPalette.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(block.label, color: InkPalette.warning),
              const SizedBox(height: 8),
              Text(block.text, style: TypeScale.body.copyWith(color: InkPalette.soft)),
            ],
          ),
        );
      case 'terminal':
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: InkPalette.voidBlack,
            border: Border.all(color: InkPalette.rule),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in block.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    line,
                    style: TypeScale.bodySmall.copyWith(color: InkPalette.soft),
                  ),
                ),
            ],
          ),
        );
      case 'table':
        return Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var r = 0; r < block.rows.length; r++) ...[
                if (r > 0) const Divider(height: 1, color: InkPalette.hairline),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          block.rows[r].isNotEmpty ? block.rows[r][0] : '',
                          style: TypeScale.body.copyWith(
                            color: InkPalette.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Text(
                          block.rows[r].length > 1 ? block.rows[r][1] : '',
                          style: TypeScale.body.copyWith(color: InkPalette.soft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      default: // para
        return Text(
          block.text,
          style: TypeScale.bodyLarge.copyWith(color: InkPalette.soft),
        );
    }
  }
}

class BriefHubScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final String chapterId;
  final String briefId;
  const BriefHubScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.chapterId,
    required this.briefId,
  });

  @override
  Widget build(BuildContext context) {
    final content = state.content!;
    final chapter = content.chapterById(chapterId);
    final brief = content.briefByKey('$chapterId/$briefId');
    if (chapter == null || brief == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ScreenHeader(
            eyebrow: 'Train',
            title: 'Hub not found',
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          ),
        ],
      );
    }
    final chapterDone = state.chapterComplete(chapter);
    final nextKey = state.nextBriefKey;
    final nextBrief = nextKey == null ? null : content.briefByKey(nextKey);
    final questions = content.practiceQuestions
        .where((q) => q.briefKey == brief.key)
        .length;
    final drills =
        content.scenarios.where((s) => s.briefKey == brief.key).length;
    final cases = content.cases.where((c) => c.briefKey == brief.key).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: '${chapter.code} · Brief complete',
          title: brief.title,
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('✓', style: TypeScale.display),
              const SizedBox(height: 10),
              Text(
                'Brief complete. The next brief is unlocked.',
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 14),
              StatRow(label: 'Questions from this brief', value: '$questions'),
              StatRow(label: 'Drills unlocked', value: '$drills'),
              StatRow(label: 'Linked cases', value: '$cases'),
              StatRow(
                label: 'Chapter progress',
                value:
                    '${state.chapterDoneCount(chapter)} / ${chapter.briefs.length}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (chapterDone)
          PrimaryButton(
            label: 'Chapter summary',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.openChapterHub(chapter.id),
          )
        else if (nextBrief != null)
          PrimaryButton(
            label: 'Next: ${nextBrief.title}',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.openBrief(nextBrief.chapterId, nextBrief.id),
          ),
        const SizedBox(height: 12),
        GhostButton(
          label: 'Back to ${chapter.title}',
          reduceMotion: state.reduceMotion,
          onTap: nav.back,
        ),
      ],
    );
  }
}

class ChapterHubScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final String chapterId;
  const ChapterHubScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.chapterId,
  });

  @override
  Widget build(BuildContext context) {
    final content = state.content!;
    final chapter = content.chapterById(chapterId);
    if (chapter == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ScreenHeader(
            eyebrow: 'Train',
            title: 'Chapter not found',
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          ),
        ],
      );
    }
    final idx = content.chapters.indexWhere((c) => c.id == chapter.id);
    final nextChapter =
        idx >= 0 && idx + 1 < content.chapters.length
            ? content.chapters[idx + 1]
            : null;
    final minutes =
        chapter.briefs.fold<int>(0, (sum, b) => sum + b.minutes);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: '${chapter.code} · Chapter complete',
          title: chapter.title,
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(chapter.glyph, style: TypeScale.display),
              const SizedBox(height: 10),
              Text(
                chapter.tagline,
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 14),
              StatRow(
                label: 'Briefs complete',
                value: '${chapter.briefs.length} / ${chapter.briefs.length}',
              ),
              StatRow(label: 'Training time', value: '$minutes min'),
              StatRow(label: 'Badge', value: 'Earned ✓'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (nextChapter != null && nextChapter.briefs.isNotEmpty)
          PrimaryButton(
            label:
                'Continue: ${nextChapter.code} ${nextChapter.briefs.first.title}',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.openBrief(
              nextChapter.id,
              nextChapter.briefs.first.id,
            ),
          )
        else
          PrimaryButton(
            label: 'Curriculum complete — profile',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.goTab(AppTab.profile),
          ),
        const SizedBox(height: 12),
        GhostButton(
          label: 'Back to ${chapter.title}',
          reduceMotion: state.reduceMotion,
          onTap: nav.back,
        ),
      ],
    );
  }
}
