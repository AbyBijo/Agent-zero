import 'package:flutter/material.dart';

import 'theme.dart';

/// Hand-rolled flat navigation stack.
///
/// The v2.0.1 native bug — system back replaying accumulated
/// history in reverse — is designed out here: opening a brief
/// flattens the stack to [tab root, brief], back from a brief,
/// hub, or chapter hub lands on that brief's chapter page, tour
/// steps move flat, and closing the tour returns to exactly home.
/// System back can never replay history because history is never
/// accumulated.
enum AppTab { base, train, drills, intel, profile }

extension AppTabInfo on AppTab {
  String get label => switch (this) {
        AppTab.base => 'Base',
        AppTab.train => 'Train',
        AppTab.drills => 'Drills',
        AppTab.intel => 'Intel',
        AppTab.profile => 'Profile',
      };

  String get glyph => switch (this) {
        AppTab.base => '◉',
        AppTab.train => '☰',
        AppTab.drills => '⌗',
        AppTab.intel => '◱',
        AppTab.profile => '◎',
      };
}

enum RouteKind {
  tab,
  chapter,
  brief,
  hub,
  chapterHub,
  settings,
  about,
  aboutDeveloper,
  search,
  quiz,
  scenarios,
  scenario,
  checklists,
  diagnostic,
  risk,
  passwordLab,
  cases,
  caseDetail,
  resources,
  finalExam,
  certificate,
}

class AppRoute {
  final RouteKind kind;
  final String? chapterId;
  final String? briefId;
  final String? scenarioId;
  final String? caseId;

  const AppRoute(
    this.kind, {
    this.chapterId,
    this.briefId,
    this.scenarioId,
    this.caseId,
  });

  const AppRoute.tab() : this(RouteKind.tab);
  const AppRoute.chapter(String id)
      : this(RouteKind.chapter, chapterId: id);
  const AppRoute.brief(String chapterId, String briefId)
      : this(RouteKind.brief, chapterId: chapterId, briefId: briefId);
  const AppRoute.hub(String chapterId, String briefId)
      : this(RouteKind.hub, chapterId: chapterId, briefId: briefId);
  const AppRoute.chapterHub(String id)
      : this(RouteKind.chapterHub, chapterId: id);

  bool get isBriefFamily =>
      kind == RouteKind.brief ||
      kind == RouteKind.hub ||
      kind == RouteKind.chapterHub;

  @override
  bool operator ==(Object other) =>
      other is AppRoute &&
      other.kind == kind &&
      other.chapterId == chapterId &&
      other.briefId == briefId &&
      other.scenarioId == scenarioId &&
      other.caseId == caseId;

  @override
  int get hashCode =>
      Object.hash(kind, chapterId, briefId, scenarioId, caseId);
}

class TourStep {
  final String page;
  final String title;
  final String text;
  final AppTab tab;
  final AppRoute? route;
  final bool firstBrief;

  const TourStep({
    required this.page,
    required this.title,
    required this.text,
    required this.tab,
    this.route,
    this.firstBrief = false,
  });
}

/// The 9-step guided tour, copy ported from the native app.
const List<TourStep> kTourSteps = [
  TourStep(
    page: 'Base',
    title: 'Home',
    text:
        'Your dashboard. Continue where you left off, see your progress, and reach every section from here.',
    tab: AppTab.base,
  ),
  TourStep(
    page: 'Train',
    title: 'Curriculum',
    text:
        'Chapters and briefs, in order. A brief unlocks only when the previous brief is completed.',
    tab: AppTab.train,
  ),
  TourStep(
    page: 'Train',
    title: 'A brief',
    text:
        'Read the lesson, then mark it as read. At the bottom you can also write a private note for this brief.',
    tab: AppTab.train,
    firstBrief: true,
  ),
  TourStep(
    page: 'Drills',
    title: 'Drills',
    text:
        'Scenario drills, quizzes, checklists, and the diagnostic. Drills and questions unlock with the briefs they belong to.',
    tab: AppTab.drills,
  ),
  TourStep(
    page: 'Intel',
    title: 'Cases',
    text:
        'Real, documented case archives, and the vetted resources index. Cases linked to a brief unlock with that brief.',
    tab: AppTab.intel,
    route: AppRoute(RouteKind.cases),
  ),
  TourStep(
    page: 'Intel',
    title: 'Resources',
    text:
        "Tools, forums, and other resources, listed by category with their trade-offs. Nothing here is fetched live — it is bundled text.",
    tab: AppTab.intel,
    route: AppRoute(RouteKind.resources),
  ),
  TourStep(
    page: 'Profile',
    title: 'Profile',
    text:
        'Your name, age (display only), avatar, progress, bookmarks, notes, badges, and, at the end, your certificate when every brief is complete.',
    tab: AppTab.profile,
  ),
  TourStep(
    page: 'Settings',
    title: 'Settings',
    text:
        'Name, age, avatar, display and motion, local data, and the About and About Developer pages.',
    tab: AppTab.profile,
    route: AppRoute(RouteKind.settings),
  ),
  TourStep(
    page: 'Rule 1',
    title: 'The only Rule',
    text:
        "You don't talk about this. Everything else in the app is a practice, a checklist, or a caution — not another rule.",
    tab: AppTab.profile,
    route: AppRoute(RouteKind.about),
  ),
];

