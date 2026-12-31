import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Typed content models for the bundled JSON assets in assets/data/.
/// The JSON is extracted verbatim from the native app (Stage A);
/// nothing here fetches anything — the app holds no network
/// permission and every byte of content ships inside the APK.

class BriefBlock {
  final String type; // para|heading|bullets|numbered|field|warning|terminal|table
  final String text;
  final String label;
  final String glyph;
  final List<String> items;
  final List<List<String>> rows;

  const BriefBlock({
    required this.type,
    this.text = '',
    this.label = '',
    this.glyph = '',
    this.items = const [],
    this.rows = const [],
  });

  factory BriefBlock.fromJson(Map<String, dynamic> j) {
    List<String> strings(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    return BriefBlock(
      type: j['type']?.toString() ?? 'para',
      text: j['text']?.toString() ?? '',
      label: j['label']?.toString() ?? '',
      glyph: j['glyph']?.toString() ?? '',
      items: strings(j['items'] ?? j['lines']),
      rows: j['rows'] is List
          ? (j['rows'] as List)
              .map((r) => strings(r))
              .toList()
          : const [],
    );
  }
}

class BriefReference {
  final String title;
  final String url;
  final String note;
  const BriefReference(this.title, this.url, this.note);

  factory BriefReference.fromJson(Map<String, dynamic> j) => BriefReference(
        j['title']?.toString() ?? '',
        j['url']?.toString() ?? '',
        j['note']?.toString() ?? '',
      );
}

class Brief {
  final String chapterId;
  final String id;
  final String title;
  final String glyph;
  final String summary;
  final int minutes;
  final List<BriefBlock> blocks;
  final List<BriefReference> references;
  final List<String> outcomes;
  final List<String> howTo;
  final List<String> bestPractices;
  final List<String> cautions;

  const Brief({
    required this.chapterId,
    required this.id,
    required this.title,
    required this.glyph,
    required this.summary,
    required this.minutes,
    required this.blocks,
    required this.references,
    required this.outcomes,
    required this.howTo,
    required this.bestPractices,
    required this.cautions,
  });

  String get key => '$chapterId/$id';

