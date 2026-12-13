import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class DashboardCache {
  Future<File> _file(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$name.json');
  }

  Future<void> save(String name, Map<String, dynamic> data) async {
    final file = await _file(name);
    await file.writeAsString(jsonEncode(data), flush: true);
  }

  Future<void> clear() async {
    final directory = await getApplicationDocumentsDirectory();

    if (!await directory.exists()) return;

    final files = directory.listSync();

    for (final entity in files) {
      if (entity is! File) continue;

      final name = entity.uri.pathSegments.last;

      final isDashboardCache = name == 'driver.json' ||
          name == 'performance.json' ||
          RegExp(r'^records_[a-zA-Z0-9_-]+_\d+\.json$').hasMatch(name);

      if (isDashboardCache) {
        try {
          await entity.delete();
        } catch (_) {
          // Continue cleaning up other cache files.
        }
      }
    }
  }

  Future<Map<String, dynamic>?> read(String name) async {
    try {
      final file = await _file(name);

      if (!await file.exists()) return null;

      final content = await file.readAsString();
      return Map<String, dynamic>.from(jsonDecode(content));
    } catch (_) {
      return null;
    }
  }

  Future<DateTime?> lastModified(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      return await file.lastModified();
    } catch (_) {
      return null;
    }
  }
}
