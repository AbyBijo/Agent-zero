import 'package:flutter/material.dart';

import '../nav.dart';
import '../state.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';

class CasesScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const CasesScreen({super.key, required this.state, required this.nav});

  @override
  Widget build(BuildContext context) {
    final cases = state.content!.cases;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: cases.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return ScreenHeader(
            eyebrow: 'Intel · ${cases.length} cases',
            title: 'Case archive',
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          );
        }
        final c = cases[i - 1];
        final linkedDone =
            c.briefKey == null || state.completedBriefs.contains(c.briefKey);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Pressable(
            reduceMotion: state.reduceMotion,
            semanticLabel: c.title,
            onTap: () {
              if (linkedDone) {
                nav.push(AppRoute(RouteKind.caseDetail, caseId: c.id));
              } else {
                final brief = state.content!.briefByKey(c.briefKey!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      brief == null
                          ? 'Locked until its brief is complete.'
                          : 'Locked. Complete "${brief.title}" first.',
                    ),
                  ),
                );
              }
            },
            child: Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.title,
                          style: TypeScale.title.copyWith(
                            color: linkedDone ? InkPalette.white : InkPalette.dim,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          linkedDone ? c.summary : 'Locked · ${c.year}',
                          style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    c.year,
                    style: TypeScale.bodySmall.copyWith(color: InkPalette.dim),
                    maxLines: 1,
                    softWrap: false,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CaseDetailScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  final String caseId;
  const CaseDetailScreen({
    super.key,
    required this.state,
    required this.nav,
    required this.caseId,
  });

  @override
  Widget build(BuildContext context) {
    final matches = state.content!.cases.where((c) => c.id == caseId);
    if (matches.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ScreenHeader(
            eyebrow: 'Intel',
            title: 'Case not found',
            onBack: nav.back,
            reduceMotion: state.reduceMotion,
          ),
        ],
      );
    }
    final c = matches.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: 'Case · ${c.year}',
          title: c.title,
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        if (c.tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in c.tags)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: InkPalette.panel,
                      border: Border.all(color: InkPalette.rule),
                    ),
                    child: Text(
                      tag.toUpperCase(),
                      style: TypeScale.label.copyWith(color: InkPalette.mid),
                    ),
                  ),
              ],
            ),
          ),
        Text(c.summary, style: TypeScale.bodyLarge.copyWith(color: InkPalette.soft)),
        const SizedBox(height: 18),
        Text(c.details, style: TypeScale.body.copyWith(color: InkPalette.soft)),
        if (c.lessons.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Eyebrow('Lessons for a defender'),
          const SizedBox(height: 10),
          for (final lesson in c.lessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('▸ ', style: TypeScale.body.copyWith(color: InkPalette.mid)),
                  Expanded(
                    child: Text(
                      lesson,
                      style: TypeScale.body.copyWith(color: InkPalette.soft),
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (c.source.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Eyebrow('Source'),
          const SizedBox(height: 8),
          Text(c.source, style: TypeScale.bodySmall.copyWith(color: InkPalette.dim)),
        ],
      ],
    );
  }
}

class ResourcesScreen extends StatelessWidget {
  final AppState state;
  final NavController nav;
  const ResourcesScreen({super.key, required this.state, required this.nav});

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
    final resources = state.content!.resources;
    final categories = <String>[];
    for (final r in resources) {
      if (!categories.contains(r.category)) categories.add(r.category);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ScreenHeader(
          eyebrow: 'Intel · ${resources.length} resources',
          title: 'Resources',
          onBack: nav.back,
          reduceMotion: state.reduceMotion,
        ),
        Text(
          'Vetted tools, books, and organisations. Links open in your '
          'own browser — verify before you trust.',
          style: TypeScale.body.copyWith(color: InkPalette.mid),
        ),
        const SizedBox(height: 18),
        for (final category in categories) ...[
          Eyebrow(category),
          const SizedBox(height: 10),
          for (final r in resources.where((e) => e.category == category))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                reduceMotion: state.reduceMotion,
                semanticLabel: r.name,
                onTap: () => _open(context, r.url),
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name, style: TypeScale.title),
                      if (r.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          r.description,
                          style: TypeScale.bodySmall.copyWith(color: InkPalette.mid),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        r.url,
                        style: TypeScale.bodySmall.copyWith(color: InkPalette.dim),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
