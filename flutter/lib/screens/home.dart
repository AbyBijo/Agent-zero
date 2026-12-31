import 'package:flutter/material.dart';

import '../content.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'boot_onboarding.dart';

/// ASCII clearance bar, as the native app draws it.
class AsciiBar extends StatelessWidget {
  final double fraction;
  final int cells;
  const AsciiBar({super.key, required this.fraction, this.cells = 24});

  @override
  Widget build(BuildContext context) {
    final filled = (fraction.clamp(0.0, 1.0) * cells).round();
    return Text(
      '▰' * filled + '▱' * (cells - filled),
      style: TypeScale.body.copyWith(color: InkPalette.soft, letterSpacing: 1),
      maxLines: 1,
      softWrap: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const HomeScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final content = state.content!;
    final nextKey = state.nextBriefKey;
    final nextBrief = nextKey == null ? null : content.briefByKey(nextKey);
    final nextChapter =
        nextBrief == null ? null : content.chapterById(nextBrief.chapterId);
    final pct = (state.clearance * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Reveal(
          reduceMotion: state.reduceMotion,
          child: Row(
            children: [
              const SigilMark(size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.userName.isEmpty
                          ? 'Welcome, Recruit'
                          : 'Welcome, ${state.userName}',
                      style: TypeScale.headlineSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Eyebrow('Base'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          index: 1,
          reduceMotion: state.reduceMotion,
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: Eyebrow('Clearance')),
                    Text(
                      '$pct%',
                      style: TypeScale.headlineSmall,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AsciiBar(fraction: state.clearance),
                const SizedBox(height: 10),
                StatRow(label: 'Rank', value: state.rank),
                StatRow(
                  label: 'Briefs complete',
                  value:
                      '${state.completedBriefs.length} / ${content.totalBriefs}',
                ),
                StatRow(
                  label: 'Drills complete',
                  value:
                      '${state.scenariosDone.length} / ${content.scenarios.length}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 2,
          reduceMotion: state.reduceMotion,
          child: nextBrief == null
              ? Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Curriculum complete'),
                      const SizedBox(height: 8),
                      Text(
                        state.certificateUnlocked
                            ? 'Every brief is complete and the final exam is passed. Your certificate waits on your profile.'
                            : 'Every brief is complete. The final exam and certificate wait on your profile.',
                        style: TypeScale.body.copyWith(color: InkPalette.soft),
                      ),
                    ],
                  ),
                )
              : Pressable(
                  reduceMotion: state.reduceMotion,
                  semanticLabel: 'Continue: ${nextBrief.title}',
                  onTap: () =>
                      nav.openBrief(nextBrief.chapterId, nextBrief.id),
                  child: Panel(
                    borderColor: InkPalette.rule,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(
                          'Continue · ${nextChapter?.code ?? ''} ${nextChapter?.title ?? ''}',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          nextBrief.title,
                          style: TypeScale.headlineSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          nextBrief.summary,
                          style: TypeScale.body.copyWith(color: InkPalette.mid),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${nextBrief.minutes} MIN  ▸',
                          style: TypeScale.label.copyWith(color: InkPalette.soft),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 3,
          reduceMotion: state.reduceMotion,
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Rule 01'),
                const SizedBox(height: 8),
                Text(
                  "You don't talk about this.",
                  style: TypeScale.title.copyWith(color: InkPalette.soft),
                ),
              ],
            ),
          ),
        ),
        if (state.lastSaveError != null) ...[
          const SizedBox(height: 16),
          Panel(
            borderColor: InkPalette.warning,
            child: Text(
              state.lastSaveError!,
              style: TypeScale.body.copyWith(color: InkPalette.warning),
            ),
          ),
        ],
        if (state.loadNotice != null) ...[
          const SizedBox(height: 16),
          Panel(
            borderColor: InkPalette.warning,
            child: Text(
              state.loadNotice!,
              style: TypeScale.body.copyWith(color: InkPalette.warning),
            ),
          ),
        ],
      ],
    );
  }
}

/// Section index panel: real counts, honest structure. Entries
/// navigate to their section routes.
class SectionEntry extends StatelessWidget {
  final String glyph;
  final String title;
  final String detail;
  final VoidCallback onTap;
  final bool reduceMotion;

  const SectionEntry({
    super.key,
    required this.glyph,
    required this.title,
    required this.detail,
    required this.onTap,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      reduceMotion: reduceMotion,
      semanticLabel: title,
      child: Panel(
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                glyph,
                style: TypeScale.headlineSmall.copyWith(color: InkPalette.soft),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TypeScale.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('▸', style: TypeScale.body.copyWith(color: InkPalette.dim)),
          ],
        ),
      ),
    );
  }
}

class DrillsScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const DrillsScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final c = state.content!;
    final servable = c.servablePractice(state.completedBriefs).length;
    final entries = <Widget>[
      SectionEntry(
        glyph: '⌗',
        title: 'Scenario drills',
        detail:
            '${state.scenariosDone.length} / ${c.scenarios.length} complete · branching decisions under pressure',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.scenarios)),
      ),
      SectionEntry(
        glyph: '?',
        title: 'Quiz',
        detail: state.completedBriefs.isEmpty
            ? 'Questions unlock with the briefs they belong to'
            : '$servable questions unlocked · best ${state.quizBest} · ${state.quizRuns} runs',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.quiz)),
      ),
      SectionEntry(
        glyph: '☑',
        title: 'Checklists',
        detail:
            '${state.checkedItems.length} / ${c.totalChecklistItems} items checked across ${c.checklists.length} routines',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.checklists)),
      ),
      SectionEntry(
        glyph: '◐',
        title: 'Self-diagnostic',
        detail: state.diagTaken
            ? 'Last score ${state.diagScore} / ${c.diagnosticMaxScore}'
            : '${c.diagnosticItems.length} questions · score your actual posture',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.diagnostic)),
      ),
      SectionEntry(
        glyph: '⚠',
        title: 'Risk register',
        detail: 'Name what you protect, from whom, and at what cost',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.risk)),
      ),
      SectionEntry(
        glyph: '⚿',
        title: 'Password lab',
        detail: 'Entropy, passphrases, and manager hygiene',
        reduceMotion: state.reduceMotion,
        onTap: () => nav.push(const AppRoute(RouteKind.passwordLab)),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const ScreenHeader(eyebrow: 'Drills', title: 'Train under pressure'),
        for (var i = 0; i < entries.length; i++) ...[
          Reveal(index: i, reduceMotion: state.reduceMotion, child: entries[i]),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class IntelScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const IntelScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final c = state.content!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const ScreenHeader(eyebrow: 'Intel', title: 'Evidence and tools'),
        Reveal(
          reduceMotion: state.reduceMotion,
          child: SectionEntry(
            glyph: '▤',
            title: 'Case archive',
            detail:
                '${c.cases.length} documented cases, each reduced to what a defender changes tomorrow',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.push(const AppRoute(RouteKind.cases)),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 1,
          reduceMotion: state.reduceMotion,
          child: SectionEntry(
            glyph: '⚒',
            title: 'Resources',
            detail:
                '${c.resources.length} vetted tools, books, and organisations with trade-offs',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.push(const AppRoute(RouteKind.resources)),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 2,
          reduceMotion: state.reduceMotion,
          child: SectionEntry(
            glyph: '⌕',
            title: 'Search',
            detail: 'Find any brief, case, or resource in the program',
            reduceMotion: state.reduceMotion,
            onTap: () => nav.push(const AppRoute(RouteKind.search)),
          ),
        ),
      ],
    );
  }
}

/// Honest placeholder for section routes whose full slice lands in
/// Stage C. Shows the real section name and counts, back works,
/// nothing pretends to function.
class SectionPlaceholderScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final String eyebrow;
  final String title;
  final String detail;

  const SectionPlaceholderScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.eyebrow,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ScreenHeader(
          eyebrow: eyebrow,
          title: title,
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Panel(
          child: Text(detail, style: TypeScale.body.copyWith(color: InkPalette.soft)),
        ),
      ],
    );
  }
}
