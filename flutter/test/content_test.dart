import 'package:agent0/content.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real bundled JSON assets and asserts the Stage A
/// manifest counts exactly. If content ever drifts, this fails in
/// CI instead of on the phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled content matches the extraction manifest', () async {
    final content = await Content.load();

    expect(content.chapters.length, 16);
    expect(content.totalBriefs, 120);
    expect(
      content.chapters.map((c) => c.briefs.length).toList(),
      [3, 7, 8, 6, 5, 5, 5, 4, 6, 10, 10, 10, 10, 10, 11, 10],
    );
    expect(content.scenarios.length, 338);
    expect(content.cases.length, 409);
    expect(content.practiceQuestions.length, 548);
    expect(content.finalQuestions.length, 100);
    expect(content.resources.length, 67);
    expect(content.checklists.length, 9);
    expect(content.totalChecklistItems, 85);
    expect(content.diagnosticItems.length, 24);
    expect(content.diagnosticMaxScore, 46);

    // Unique IDs everywhere.
    expect(content.orderedKeys.toSet().length, 120);
    expect(content.scenarios.map((s) => s.id).toSet().length, 338);
    expect(content.cases.map((c) => c.id).toSet().length, 409);
    final questionIds = [
      ...content.practiceQuestions.map((q) => q.id),
      ...content.finalQuestions.map((q) => q.id),
    ];
    expect(questionIds.toSet().length, 648);

    // Every brief has all four template sections populated.
    for (final brief in content.allBriefs) {
      expect(brief.outcomes, isNotEmpty, reason: brief.key);
      expect(brief.howTo, isNotEmpty, reason: brief.key);
      expect(brief.bestPractices, isNotEmpty, reason: brief.key);
      expect(brief.cautions, isNotEmpty, reason: brief.key);
    }

    // Scenario graphs: start exists, every choice resolves.
    for (final scenario in content.scenarios) {
      expect(scenario.steps.containsKey(scenario.start), isTrue,
          reason: scenario.id);
      for (final step in scenario.steps.values) {
        for (final choice in step.choices) {
          expect(scenario.steps.containsKey(choice.next), isTrue,
              reason: '${scenario.id}/${step.id} -> ${choice.next}');
        }
        if (step.isTerminal) {
          expect(step.lesson, isNotNull, reason: scenario.id);
          expect(step.lesson, isNotEmpty, reason: scenario.id);
        }
      }
    }

    // Questions: 4 options, answer in range.
    for (final q in [...content.practiceQuestions, ...content.finalQuestions]) {
      expect(q.options.length, 4, reason: q.id);
      expect(q.answerIndex, inInclusiveRange(0, 3), reason: q.id);
    }

    // The known source bug is preserved verbatim: three questions
    // keyed to a brief that does not exist, never servable.
    final badKey = content.practiceQuestions
        .where((q) => q.briefKey == 'fieldcraft/fieldcraft')
        .map((q) => q.id)
        .toList();
    expect(badKey, ['bulk-q128', 'bulk-q129', 'bulk-q130']);
    final servedAll = content.servablePractice(content.orderedKeys.toSet());
    expect(servedAll.length, 545);
  }, timeout: const Timeout(Duration(seconds: 60)));
}
