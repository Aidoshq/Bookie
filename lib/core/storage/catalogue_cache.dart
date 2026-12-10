import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CatalogueCache {
  Future<File> _file() async => File(
    '${(await getApplicationDocumentsDirectory()).path}/bookie_catalogue.json',
  );
  Future<void> write(String query, List<Map<String, dynamic>> data) async {
    final value = jsonEncode({'query': query, 'items': data});
    if (kIsWeb) {
      await SharedPreferencesAsync().setString('bookie_cache', value);
    } else {
      await (await _file()).writeAsString(value, flush: true);
    }
  }

  Future<List<dynamic>?> read(String query) async {
    try {
      final String? value;
      if (kIsWeb) {
        value = await SharedPreferencesAsync().getString('bookie_cache');
      } else {
        final file = await _file();
        value = await file.exists() ? await file.readAsString() : null;
      }
      if (value == null) return null;
      final json = jsonDecode(value) as Map<String, dynamic>;
      return json['query'] == query ? json['items'] as List<dynamic> : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
