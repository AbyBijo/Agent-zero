import 'dart:io';

import 'package:agent0/content.dart';
import 'package:agent0/state.dart';
import 'package:flutter_test/flutter_test.dart';

Content syntheticContent() {
  Brief brief(String chapter, String id) => Brief(
        chapterId: chapter,
        id: id,
        title: 'Brief $id',
        glyph: '▸',
        summary: 'Summary $id',
        minutes: 4,
        blocks: const [],
        references: const [],
        outcomes: const [],
        howTo: const [],
        bestPractices: const [],
        cautions: const [],
      );
  return Content(
    chapters: [
      Chapter(
        id: 'orientation',
        index: 0,
        code: 'CH-00',
        title: 'Orientation',
        glyph: '◈',
        tier: 'BEGINNER',
        tagline: 'Start here.',
        briefs: [brief('orientation', 'rules'), brief('orientation', 'howto')],
      ),
      Chapter(
        id: 'doctrine',
        index: 1,
        code: 'CH-01',
        title: 'Doctrine',
        glyph: '◆',
        tier: 'BEGINNER',
        tagline: 'The process.',
        briefs: [brief('doctrine', 'origins')],
      ),
    ],
    scenarios: const [],
    cases: const [],
    practiceQuestions: const [
      Question(
        id: 'q1',
        prompt: 'p',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        rationale: 'r',
        briefKey: 'orientation/rules',
        difficulty: 'Foundational',
      ),
      // The known source bug, preserved verbatim: this briefKey
      // does not exist and must never be served.
      Question(
        id: 'bulk-q128',
        prompt: 'p',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        rationale: 'r',
        briefKey: 'fieldcraft/fieldcraft',
        difficulty: 'Advanced',
      ),
    ],
    finalQuestions: const [],
    checklists: const [
      ChecklistGroup('daily', 'Daily', '☑', ['one', 'two']),
    ],
    resources: const [],
    diagnosticItems: const [DiagnosticItem('prompt', 46)],
    diagnosticMaxScore: 46,
    diagnosticGrades: const [],
  );
}

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('agent0-state-test');
  });

  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  AppState freshState() {
    final state = AppState(content: syntheticContent());
    state.loadFromDir(dir.path);
    return state;
  }

  group('progression', () {
    test('first brief unlocked, later briefs locked until predecessor done',
        () {
      final state = freshState();
      expect(state.isAccessible('orientation/rules'), isTrue);
      expect(state.isAccessible('orientation/howto'), isFalse);
      expect(state.isAccessible('doctrine/origins'), isFalse);
      state.markBriefComplete('orientation/rules');
      expect(state.isAccessible('orientation/howto'), isTrue);
      expect(state.isAccessible('doctrine/origins'), isFalse);
      expect(state.nextBriefKey, 'orientation/howto');
    });

    test('completed briefs are never re-locked', () {
      final state = freshState();
      state.markBriefComplete('doctrine/origins');
      expect(state.isAccessible('doctrine/origins'), isTrue);
      expect(state.nextBriefKey, 'orientation/rules');
    });

    test('unknown keys are never accessible', () {
      final state = freshState();
      expect(state.isAccessible('fieldcraft/fieldcraft'), isFalse);
    });
  });

  group('clearance and gates', () {
    test('clearance weights briefs .5, checklists .2, drills .15, diag .15',
        () {
      final state = freshState();
      state.markBriefComplete('orientation/rules');
      state.markBriefComplete('orientation/howto');
      state.markBriefComplete('doctrine/origins');
      expect(state.clearance, closeTo(0.5, 0.0001));
      state.toggleCheckItem('daily/0');
      state.toggleCheckItem('daily/1');
      expect(state.clearance, closeTo(0.7, 0.0001));
      state.recordDiagnostic(46);
      expect(state.clearance, closeTo(0.85, 0.0001));
      expect(state.rank, 'OPERATIVE');
    });

    test('exam gate needs all briefs and 35% of drills', () {
      final state = freshState();
      expect(state.drillsRequiredForExam, 0); // synthetic: no drills
      expect(state.examUnlocked, isFalse);
      state.markBriefComplete('orientation/rules');
      state.markBriefComplete('orientation/howto');
      state.markBriefComplete('doctrine/origins');
      expect(state.examUnlocked, isTrue);
      expect(state.certificateUnlocked, isFalse);
      state.setFinalExamPassed(123456789);
      expect(state.certificateUnlocked, isTrue);
    });
  });

  group('persistence', () {
    test('state round-trips through disk synchronously', () {
      final state = freshState();
      state.setOnboarded(true);
      state.setUserName('Aby');
      state.setUserAge(19);
      state.setAvatarId('penguin');
      state.markBriefComplete('orientation/rules');
      state.setNote('orientation/rules', 'remember this');
      state.setReduceMotion(true);

      final reloaded = freshState();
      expect(reloaded.onboarded, isTrue);
      expect(reloaded.userName, 'Aby');
      expect(reloaded.userAge, 19);
      expect(reloaded.avatarId, 'penguin');
      expect(reloaded.completedBriefs, contains('orientation/rules'));
      expect(reloaded.notes['orientation/rules'], 'remember this');
      expect(reloaded.reduceMotion, isTrue);
    });

    test('wipe clears memory and disk', () {
      final state = freshState();
      state.setOnboarded(true);
      state.markBriefComplete('orientation/rules');
      state.wipeAll();
      final reloaded = freshState();
      expect(reloaded.onboarded, isFalse);
      expect(reloaded.completedBriefs, isEmpty);
    });

    test('corrupt state file is set aside, not crash-looped', () {
      File('${dir.path}/agent0_state.json').writeAsStringSync('not json {');
      final state = freshState();
      expect(state.loadNotice, isNotNull);
      expect(state.onboarded, isFalse);
      final asides = dir
          .listSync()
          .where((f) => f.path.contains('corrupt'))
          .toList();
      expect(asides.length, 1);
    });

    test('native notes format parses (migration shape)', () {
      final notes = parseNativeNotes(
        'orientation/rules\tline one\\nline two\n'
        'doctrine/origins\ttab\\there',
      );
      expect(notes['orientation/rules'], 'line one\nline two');
      expect(notes['doctrine/origins'], 'tab\there');
    });
  });

  group('question serving', () {
    test('only completed-brief questions are servable; bad key never is',
        () {
      final content = syntheticContent();
      expect(content.servablePractice({}), isEmpty);
      final served = content.servablePractice({'orientation/rules'});
      expect(served.map((q) => q.id), ['q1']);
      final all = content.servablePractice({
        'orientation/rules',
        'orientation/howto',
        'doctrine/origins',
      });
      expect(all.map((q) => q.id), isNot(contains('bulk-q128')));
    });
  });
}
