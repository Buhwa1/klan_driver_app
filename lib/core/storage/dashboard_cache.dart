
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
  for (final name in ['driver', 'performance']) {
    try {
      final file = await _file(name);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Cache cleanup should not prevent logout.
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
