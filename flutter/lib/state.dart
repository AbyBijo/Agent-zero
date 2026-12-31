import 'package:flutter/foundation.dart';

import 'content.dart';
import 'storage.dart';

/// All Agent-0 state, on-device only. Keys mirror the native
/// DataStore keys 1:1 so the Stage D migration bridge is a straight
/// copy. Nothing here is transmitted; the app holds no INTERNET
/// permission.
class AppState extends ChangeNotifier {
  AppState({Content? content}) : _content = content;

  Content? _content;
  Content? get content => _content;
  set content(Content? value) {
    _content = value;
    notifyListeners();
  }

  StateFile? _store;
  String? lastSaveError;
  String? loadNotice;

  bool onboarded = false;
  final Set<String> completedBriefs = {};
  final Set<String> checkedItems = {};
  final Set<String> bookmarks = {};
  int quizBest = 0;
  int quizRuns = 0;
  int diagScore = 0;
  bool diagTaken = false;
  final Set<String> scenariosDone = {};
  bool reduceMotion = false;
  bool scanlines = true;
  String userName = '';

  /// Display-only. Never gates content, locking, or quiz tiers.
  int? userAge;

  /// Inbuilt avatar id only — no photo, camera, or gallery access.
  String avatarId = '';
  bool tourCompleted = false;
  bool profilePromptDismissed = false;
  String lastPosition = '';
  bool finalExamPassed = false;
  int finalExamDate = 0;

  /// One private note per brief key. Local only; never part of any
  /// certificate or share payload.
  final Map<String, String> notes = {};

  // ── persistence ────────────────────────────────────────────────

  void loadFromDir(String dirPath) {
    _store = StateFile(dirPath);
    final map = _store!.read(onCorrupt: (m) => loadNotice = m);
    _apply(map);
    notifyListeners();
  }

  void _apply(Map<String, dynamic> m) {
    bool b(String k, bool fallback) => m[k] is bool ? m[k] as bool : fallback;
    int i(String k, int fallback) =>
        m[k] is num ? (m[k] as num).toInt() : fallback;
    String s(String k) => m[k]?.toString() ?? '';
    Set<String> setOf(String k) => m[k] is List
        ? (m[k] as List).map((e) => e.toString()).toSet()
        : <String>{};

    onboarded = b('onboarded', false);
    completedBriefs
      ..clear()
      ..addAll(setOf('completed_briefs'));
    checkedItems
      ..clear()
      ..addAll(setOf('checked_items'));
    bookmarks
      ..clear()
      ..addAll(setOf('bookmarks'));
    quizBest = i('quiz_best', 0);
    quizRuns = i('quiz_runs', 0);
    diagScore = i('diag_score', 0);
    diagTaken = b('diag_taken', false);
    scenariosDone
      ..clear()
      ..addAll(setOf('scenarios_done'));
    reduceMotion = b('reduce_motion', false);
    scanlines = b('scanlines', true);
    userName = s('user_name');
    userAge = m['user_age'] is num ? (m['user_age'] as num).toInt() : null;
    avatarId = s('avatar_id');
    tourCompleted = b('tour_completed', false);
    profilePromptDismissed = b('profile_prompt_dismissed', false);
    lastPosition = s('last_position');
    finalExamPassed = b('final_exam_passed', false);
    finalExamDate = i('final_exam_date', 0);
    notes.clear();
    final rawNotes = m['notes'];
    if (rawNotes is Map) {
      rawNotes.forEach((k, v) => notes[k.toString()] = v.toString());
    } else if (rawNotes is String) {
      // Native storage format: "chapterId/briefId<TAB>escaped-note"
      // per line. Parsed here so migrated state reads identically.
      notes.addAll(parseNativeNotes(rawNotes));
    }
  }