class NavController extends ChangeNotifier {
  AppTab tab = AppTab.base;
  List<AppRoute> stack = const [AppRoute.tab()];

  /// Null when the tour is closed.
  int? tourStep;

  AppRoute get current => stack.last;
  bool get tourOpen => tourStep != null;
  bool get atTabRoot => stack.length == 1;

  void _set(AppTab nextTab, List<AppRoute> nextStack) {
    tab = nextTab;
    stack = List.unmodifiable(nextStack);
    notifyListeners();
  }

  void goTab(AppTab next) {
    tourStep = null;
    _set(next, const [AppRoute.tab()]);
  }

  void openChapter(String chapterId) {
    _set(AppTab.train, [const AppRoute.tab(), AppRoute.chapter(chapterId)]);
  }

  /// Flat: whatever was open before is replaced, never accumulated.
  void openBrief(String chapterId, String briefId) {
    _set(AppTab.train, [
      const AppRoute.tab(),
      AppRoute.brief(chapterId, briefId),
    ]);
  }

  void openHub(String chapterId, String briefId) {
    _set(AppTab.train, [
      const AppRoute.tab(),
      AppRoute.hub(chapterId, briefId),
    ]);
  }

  void openChapterHub(String chapterId) {
    _set(AppTab.train, [
      const AppRoute.tab(),
      AppRoute.chapterHub(chapterId),
    ]);
  }

  /// Ordinary push for section pages (settings, about, cases…).
  /// Depth stays shallow because tab switches and brief opens
  /// always flatten first.
  void push(AppRoute route) {
    _set(tab, [...stack, route]);
  }

  void replaceTop(AppRoute route) {
    _set(tab, [...stack.take(stack.length - 1), route]);
  }

  /// The one back action, shared by the header arrow and system
  /// back. Returns false only at a tab root with the tour closed,
  /// where the system may exit the app.
  bool back() {
    if (tourOpen) {
      closeTour();
      return true;
    }
    final top = current;
    if (top.isBriefFamily && top.chapterId != null) {
      _set(AppTab.train, [
        const AppRoute.tab(),
        AppRoute.chapter(top.chapterId!),
      ]);
      return true;
    }
    if (stack.length > 1) {
      _set(tab, stack.take(stack.length - 1).toList());
      return true;
    }
    return false;
  }

  // ── tour ───────────────────────────────────────────────────────

  void openTour({required String firstChapterId, required String firstBriefId}) {
    tourStep = 0;
    _applyTourStep(firstChapterId, firstBriefId);
  }

  /// Advances flat to the next step. Returns true when the tour
  /// finished (caller marks it completed).
  bool nextTourStep({
    required String firstChapterId,
    required String firstBriefId,
  }) {
    final step = tourStep;
    if (step == null) return false;
    if (step >= kTourSteps.length - 1) {
      closeTour();
      return true;
    }
    tourStep = step + 1;
    _applyTourStep(firstChapterId, firstBriefId);
    return false;
  }

  void _applyTourStep(String firstChapterId, String firstBriefId) {
    final step = kTourSteps[tourStep!];
    if (step.firstBrief) {
      _set(AppTab.train, [
        const AppRoute.tab(),
        AppRoute.brief(firstChapterId, firstBriefId),
      ]);
    } else if (step.route != null) {
      _set(step.tab, [const AppRoute.tab(), step.route!]);
    } else {
      _set(step.tab, const [AppRoute.tab()]);
    }
  }

  /// Closing the tour returns to exactly home — never to wherever
  /// the tour happened to wander.
  void closeTour() {
    tourStep = null;
    _set(AppTab.base, const [AppRoute.tab()]);
  }
}

/// Scroll to top without the zero-duration trap: reduced motion (or
/// a detached controller) jumps instantly; otherwise a normal
/// eased animation. Never animateTo with Duration.zero.
void scrollToTop(ScrollController controller, {required bool reduceMotion}) {
  if (!controller.hasClients) return;
  if (reduceMotion) {
    controller.jumpTo(0);
  } else {
    controller.animateTo(0, duration: Motion.normal, curve: Motion.decode);
  }
}
