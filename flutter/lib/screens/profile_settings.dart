import 'package:flutter/material.dart';

import '../avatars.dart';
import '../content.dart';
import '../nav.dart';
import '../state.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show AsciiBar;

class ProfileScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final VoidCallback onReplayTour;
  const ProfileScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.onReplayTour,
  });

  @override
  Widget build(BuildContext context) {
    final content = state.content!;
    final pct = (state.clearance * 100).round();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const ScreenHeader(eyebrow: 'Profile', title: 'Your record'),
        Reveal(
          reduceMotion: state.reduceMotion,
          child: Panel(
            child: Row(
              children: [
                AvatarView(avatarId: state.avatarId, size: 84),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.userName.isEmpty ? 'Recruit' : state.userName,
                        style: TypeScale.headlineSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.userAge == null
                            ? state.rank
                            : '${state.rank} · Age ${state.userAge} · display only',
                        style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      AsciiBar(fraction: state.clearance, cells: 16),
                      const SizedBox(height: 4),
                      Text(
                        'Clearance $pct%',
                        style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 1,
          reduceMotion: state.reduceMotion,
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Progress'),
                const SizedBox(height: 6),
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
                StatRow(
                  label: 'Checklist items',
                  value:
                      '${state.checkedItems.length} / ${content.totalChecklistItems}',
                ),
                StatRow(label: 'Bookmarks', value: '${state.bookmarks.length}'),
                StatRow(label: 'Private notes', value: '${state.notes.length}'),
                StatRow(
                  label: 'Quiz best',
                  value: state.quizRuns == 0
                      ? '—'
                      : '${state.quizBest} · ${state.quizRuns} runs',
                ),
                StatRow(
                  label: 'Diagnostic',
                  value: state.diagTaken
                      ? '${state.diagScore} / ${content.diagnosticMaxScore}'
                      : 'Not taken',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 2,
          reduceMotion: state.reduceMotion,
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: Eyebrow('Chapter badges')),
                    Text(
                      '${content.chapters.where(state.chapterComplete).length} / ${content.chapters.length}',
                      style: TypeScale.body.copyWith(
                        color: InkPalette.mid,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: content.chapters.length,
                  itemBuilder: (context, i) {
                    final chapter = content.chapters[i];
                    final earned = state.chapterComplete(chapter);
                    return Container(
                      decoration: BoxDecoration(
                        color: earned ? InkPalette.panelHi : InkPalette.panel,
                        border: Border.all(
                          color: earned ? InkPalette.soft : InkPalette.hairline,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            earned ? chapter.glyph : '□',
                            style: TypeScale.headlineSmall.copyWith(
                              color: earned ? InkPalette.white : InkPalette.dim,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            chapter.code,
                            style: TypeScale.label.copyWith(
                              color: earned ? InkPalette.soft : InkPalette.dim,
                              fontSize: 8,
                            ),
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          index: 3,
          reduceMotion: state.reduceMotion,
          child: _CertificatePanel(state: state, nav: nav),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GhostButton(
                label: 'Settings',
                reduceMotion: state.reduceMotion,
                onTap: () => nav.push(const AppRoute(RouteKind.settings)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GhostButton(
                label: 'Replay tour',
                reduceMotion: state.reduceMotion,
                onTap: onReplayTour,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CertificatePanel extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const _CertificatePanel({required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final unlocked = state.certificateUnlocked;
    return Panel(
      borderColor: unlocked ? InkPalette.soft : InkPalette.hairline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Eyebrow('Certificate')),
              Text(
                unlocked ? 'UNLOCKED' : 'LOCKED',
                style: TypeScale.label.copyWith(
                  color: unlocked ? InkPalette.white : InkPalette.dim,
                ),
                maxLines: 1,
                softWrap: false,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (unlocked) ...[
            Text(
              'Agent Zero OPSEC Course complete. Your certificate is a '
              'self-paced, on-device completion record.',
              style: TypeScale.body.copyWith(color: InkPalette.soft),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'View certificate',
              reduceMotion: state.reduceMotion,
              onTap: () => nav.push(const AppRoute(RouteKind.certificate)),
            ),
          ] else ...[
            StatRow(
              label: 'Briefs remaining',
              value: '${state.briefsRemaining}',
            ),
            StatRow(
              label: 'Drills for exam gate',
              value: state.examDrillsRemaining == 0
                  ? 'Met ✓'
                  : '${state.examDrillsRemaining} more',
            ),
            StatRow(
              label: 'Final exam',
              value: state.finalExamPassed
                  ? 'Passed ✓'
                  : (state.examUnlocked ? 'Open' : 'Locked'),
            ),
            if (state.examUnlocked) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Take the final exam',
                reduceMotion: state.reduceMotion,
                onTap: () => nav.push(const AppRoute(RouteKind.finalExam)),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final AppState state;
  final NavController nav;
  final VoidCallback onReplayTour;
  const SettingsScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.onReplayTour,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _age;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.state.userName);
    _age = TextEditingController(
      text: widget.state.userAge?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  void _saveIdentity() {
    final state = widget.state;
    state.setUserName(_name.text);
    final ageText = _age.text.trim();
    state.setUserAge(ageText.isEmpty ? null : int.tryParse(ageText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved on this device.')),
    );
  }

  Future<void> _confirmWipe() async {
    final state = widget.state;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wipe all local data?', style: TypeScale.title),
        content: Text(
          'Progress, notes, bookmarks, and settings on this device '
          'will be erased. This cannot be undone.',
          style: TypeScale.body.copyWith(color: InkPalette.soft),
        ),
        actions: [
          GhostButton(
            label: 'Cancel',
            reduceMotion: state.reduceMotion,
            onTap: () => Navigator.of(context).pop(false),
          ),
          GhostButton(
            label: 'Wipe everything',
            reduceMotion: state.reduceMotion,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      state.wipeAll();
      widget.nav.goTab(AppTab.base);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local data wiped.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final nav = widget.nav;
    final selected = avatarById(state.avatarId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: 'Settings',
          title: 'On this device',
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        // ── Avatar ──────────────────────────────────────────────
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Eyebrow('Avatar')),
                  Text(
                    selected.name.toUpperCase(),
                    style: TypeScale.label.copyWith(color: InkPalette.soft),
                    maxLines: 1,
                    softWrap: false,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Inbuilt origami animals. No upload, no account — '
                'your choice stays on this device.',
                style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                ),
                itemCount: kAvatars.length,
                itemBuilder: (context, i) {
                  final avatar = kAvatars[i];
                  final isSelected = avatar.id == selected.id;
                  return Pressable(
                    reduceMotion: state.reduceMotion,
                    semanticLabel: '${avatar.name} avatar',
                    onTap: () => state.setAvatarId(avatar.id),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AvatarView(
                          avatarId: avatar.id,
                          size: 58,
                          selected: isSelected,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          avatar.name,
                          style: TypeScale.bodySmall.copyWith(
                            color: isSelected ? InkPalette.white : InkPalette.dim,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Identity ────────────────────────────────────────────
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Identity'),
              const SizedBox(height: 14),
              const Eyebrow('Name'),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                style: TypeScale.body,
                decoration: const InputDecoration(
                  hintText: 'Name shown on your profile',
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              const Eyebrow('Age — display only'),
              const SizedBox(height: 8),
              TextField(
                controller: _age,
                style: TypeScale.body,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Optional. Never gates content.',
                ),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 14),
              GhostButton(
                label: 'Save identity',
                reduceMotion: state.reduceMotion,
                onTap: _saveIdentity,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Display and motion ──────────────────────────────────
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Display and motion'),
              const SizedBox(height: 8),
              _ToggleRow(
                label: 'CRT scanlines',
                detail: 'Terminal overlay across every screen',
                value: state.scanlines,
                reduceMotion: state.reduceMotion,
                onChanged: state.setScanlines,
              ),
              const Divider(height: 1, color: InkPalette.hairline),
              _ToggleRow(
                label: 'Reduce motion',
                detail: 'Fades only, instant jumps, no travel',
                value: state.reduceMotion,
                reduceMotion: state.reduceMotion,
                onChanged: state.setReduceMotion,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── About / tour / data ─────────────────────────────────
        Panel(
          child: Column(
            children: [
              _NavRow(
                label: 'About Agent-0',
                reduceMotion: state.reduceMotion,
                onTap: () => nav.push(const AppRoute(RouteKind.about)),
              ),
              const Divider(height: 1, color: InkPalette.hairline),
              _NavRow(
                label: 'About the developer',
                reduceMotion: state.reduceMotion,
                onTap: () =>
                    nav.push(const AppRoute(RouteKind.aboutDeveloper)),
              ),
              const Divider(height: 1, color: InkPalette.hairline),
              _NavRow(
                label: 'Replay guided tour',
                reduceMotion: state.reduceMotion,
                onTap: widget.onReplayTour,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          borderColor: InkPalette.rule,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Local data'),
              const SizedBox(height: 8),
              Text(
                'Everything Agent-0 knows lives in this app\'s private '
                'storage. Wiping erases progress, notes, bookmarks, '
                'and settings from this device.',
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 14),
              GhostButton(
                label: 'Wipe all local data',
                reduceMotion: state.reduceMotion,
                onTap: _confirmWipe,
              ),
            ],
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
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final String detail;
  final bool value;
  final bool reduceMotion;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.detail,
    required this.value,
    required this.reduceMotion,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      reduceMotion: reduceMotion,
      semanticLabel: '$label ${value ? 'on' : 'off'}',
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TypeScale.title),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: reduceMotion ? Duration.zero : Motion.fast,
              curve: Motion.snap,
              width: 48,
              height: 26,
              decoration: BoxDecoration(
                color: value ? InkPalette.white : InkPalette.panelHi,
                border: Border.all(color: value ? InkPalette.white : InkPalette.rule),
              ),
              child: AnimatedAlign(
                duration: reduceMotion ? Duration.zero : Motion.fast,
                curve: Motion.snap,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.all(2),
                  color: value ? InkPalette.black : InkPalette.dim,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final String label;
  final bool reduceMotion;
  final VoidCallback onTap;
  const _NavRow({
    required this.label,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      reduceMotion: reduceMotion,
      semanticLabel: label,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TypeScale.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text('▸', style: TypeScale.body.copyWith(color: InkPalette.dim)),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const AboutScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final c = state.content!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: 'About',
          title: 'Agent-0',
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Rule 01 — the only Rule'),
              const SizedBox(height: 10),
              Text(
                "You don't talk about this.",
                style: TypeScale.headlineSmall.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 12),
              Text(
                'Everything else in the app is a practice, a checklist, '
                'or a caution — not another rule.',
                style: TypeScale.body.copyWith(color: InkPalette.mid),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('The program'),
              const SizedBox(height: 10),
              Text(
                'A training program in operational security: briefs in '
                'order, scenario drills under pressure, documented '
                'cases, and a final exam. It teaches defence — '
                'deciding deliberately who gets to know what.',
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 14),
              StatRow(label: 'Chapters', value: '${c.chapters.length}'),
              StatRow(label: 'Briefs', value: '${c.totalBriefs}'),
              StatRow(label: 'Scenario drills', value: '${c.scenarios.length}'),
              StatRow(label: 'Documented cases', value: '${c.cases.length}'),
              StatRow(
                label: 'Questions',
                value:
                    '${c.practiceQuestions.length + c.finalQuestions.length}',
              ),
              StatRow(label: 'Version', value: '3.0.0'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Privacy, structurally'),
              const SizedBox(height: 10),
              Text(
                'Agent-0 requests no network permission. There is no '
                'account, no analytics, no sync, and no payment. '
                'Progress, notes, and settings live in this app\'s '
                'private storage on this device, and can be wiped '
                'from Settings at any time. External references open '
                'in your own browser so you can verify before you '
                'trust.',
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AboutDeveloperScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const AboutDeveloperScreen({
    super.key,
    required this.state,
    required this.nav,
  });

  Future<void> _open(BuildContext context, String url) async {
    final ok = await PlatformBridge.openUrl(url);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No app on this device can open that link.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: 'About the developer',
          title: 'Aby Bijo',
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cybersecurity enthusiast and software and app '
                'developer. BCA Honours student at Mar Augustinos '
                'College, Ramapuram, under Mahatma Gandhi University, '
                'Kottayam.',
                style: TypeScale.body.copyWith(color: InkPalette.soft),
              ),
              const SizedBox(height: 12),
              Text(
                'Builds software offline first, private by default, '
                'and honest about what it can and cannot do.',
                style: TypeScale.body.copyWith(color: InkPalette.mid),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GhostButton(
                label: 'GitHub',
                reduceMotion: state.reduceMotion,
                onTap: () =>
                    _open(context, 'https://github.com/AbyBijo/Agent-zero'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GhostButton(
                label: 'Website',
                reduceMotion: state.reduceMotion,
                onTap: () => _open(context, 'https://abybijo.web.app'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GhostButton(
          label: 'Instagram — @aby_bijo',
          reduceMotion: state.reduceMotion,
          onTap: () =>
              _open(context, 'https://www.instagram.com/aby_bijo/'),
        ),
      ],
    );
  }
}
