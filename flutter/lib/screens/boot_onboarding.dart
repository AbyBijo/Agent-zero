import 'package:flutter/material.dart';

import '../content.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Boot sequence: sigil rings on black while content and state
/// load. Errors surface with a retry — never a silent hang.
class BootScreen extends StatelessWidget {
  final String? error;
  final VoidCallback? onRetry;
  final bool retryBusy;

  const BootScreen({
    super.key,
    this.error,
    this.onRetry,
    this.retryBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return AgentScaffold(
      scanlines: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SigilMark(size: 96),
              const SizedBox(height: 26),
              const Text('AGENT-0', style: TypeScale.headline),
              const SizedBox(height: 6),
              const Eyebrow('OPSEC Training Program'),
              const SizedBox(height: 34),
              if (error == null) ...[
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: InkPalette.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Loading curriculum…',
                  style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                ),
              ] else ...[
                Panel(
                  borderColor: InkPalette.warning,
                  child: Text(
                    error!,
                    style: TypeScale.body.copyWith(color: InkPalette.warning),
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Retry',
                  onTap: onRetry,
                  busy: retryBusy,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The sigil, drawn in code: outer ring, inner ring, shield,
/// keyhole, cardinal reticle ticks. Mirrors the launcher mark.
class SigilMark extends StatelessWidget {
  final double size;
  const SigilMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _SigilPainter()),
    );
  }
}

class _SigilPainter extends CustomPainter {
  const _SigilPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Design space 108x108, as the vector drawable.
    canvas.scale(size.width / 108);
    final stroke = Paint()
      ..color = InkPalette.white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = InkPalette.white;

    canvas.drawCircle(
      const Offset(54, 54),
      34,
      stroke..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      const Offset(54, 54),
      27,
      stroke..strokeWidth = 1.4,
    );
    // Cardinal reticle ticks.
    for (final rect in const [
      Rect.fromLTWH(53, 12, 2, 7),
      Rect.fromLTWH(53, 89, 2, 7),
      Rect.fromLTWH(12, 53, 7, 2),
      Rect.fromLTWH(89, 53, 7, 2),
    ]) {
      canvas.drawRect(rect, fill);
    }
    // Shield.
    final shield = Path()
      ..moveTo(38, 37)
      ..lineTo(70, 37)
      ..lineTo(70, 49)
      ..cubicTo(70, 60, 63, 68, 54, 73)
      ..cubicTo(45, 68, 38, 60, 38, 49)
      ..close();
    canvas.drawPath(shield, stroke..strokeWidth = 2.4);
    // Chief bar.
    canvas.drawRect(const Rect.fromLTWH(38, 44.2, 32, 1.8), fill);
    // Keyhole.
    canvas.drawCircle(
      const Offset(54, 55),
      5,
      stroke..strokeWidth = 2.4,
    );
    final stem = Path()
      ..moveTo(51.6, 59)
      ..lineTo(56.4, 59)
      ..lineTo(55.4, 68)
      ..lineTo(52.6, 68)
      ..close();
    canvas.drawPath(stem, fill);
  }

  @override
  bool shouldRepaint(_SigilPainter old) => false;
}

class _OnboardPage {
  final String eyebrow;
  final String title;
  final String body;
  final List<String> bullets;
  const _OnboardPage(this.eyebrow, this.title, this.body, this.bullets);
}

/// Four-panel onboarding, ending in an explicit acknowledgement.
/// Copy ported from the native app, with the stale chapter count
/// corrected: sixteen chapters, as the curriculum actually holds.
class OnboardingScreen extends StatefulWidget {
  final AppState state;
  final Content content;
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.state,
    required this.content,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  bool _acknowledged = false;
  final TextEditingController _name = TextEditingController();

  List<_OnboardPage> get _pages {
    final c = widget.content;
    return [
      const _OnboardPage(
        'Rule 01',
        "You don't talk about this.",
        'Most compromises begin with information that was volunteered, not stolen. '
            'Before any tool or technique, adopt the habit of deciding — deliberately — '
            'who gets to know what.',
        [
          "Don't narrate your security setup.",
          "Don't post real-time location.",
          'Silence is free and reversible.',
        ],
      ),
      _OnboardPage(
        'What this is',
        'A training program, not a toolbox.',
        'Sixteen chapters take you from beginner hygiene to threat modelling and '
            'incident response. Each brief is a few minutes long and ends with references '
            'you can verify yourself.',
        [
          '${c.chapters.length} chapters · ${c.totalBriefs} briefs · graded by expertise',
          '${c.scenarios.length} branching drills, a quiz bank and a self-diagnostic',
          '${c.cases.length} documented case studies from real breaches',
        ],
      ),
      const _OnboardPage(
        'How it works',
        'Read. Drill. Apply. Audit.',
        'Reading produces recognition; drilling produces recall. Recognition fails '
            'under pressure. Work one chapter a week and change one thing at a time.',
        [
          'READ a brief — four minutes, one idea.',
          'DRILL it with a scenario or quiz.',
          'APPLY one change immediately.',
          'AUDIT monthly with the diagnostic.',
        ],
      ),
      const _OnboardPage(
        'Your data',
        'Nothing leaves this device.',
        'Agent-0 requests no network permission. There is no account, no analytics, '
            'no sync and no payment. Your progress lives in this app\'s private storage and '
            'you can wipe it at any time from Settings.',
        [
          'No INTERNET permission in the manifest',
          'No telemetry, ever',
          'Free and complete — nothing is locked',
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _finish() {
    final state = widget.state;
    if (_name.text.trim().isNotEmpty) state.setUserName(_name.text);
    state.setOnboarded(true);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final page = pages[_page];
    final last = _page == pages.length - 1;
    final reduceMotion = widget.state.reduceMotion;

    return AgentScaffold(
      scanlines: widget.state.scanlines,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SigilMark(size: 34),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AGENT-0', style: TypeScale.title),
                    Eyebrow('Induction'),
                  ],
                ),
                const Spacer(),
                Text(
                  '${_page + 1} / ${pages.length}',
                  style: TypeScale.bodySmall.copyWith(color: InkPalette.dim),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const DashRule(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 26),
                child: AnimatedSwitcher(
                  duration: reduceMotion ? Duration.zero : Motion.normal,
                  switchInCurve: Motion.decode,
                  switchOutCurve: Motion.snap,
                  transitionBuilder: (child, animation) {
                    if (reduceMotion) {
                      return FadeTransition(opacity: animation, child: child);
                    }
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.05),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey(_page),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(page.eyebrow, color: InkPalette.soft),
                      const SizedBox(height: 12),
                      Text(page.title, style: TypeScale.display),
                      const SizedBox(height: 18),
                      Text(
                        page.body,
                        style: TypeScale.bodyLarge.copyWith(color: InkPalette.soft),
                      ),
                      const SizedBox(height: 24),
                      for (final bullet in page.bullets)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '▸ ',
                                style: TypeScale.body.copyWith(color: InkPalette.mid),
                              ),
                              Expanded(
                                child: Text(
                                  bullet,
                                  style: TypeScale.body.copyWith(color: InkPalette.soft),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (last) ...[
                        const SizedBox(height: 12),
                        Eyebrow('Callsign (optional)'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _name,
                          style: TypeScale.body,
                          decoration: const InputDecoration(
                            hintText: 'Name shown on your profile',
                          ),
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 18),
                        Pressable(
                          onTap: () =>
                              setState(() => _acknowledged = !_acknowledged),
                          reduceMotion: reduceMotion,
                          semanticLabel: 'Acknowledge ethical use',
                          child: Panel(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: _acknowledged
                                        ? InkPalette.white
                                        : InkPalette.panel,
                                    border: Border.all(color: InkPalette.rule),
                                  ),
                                  alignment: Alignment.center,
                                  child: _acknowledged
                                      ? const Text(
                                          '✓',
                                          style: TextStyle(
                                            fontFamily: TypeScale.family,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: InkPalette.black,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'I will use this training defensively — to protect '
                                    'myself and others, not to harm, deceive, or break '
                                    'the law.',
                                    style: TypeScale.body.copyWith(color: InkPalette.soft),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                if (_page > 0)
                  Expanded(
                    child: GhostButton(
                      label: 'Back',
                      reduceMotion: reduceMotion,
                      onTap: () => setState(() => _page -= 1),
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: last ? 'Enter' : 'Continue',
                    reduceMotion: reduceMotion,
                    onTap: last
                        ? (_acknowledged ? _finish : null)
                        : () => setState(() => _page += 1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
