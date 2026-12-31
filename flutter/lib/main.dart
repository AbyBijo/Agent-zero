import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'content.dart';
import 'nav.dart';
import 'screens/boot_onboarding.dart';
import 'screens/shell.dart';
import 'state.dart';
import 'storage.dart';
import 'theme.dart';

/// Boot result: content + state, or an honest error with retry.
class BootData {
  final Content content;
  final AppState state;
  const BootData(this.content, this.state);
}

typedef BootLoader = Future<BootData> Function();

Future<BootData> _defaultBoot() async {
  final results = await Future.wait<dynamic>([
    Content.load(),
    PlatformBridge.filesDir(),
  ]).timeout(const Duration(seconds: 20));
  final content = results[0] as Content;
  final dir = results[1] as String?;
  final state = AppState(content: content);
  if (dir != null) {
    state.loadFromDir(dir);
  }
  return BootData(content, state);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Chain error handlers, never replace them: replacing hides
  // layout errors from the test recorder and from the user while
  // frames keep erroring (a hard lesson from Thoughts).
  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    previousFlutterError?.call(details);
  };
  final previousPlatformError = ui.PlatformDispatcher.instance.onError;
  ui.PlatformDispatcher.instance.onError = (error, stack) {
    final handled = previousPlatformError?.call(error, stack) ?? false;
    return handled;
  };
  SystemChrome.setSystemUIOverlayStyle(agent0SystemUi);
  runApp(const Agent0App());
}

class Agent0App extends StatefulWidget {
  final BootLoader loader;
  const Agent0App({super.key, this.loader = _defaultBoot});

  @override
  State<Agent0App> createState() => _Agent0AppState();
}

class _Agent0AppState extends State<Agent0App> {
  late Future<BootData> _boot;
  bool _retryBusy = false;
  final NavController _nav = NavController();
  bool _tourOffered = false;

  @override
  void initState() {
    super.initState();
    _boot = widget.loader();
  }

  void _retry() {
    setState(() {
      _retryBusy = true;
      _boot = widget.loader().whenComplete(() {
        if (mounted) setState(() => _retryBusy = false);
      });
    });
  }

  void _afterOnboarding(AppState state) {
    setState(() {});
    if (!state.tourCompleted && !_tourOffered) {
      _tourOffered = true;
      final firstChapter = state.content!.chapters.first;
      _nav.openTour(
        firstChapterId: firstChapter.id,
        firstBriefId: firstChapter.briefs.first.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agent-0',
      debugShowCheckedModeBanner: false,
      theme: buildAgent0Theme(),
      home: FutureBuilder<BootData>(
        future: _boot,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return BootScreen(
              error:
                  'The bundled curriculum could not be loaded. '
                  'Nothing was changed on this device.\n\n${snapshot.error}',
              onRetry: _retry,
              retryBusy: _retryBusy,
            );
          }
          if (!snapshot.hasData) {
            return const BootScreen();
          }
          final data = snapshot.data!;
          final state = data.state;
          if (!state.onboarded) {
            return OnboardingScreen(
              state: state,
              content: data.content,
              onComplete: () => _afterOnboarding(state),
            );
          }
          return ShellScreen(state: state, nav: _nav);
        },
      ),
    );
  }
}