  factory Brief.fromJson(String chapterId, Map<String, dynamic> j) {
    List<String> strings(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    return Brief(
      chapterId: chapterId,
      id: j['id']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      glyph: j['glyph']?.toString() ?? '',
      summary: j['summary']?.toString() ?? '',
      minutes: (j['minutes'] as num?)?.toInt() ?? 0,
      blocks: (j['blocks'] as List? ?? const [])
          .map((e) => BriefBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      references: (j['references'] as List? ?? const [])
          .map((e) => BriefReference.fromJson(e as Map<String, dynamic>))
          .toList(),
      outcomes: strings(j['outcomes']),
      howTo: strings(j['howTo']),
      bestPractices: strings(j['bestPractices']),
      cautions: strings(j['cautions']),
    );
  }
}

class Chapter {
  final String id;
  final int index;
  final String code;
  final String title;
  final String glyph;
  final String tier;
  final String tagline;
  final List<Brief> briefs;

  const Chapter({
    required this.id,
    required this.index,
    required this.code,
    required this.title,
    required this.glyph,
    required this.tier,
    required this.tagline,
    required this.briefs,
  });

  factory Chapter.fromJson(Map<String, dynamic> j) {
    final id = j['id']?.toString() ?? '';
    return Chapter(
      id: id,
      index: (j['index'] as num?)?.toInt() ?? 0,
      code: j['code']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      glyph: j['glyph']?.toString() ?? '',
      tier: j['tier']?.toString() ?? '',
      tagline: j['tagline']?.toString() ?? '',
      briefs: (j['briefs'] as List? ?? const [])
          .map((e) => Brief.fromJson(id, e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScenarioChoice {
  final String text;
  final String next;
  const ScenarioChoice(this.text, this.next);
}

class ScenarioStep {
  final String id;
  final String text;
  final List<ScenarioChoice> choices;
  final String? outcome; // GOOD | BAD | NEUTRAL on terminal steps
  final String? lesson;
  const ScenarioStep({
    required this.id,
    required this.text,
    required this.choices,
    this.outcome,
    this.lesson,
  });

  bool get isTerminal => choices.isEmpty;
}

class Scenario {
  final String id;
  final String title;
  final String intro;
  final String start;
  final String? briefKey;
  final Map<String, ScenarioStep> steps;
  const Scenario({
    required this.id,
    required this.title,
    required this.intro,
    required this.start,
    required this.briefKey,
    required this.steps,
  });

  factory Scenario.fromJson(Map<String, dynamic> j) {
    final steps = <String, ScenarioStep>{};
    final rawSteps = j['steps'];
    if (rawSteps is Map) {
      rawSteps.forEach((key, value) {
        final s = value as Map<String, dynamic>;
        steps[key.toString()] = ScenarioStep(
          id: s['id']?.toString() ?? key.toString(),
          text: s['text']?.toString() ?? '',
          choices: (s['choices'] as List? ?? const [])
              .map((c) {
                final m = c as Map<String, dynamic>;
                return ScenarioChoice(
                  m['text']?.toString() ?? '',
                  m['next']?.toString() ?? '',
                );
              })
              .toList(),
          outcome: s['outcome']?.toString(),
          lesson: s['lesson']?.toString(),
        );
      });
    }
    return Scenario(
      id: j['id']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      intro: j['intro']?.toString() ?? '',
      start: j['start']?.toString() ?? '',
      briefKey: j['briefKey']?.toString(),
      steps: steps,
    );
  }
}

class CaseStudy {
  final String id;
  final String title;
  final String year;
  final List<String> tags;
  final String summary;
  final String details;
  final List<String> lessons;
  final String? briefKey;
  final String source;
  const CaseStudy({
    required this.id,
    required this.title,
    required this.year,
    required this.tags,
    required this.summary,
    required this.details,
    required this.lessons,
    required this.briefKey,
    required this.source,
  });

  factory CaseStudy.fromJson(Map<String, dynamic> j) {
    List<String> strings(dynamic v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    return CaseStudy(
      id: j['id']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      year: j['year']?.toString() ?? '',
      tags: strings(j['tags']),
      summary: j['summary']?.toString() ?? '',
      details: j['details']?.toString() ?? '',
      lessons: strings(j['lessons']),
      briefKey: j['briefKey']?.toString(),
      source: j['source']?.toString() ?? '',
    );
  }
}

class Question {
  final String id;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String rationale;
  final String briefKey;
  final String difficulty;
  const Question({
    required this.id,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.rationale,
    required this.briefKey,
    required this.difficulty,
  });

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id']?.toString() ?? '',
        prompt: j['prompt']?.toString() ?? '',
        options: (j['options'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        answerIndex: (j['answerIndex'] as num?)?.toInt() ?? 0,
        rationale: j['rationale']?.toString() ?? '',
        briefKey: j['briefKey']?.toString() ?? '',
        difficulty: j['difficulty']?.toString() ?? 'Foundational',
      );
}

class ChecklistGroup {
  final String id;
  final String title;
  final String glyph;
  final List<String> items;
  const ChecklistGroup(this.id, this.title, this.glyph, this.items);

  factory ChecklistGroup.fromJson(Map<String, dynamic> j) => ChecklistGroup(
        j['id']?.toString() ?? '',
        j['title']?.toString() ?? '',
        j['glyph']?.toString() ?? '',
        (j['items'] as List? ?? const []).map((e) => e.toString()).toList(),
      );
}

class ResourceEntry {
  final String category;
  final String name;
  final String url;
  final String description;
  const ResourceEntry(this.category, this.name, this.url, this.description);

  factory ResourceEntry.fromJson(Map<String, dynamic> j) => ResourceEntry(
        j['category']?.toString() ?? '',
        j['name']?.toString() ?? '',
        j['url']?.toString() ?? '',
        j['description']?.toString() ?? '',
      );
}

class DiagnosticItem {
  final String prompt;
  final int weight;
  const DiagnosticItem(this.prompt, this.weight);
}

class DiagnosticGrade {
  final int minPct;
  final String label;
  final String verdict;
  const DiagnosticGrade(this.minPct, this.label, this.verdict);
}

class Content {
  final List<Chapter> chapters;
  final List<Scenario> scenarios;
  final List<CaseStudy> cases;
  final List<Question> practiceQuestions;
  final List<Question> finalQuestions;
  final List<ChecklistGroup> checklists;
  final List<ResourceEntry> resources;
  final List<DiagnosticItem> diagnosticItems;
  final int diagnosticMaxScore;
  final List<DiagnosticGrade> diagnosticGrades;

  const Content({
    required this.chapters,
    required this.scenarios,
    required this.cases,
    required this.practiceQuestions,
    required this.finalQuestions,
    required this.checklists,
    required this.resources,
    required this.diagnosticItems,
    required this.diagnosticMaxScore,
    required this.diagnosticGrades,
  });

  List<Brief> get allBriefs => [for (final c in chapters) ...c.briefs];
  int get totalBriefs => allBriefs.length;
  int get totalChecklistItems =>
      checklists.fold(0, (sum, g) => sum + g.items.length);
  List<String> get orderedKeys => [for (final b in allBriefs) b.key];

  Chapter? chapterById(String id) {
    for (final c in chapters) {
      if (c.id == id) return c;
    }
    return null;
  }

  Brief? briefByKey(String key) {
    for (final b in allBriefs) {
      if (b.key == key) return b;
    }
    return null;
  }

  /// Practice questions the learner may be served: only those whose
  /// brief is completed, exactly as the native app serves them.
  /// (Three extracted questions carry a briefKey that does not exist
  /// in the curriculum; they are preserved verbatim and, as in the
  /// native app, can never be served.)
  List<Question> servablePractice(Set<String> completedBriefs) =>
      practiceQuestions
          .where((q) => completedBriefs.contains(q.briefKey))
          .toList();

  static Future<Content> load() async {
    Future<dynamic> asset(String name) async {
      final raw = await rootBundle.loadString('assets/data/$name');
      return jsonDecode(raw);
    }

    final curriculum = await asset('curriculum.json') as Map<String, dynamic>;
    final scenariosRaw = await asset('scenarios.json') as List;
    final casesRaw = await asset('cases.json') as List;
    final practiceRaw = await asset('questions_practice.json') as List;
    final finalRaw = await asset('questions_final.json') as List;
    final checklistsRaw = await asset('checklists.json') as List;
    final resourcesRaw = await asset('resources.json') as List;
    final diagnostic = await asset('diagnostic.json') as Map<String, dynamic>;

    return Content(
      chapters: (curriculum['chapters'] as List)
          .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
          .toList(),
      scenarios: scenariosRaw
          .map((e) => Scenario.fromJson(e as Map<String, dynamic>))
          .toList(),
      cases: casesRaw
          .map((e) => CaseStudy.fromJson(e as Map<String, dynamic>))
          .toList(),
      practiceQuestions: practiceRaw
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      finalQuestions: finalRaw
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      checklists: checklistsRaw
          .map((e) => ChecklistGroup.fromJson(e as Map<String, dynamic>))
          .toList(),
      resources: resourcesRaw
          .map((e) => ResourceEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      diagnosticItems: (diagnostic['items'] as List)
          .map((e) {
            final m = e as Map<String, dynamic>;
            return DiagnosticItem(
              m['prompt']?.toString() ?? '',
              (m['weight'] as num?)?.toInt() ?? 0,
            );
          })
          .toList(),
      diagnosticMaxScore: (diagnostic['maxScore'] as num?)?.toInt() ?? 0,
      diagnosticGrades: (diagnostic['grades'] as List)
          .map((e) {
            final m = e as Map<String, dynamic>;
            return DiagnosticGrade(
              (m['minPct'] as num?)?.toInt() ?? 0,
              m['label']?.toString() ?? '',
              m['verdict']?.toString() ?? '',
            );
          })
          .toList(),
    );
  }
}