  Map<String, dynamic> _toMap() => {
        'onboarded': onboarded,
        'completed_briefs': completedBriefs.toList(),
        'checked_items': checkedItems.toList(),
        'bookmarks': bookmarks.toList(),
        'quiz_best': quizBest,
        'quiz_runs': quizRuns,
        'diag_score': diagScore,
        'diag_taken': diagTaken,
        'scenarios_done': scenariosDone.toList(),
        'reduce_motion': reduceMotion,
        'scanlines': scanlines,
        'user_name': userName,
        if (userAge != null) 'user_age': userAge,
        'avatar_id': avatarId,
        'tour_completed': tourCompleted,
        'profile_prompt_dismissed': profilePromptDismissed,
        'last_position': lastPosition,
        'final_exam_passed': finalExamPassed,
        'final_exam_date': finalExamDate,
        'notes': notes,
      };

  /// Write-through, synchronous. Failures are recorded in
  /// [lastSaveError] and surfaced by the UI — never swallowed.
  void _save() {
    final store = _store;
    if (store == null) return;
    try {
      store.write(_toMap());
      lastSaveError = null;
    } catch (e) {
      lastSaveError = 'Could not save on this device: $e';
    }
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ── mutations ──────────────────────────────────────────────────

  void setOnboarded(bool value) {
    onboarded = value;
    _changed();
  }

  void markBriefComplete(String key) {
    if (completedBriefs.add(key)) _changed();
  }

  void toggleBriefComplete(String key) {
    if (!completedBriefs.remove(key)) completedBriefs.add(key);
    _changed();
  }

  void toggleCheckItem(String key) {
    if (!checkedItems.remove(key)) checkedItems.add(key);
    _changed();
  }

  void resetChecklist(String groupId) {
    checkedItems.removeWhere((k) => k.startsWith('$groupId/'));
    _changed();
  }

  void toggleBookmark(String key) {
    if (!bookmarks.remove(key)) bookmarks.add(key);
    _changed();
  }

  void recordQuiz(int score) {
    if (score > quizBest) quizBest = score;
    quizRuns += 1;
    _changed();
  }

  void recordDiagnostic(int score) {
    diagScore = score;
    diagTaken = true;
    _changed();
  }

  void markScenarioDone(String id) {
    if (scenariosDone.add(id)) _changed();
  }

  void setReduceMotion(bool value) {
    reduceMotion = value;
    _changed();
  }

  void setScanlines(bool value) {
    scanlines = value;
    _changed();
  }

  void setUserName(String value) {
    userName = value.trim();
    _changed();
  }

  void setUserAge(int? value) {
    userAge = value;
    _changed();
  }

  void setAvatarId(String value) {
    avatarId = value.trim();
    _changed();
  }

  void setTourCompleted(bool value) {
    tourCompleted = value;
    _changed();
  }

  void setProfilePromptDismissed(bool value) {
    profilePromptDismissed = value;
    _changed();
  }

  void setLastPosition(String value) {
    lastPosition = value.trim();
    _changed();
  }

  void setFinalExamPassed(int dateMillis) {
    finalExamPassed = true;
    finalExamDate = dateMillis;
    _changed();
  }

  /// Save a note for one brief; a blank note deletes it.
  void setNote(String key, String text) {
    if (text.trim().isEmpty) {
      notes.remove(key);
    } else {
      notes[key] = text;
    }
    _changed();
  }

  /// Full local wipe — the app's own "burn" function.
  void wipeAll() {
    onboarded = false;
    completedBriefs.clear();
    checkedItems.clear();
    bookmarks.clear();
    quizBest = 0;
    quizRuns = 0;
    diagScore = 0;
    diagTaken = false;
    scenariosDone.clear();
    reduceMotion = false;
    scanlines = true;
    userName = '';
    userAge = null;
    avatarId = '';
    tourCompleted = false;
    profilePromptDismissed = false;
    lastPosition = '';
    finalExamPassed = false;
    finalExamDate = 0;
    notes.clear();
    _store?.delete();
    _changed();
  }

  // ── progression (mirrors native Progression.kt + AppViewModel) ──

  List<String> get orderedKeys => _content?.orderedKeys ?? const [];

  bool isBriefDone(String chapterId, String briefId) =>
      completedBriefs.contains('$chapterId/$briefId');

  String? prerequisiteFor(String key) {
    final keys = orderedKeys;
    final i = keys.indexOf(key);
    return i > 0 ? keys[i - 1] : null;
  }

  bool isUnlocked(String key) {
    if (!orderedKeys.contains(key)) return false;
    final pre = prerequisiteFor(key);
    return pre == null || completedBriefs.contains(pre);
  }

  /// Completed briefs are never re-locked, even when progress is
  /// non-sequential (migration).
  bool isAccessible(String key) =>
      completedBriefs.contains(key) || isUnlocked(key);

  String? get nextBriefKey {
    for (final k in orderedKeys) {
      if (!completedBriefs.contains(k)) return k;
    }
    return null;
  }

  double get briefFraction {
    final total = _content?.totalBriefs ?? 0;
    return total == 0 ? 0 : completedBriefs.length / total;
  }

  double get checklistFraction {
    final total = _content?.totalChecklistItems ?? 0;
    return total == 0 ? 0 : checkedItems.length / total;
  }

  double get scenarioFraction {
    final total = _content?.scenarios.length ?? 0;
    return total == 0 ? 0 : scenariosDone.length / total;
  }

  double get diagFraction {
    final max = _content?.diagnosticMaxScore ?? 0;
    return max == 0 ? 0 : diagScore / max;
  }

  /// Overall clearance 0..1, weighted toward reading the material.
  double get clearance {
    final v = briefFraction * 0.5 +
        checklistFraction * 0.2 +
        scenarioFraction * 0.15 +
        diagFraction * 0.15;
    return v.clamp(0.0, 1.0);
  }

  String get rank {
    final c = clearance;
    if (c >= 0.95) return 'AGENT-0';
    if (c >= 0.75) return 'OPERATIVE';
    if (c >= 0.5) return 'FIELD AGENT';
    if (c >= 0.25) return 'TRAINEE';
    if (c > 0) return 'RECRUIT';
    return 'UNCLEARED';
  }

  /// Final exam gate: ALL briefs complete AND at least 35% of
  /// drills done (119 of 338, rounded up).
  int get drillsRequiredForExam {
    final total = _content?.scenarios.length ?? 0;
    return (total * 35 + 99) ~/ 100;
  }

  int get examDrillsRemaining {
    final remaining = drillsRequiredForExam - scenariosDone.length;
    return remaining < 0 ? 0 : remaining;
  }

  bool get allBriefsComplete =>
      orderedKeys.isNotEmpty &&
      orderedKeys.every(completedBriefs.contains);

  bool get examUnlocked => allBriefsComplete && examDrillsRemaining == 0;

  /// Certificate gate: every brief complete AND final exam passed.
  bool get certificateUnlocked => allBriefsComplete && finalExamPassed;

  int get briefsRemaining =>
      orderedKeys.where((k) => !completedBriefs.contains(k)).length;

  bool chapterComplete(Chapter chapter) =>
      chapter.briefs.isNotEmpty &&
      chapter.briefs.every((b) => completedBriefs.contains(b.key));

  int chapterDoneCount(Chapter chapter) =>
      chapter.briefs.where((b) => completedBriefs.contains(b.key)).length;
}

/// Parses the native notes storage format:
/// one "chapterId/briefId<TAB>escaped-note" line per brief.
Map<String, String> parseNativeNotes(String raw) {
  final map = <String, String>{};
  if (raw.trim().isEmpty) return map;
  for (final line in raw.split('\n')) {
    final tab = line.indexOf('\t');
    if (tab > 0) {
      map[line.substring(0, tab)] = _unescapeNote(line.substring(tab + 1));
    }
  }
  return map;
}

String _unescapeNote(String text) {
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (c == '\\' && i + 1 < text.length) {
      final n = text[i + 1];
      switch (n) {
        case 'n':
          out.write('\n');
        case 'r':
          out.write('\r');
        case 't':
          out.write('\t');
        case '\\':
          out.write('\\');
        default:
          out.write(c);
          out.write(n);
      }
      i += 2;
    } else {
      out.write(c);
      i += 1;
    }
  }
  return out.toString();
}
