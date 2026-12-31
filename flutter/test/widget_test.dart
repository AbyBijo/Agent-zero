import 'dart:io';

import 'package:agent0/content.dart';
import 'package:agent0/main.dart';
import 'package:agent0/nav.dart';
import 'package:agent0/state.dart';
import 'package:agent0/theme.dart';
import 'package:agent0/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Content syntheticContent() {
  Brief brief(String chapter, String id, String title) => Brief(
        chapterId: chapter,
        id: id,
        title: title,
        glyph: '▸',
        summary: 'Summary of $title',
        minutes: 4,
        blocks: const [
          BriefBlock(type: 'para', text: 'Body text.'),
        ],
        references: const [],
        outcomes: const ['Outcome one'],
        howTo: const ['Step one'],
        bestPractices: const ['Practice one'],
        cautions: const ['Caution one'],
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
        tagline: 'The rule and the mindset.',
        briefs: [
          brief('orientation', 'rules', 'The Rules'),
          brief('orientation', 'howto', 'How To Train'),
        ],
      ),
      Chapter(
        id: 'doctrine',
        index: 1,
        code: 'CH-01',
        title: 'Doctrine',
        glyph: '◆',
        tier: 'BEGINNER',
        tagline: 'The five-step process.',
        briefs: [brief('doctrine', 'origins', 'Origins')],
      ),
    ],
    scenarios: const [],
    cases: const [],
    practiceQuestions: const [],
    finalQuestions: const [],
    checklists: const [ChecklistGroup('daily', 'Daily', '☑', ['one'])],
    resources: const [],
    diagnosticItems: const [],
    diagnosticMaxScore: 46,
    diagnosticGrades: const [],
  );
}

void main() {
  late Directory dir;
  late AppState state;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('agent0-widget-test');
    // Mock the platform channel the boot path awaits, answering as
    // the native side would.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('agent0/platform'),
      (call) async {
        switch (call.method) {
          case 'getFilesDir':
            return dir.path;
          case 'openUrl':
            return true;
          default:
            return null;
        }
      },
    );
    state = AppState(content: syntheticContent());
    state.loadFromDir(dir.path);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('agent0/platform'), null);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      Agent0App(
        loader: () async => BootData(syntheticContent(), state),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }

  Future<void> finishOnboarding(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('CONTINUE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }
    await tester.ensureVisible(
        find.textContaining('I will use this training'));
    await tester.pump();
    await tester.tap(find.textContaining('I will use this training'));
    await tester.pump();
    await tester.ensureVisible(find.text('ENTER'));
    await tester.pump();
    await tester.tap(find.text('ENTER'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  }

  testWidgets('boot lands on onboarding with corrected chapter count',
      (tester) async {
    await pumpApp(tester);
    expect(find.text("You don't talk about this."), findsOneWidget);
    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Sixteen chapters'), findsOneWidget);
    expect(find.textContaining('Nine chapters'), findsNothing);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('onboarding completes into shell, tour skips to home',
      (tester) async {
    await pumpApp(tester);
    await finishOnboarding(tester);
    expect(state.onboarded, isTrue);
    // Tour overlay is offered once after onboarding.
    expect(find.text('SKIP'), findsOneWidget);
    await tester.tap(find.text('SKIP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.tourCompleted, isTrue);
    expect(find.textContaining('Welcome'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('flat back: brief back lands on chapter, never replays',
      (tester) async {
    state.setOnboarded(true);
    state.setTourCompleted(true);
    await pumpApp(tester);

    // Train tab -> chapter -> brief.
    await tester.tap(find.text('TRAIN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Orientation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The Rules'), findsOneWidget);
    await tester.tap(find.text('The Rules'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The complete button sits at the foot of a long brief; scroll
    // the lazy list until it is built and visible.
    await tester.scrollUntilVisible(find.text('MARK COMPLETE'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('MARK COMPLETE'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // System back from the brief lands on the chapter page.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('MARK COMPLETE'), findsNothing);
    expect(find.text('How To Train'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Back again lands on the Train tab root, not the brief.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Curriculum'), findsOneWidget);
    expect(find.text('How To Train'), findsNothing);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('locked brief explains its prerequisite', (tester) async {
    state.setOnboarded(true);
    state.setTourCompleted(true);
    await pumpApp(tester);
    await tester.tap(find.text('TRAIN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Orientation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('How To Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Locked. Complete "The Rules" first.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
    // Drain the snackbar timer before the test ends.
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('avatar picker persists selection and profile shows it',
      (tester) async {
    state.setOnboarded(true);
    state.setTourCompleted(true);
    await pumpApp(tester);

    await tester.tap(find.text('PROFILE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(find.text('SETTINGS'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(find.text('SETTINGS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('AVATAR'), findsOneWidget);
    expect(find.text('Penguin'), findsOneWidget);

    await tester.ensureVisible(find.text('Fox'));
    await tester.pump();
    await tester.tap(find.text('Fox'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.avatarId, 'fox');
    expect(tester.takeException(), isNull);

    // Selection survives a reload from disk.
    final reloaded = AppState(content: syntheticContent());
    reloaded.loadFromDir(dir.path);
    expect(reloaded.avatarId, 'fox');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('stat row survives narrow width and large text scale',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAgent0Theme(),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const Scaffold(
            body: SizedBox(
              // 300 wide at 2x text: the value must stay whole and
              // the label must ellipsize. (The test font is wider
              // than any real monospace, so 200 would overflow on
              // the value alone.)
              width: 300,
              child: StatRow(
                label: 'A very long label that must ellipsize',
                value: '120 / 120',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('120 / 120'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('scrollToTop with reduce motion jumps, never throws',
      (tester) async {
    final controller = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            controller: controller,
            itemCount: 100,
            itemBuilder: (context, i) => SizedBox(
              height: 50,
              child: Text('item $i'),
            ),
          ),
        ),
      ),
    );
    controller.jumpTo(1000);
    await tester.pump();
    expect(controller.offset, 1000);
    scrollToTop(controller, reduceMotion: true);
    await tester.pump();
    expect(controller.offset, 0);
    expect(tester.takeException(), isNull);
    controller.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
