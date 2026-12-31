import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Native bridge. One MethodChannel, house pattern from Thoughts.
/// Every call carries a short timeout so a stuck native side can
/// never hang the boot sequence on a real device.
class PlatformBridge {
  static const MethodChannel _channel = MethodChannel('agent0/platform');
  static const Duration _timeout = Duration(seconds: 2);

  /// App-private files directory. Null when unavailable (tests,
  /// desktop preview) — callers must handle that honestly.
  static Future<String?> filesDir() async {
    try {
      return await _channel
          .invokeMethod<String>('getFilesDir')
          .timeout(_timeout);
    } catch (_) {
      return null;
    }
  }

  /// Hand a link to the system browser/mail app. The app itself has
  /// no INTERNET permission and fetches nothing.
  static Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel
          .invokeMethod<bool>('openUrl', {'url': url})
          .timeout(_timeout);
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}

/// Synchronous JSON state file in the app-private directory.
///
/// Persistence is deliberately synchronous with an atomic
/// tmp-then-rename write: an earlier app queued writes
/// asynchronously and a reload could resurrect deleted data from a
/// stale snapshot. Here, when a mutation returns, it is on disk.
class StateFile {
  final String dirPath;
  const StateFile(this.dirPath);

  File get _file => File('$dirPath/agent0_state.json');
  File get _tmp => File('$dirPath/agent0_state.json.tmp');

  /// Parsed state map, or an empty map when no file exists yet.
  /// A corrupt file is renamed aside (never silently destroyed)
  /// and reported via [onCorrupt] so the UI can surface it.
  Map<String, dynamic> read({void Function(String message)? onCorrupt}) {
    final f = _file;
    if (!f.existsSync()) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(f.readAsStringSync());
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('state root is not an object');
    } catch (e) {
      final aside = File(
        '$dirPath/agent0_state.corrupt-${DateTime.now().millisecondsSinceEpoch}.json',
      );
      try {
        f.renameSync(aside.path);
      } catch (_) {
        // If even the rename fails, still start clean rather than
        // crash-looping on an unreadable file.
      }
      onCorrupt?.call('Saved state was unreadable and was set aside.');
      return <String, dynamic>{};
    }
  }

  /// Atomic synchronous write. Throws on failure so callers surface
  /// the error instead of pretending the save happened.
  void write(Map<String, dynamic> state) {
    final tmp = _tmp;
    tmp.writeAsStringSync(jsonEncode(state), flush: true);
    tmp.renameSync(_file.path);
  }

  void delete() {
    if (_file.existsSync()) _file.deleteSync();
    if (_tmp.existsSync()) _tmp.deleteSync();
  }
}
