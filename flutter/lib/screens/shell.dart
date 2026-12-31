import 'package:flutter/material.dart';

import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'intel.dart';
import 'profile_settings.dart';
import 'train.dart';

/// App shell: five tabs, flat stack, tour overlay. System back and
/// the header arrow run the same NavController.back() action.
class ShellScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const ShellScreen({super.key, required this.state, required this.nav});

  void _replayTour() {
    final content = state.content!;
    final firstChapter = content.chapters.first;
    nav.openTour(
      firstChapterId: firstChapter.id,
      firstBriefId: firstChapter.briefs.first.id,
    );
  }

  Widget _body(BuildContext context) {
    final route = nav.current;
    switch (route.kind) {
      case RouteKind.tab:
        return switch (nav.tab) {
          AppTab.base => HomeScreen(state: state, nav: nav),
          AppTab.train => ChaptersScreen(state: state, nav: nav),
          AppTab.drills => DrillsScreen(state: state, nav: nav),
          AppTab.intel => IntelScreen(state: state, nav: nav),
          AppTab.profile => ProfileScreen(
              state: state,
              nav: nav,
              onReplayTour: _replayTour,
            ),
        };
      case RouteKind.chapter:
        return ChapterDetailScreen(
          state: state,
          nav: nav,
          chapterId: route.chapterId ?? '',
        );
      case RouteKind.brief:
        return BriefScreen(
          state: state,
          nav: nav,
          chapterId: route.chapterId ?? '',
          briefId: route.briefId ?? '',
        );
      case RouteKind.hub:
        return BriefHubScreen(
          state: state,
          nav: nav,
          chapterId: route.chapterId ?? '',
          briefId: route.briefId ?? '',
        );
      case RouteKind.chapterHub:
        return ChapterHubScreen(
          state: state,
          nav: nav,
          chapterId: route.chapterId ?? '',
        );
      case RouteKind.settings:
        return SettingsScreen(
          state: state,
          nav: nav,
          onReplayTour: _replayTour,
        );
      case RouteKind.about:
        return AboutScreen(state: state, nav: nav);
      case RouteKind.aboutDeveloper:
        return AboutDeveloperScreen(state: state, nav: nav);
      case RouteKind.cases:
        return CasesScreen(state: state, nav: nav);
      case RouteKind.caseDetail:
        return CaseDetailScreen(
          state: state,
          nav: nav,
          caseId: route.caseId ?? '',
        );
      case RouteKind.resources:
        return ResourcesScreen(state: state, nav: nav);
      case RouteKind.search:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Intel',
          title: 'Search',
          detail:
              'Search across briefs, cases, and resources lands with the next build slice.',
        );
      case RouteKind.quiz:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Quiz',
          detail:
              '${state.content!.servablePractice(state.completedBriefs).length} questions are unlocked by your completed briefs. The quiz runner lands with the next build slice.',
        );
      case RouteKind.scenarios:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Scenario drills',
          detail:
              '${state.content!.scenarios.length} branching drills are bundled. The drill runner lands with the next build slice.',
        );
      case RouteKind.scenario:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Scenario',
          detail: 'The drill runner lands with the next build slice.',
        );
      case RouteKind.checklists:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Checklists',
          detail:
              '${state.content!.checklists.length} routines, ${state.content!.totalChecklistItems} items. The checklist runner lands with the next build slice.',
        );
      case RouteKind.diagnostic:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Self-diagnostic',
          detail:
              '${state.content!.diagnosticItems.length} questions, max score ${state.content!.diagnosticMaxScore}. The diagnostic runner lands with the next build slice.',
        );
      case RouteKind.risk:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Risk register',
          detail: 'The risk register lands with the next build slice.',
        );
      case RouteKind.passwordLab:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Drills',
          title: 'Password lab',
          detail: 'The password lab lands with the next build slice.',
        );
      case RouteKind.finalExam:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Profile',
          title: 'Final exam',
          detail:
              '100 questions, 30 minutes, pass mark 70. The exam runner lands with the next build slice.',
        );
      case RouteKind.certificate:
        return SectionPlaceholderScreen(
          state: state,
          nav: nav,
          eyebrow: 'Profile',
          title: 'Certificate',
          detail:
              'Your Agent Zero OPSEC Course certificate, with PNG/PDF export, lands with the next build slice.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([state, nav]),
      builder: (context, _) {
        return PopScope(
          // Only a tab root with the tour closed may exit. Every
          // other back runs the flat-stack action.
          canPop: nav.atTabRoot && !nav.tourOpen,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            nav.back();
          },
          child: AgentScaffold(
            scanlines: state.scanlines,
            bottomBar: _TerminalBottomBar(
              tab: nav.tab,
              reduceMotion: state.reduceMotion,
              onSelect: nav.goTab,
            ),
            child: Stack(
              children: [
                AnimatedSwitcher(
                  duration:
                      state.reduceMotion ? Duration.zero : Motion.normal,
                  switchInCurve: Motion.decode,
                  switchOutCurve: Motion.snap,
                  transitionBuilder: (child, animation) {
                    if (state.reduceMotion) {
                      return FadeTransition(opacity: animation, child: child);
                    }
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(
                      '${nav.tab.name}/${nav.current.kind.name}/'
                      '${nav.current.chapterId}/${nav.current.briefId}/'
                      '${nav.current.caseId}/${nav.current.scenarioId}',
                    ),
                    child: _body(context),
                  ),
                ),
                if (nav.tourOpen)
                  _TourOverlay(state: state, nav: nav),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TerminalBottomBar extends StatelessWidget {
  final AppTab tab;
  final bool reduceMotion;
  final ValueChanged<AppTab> onSelect;

  const _TerminalBottomBar({
    required this.tab,
    required this.reduceMotion,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: InkPalette.voidBlack,
        border: Border(top: BorderSide(color: InkPalette.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final t in AppTab.values)
              Expanded(
                child: Pressable(
                  reduceMotion: reduceMotion,
                  semanticLabel: t.label,
                  onTap: () => onSelect(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: t == tab ? InkPalette.white : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          t.glyph,
                          style: TextStyle(
                            fontFamily: TypeScale.family,
                            fontSize: 17,
                            color: t == tab ? InkPalette.white : InkPalette.dim,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t.label.toUpperCase(),
                          style: TypeScale.label.copyWith(
                            color: t == tab ? InkPalette.white : InkPalette.dim,
                            fontSize: 9,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Guided tour overlay: 9 steps over the real pages. Steps move
/// flat; Skip and system back close to exactly home; finishing
/// marks the tour completed.
class _TourOverlay extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const _TourOverlay({required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final index = nav.tourStep ?? 0;
    final step = kTourSteps[index];
    final last = index == kTourSteps.length - 1;
    final firstChapter = state.content!.chapters.first;

    void advance() {
      final finished = nav.nextTourStep(
        firstChapterId: firstChapter.id,
        firstBriefId: firstChapter.briefs.first.id,
      );
      if (finished) state.setTourCompleted(true);
    }

    void skip() {
      state.setTourCompleted(true);
      nav.closeTour();
    }

    return Positioned.fill(
      child: Container(
        color: const Color(0xB3000000),
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 84),
            child: Panel(
              borderColor: InkPalette.rule,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Eyebrow(
                          'Tour · ${step.page} · ${index + 1}/${kTourSteps.length}',
                        ),
                      ),
                      Pressable(
                        reduceMotion: state.reduceMotion,
                        semanticLabel: 'Skip tour',
                        onTap: skip,
                        child: Text(
                          'SKIP',
                          style: TypeScale.label.copyWith(color: InkPalette.mid),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(step.title, style: TypeScale.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    step.text,
                    style: TypeScale.body.copyWith(color: InkPalette.soft),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: last ? 'Finish' : 'Next',
                    reduceMotion: state.reduceMotion,
                    onTap: advance,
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
