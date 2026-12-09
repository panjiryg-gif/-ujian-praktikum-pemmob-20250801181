import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/event_registration.dart';

class LocalStorageService {
  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/events.json');
  }

  Future<List<EventRegistration>> loadEvents() async {
    final file = await _getFile();
    if (!await file.exists()) return [];
    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(content);
    return decoded
        .map((e) => EventRegistration.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveEvents(List<EventRegistration> events) async {
    final file = await _getFile();
    await file.writeAsString(jsonEncode(events.map((e) => e.toJson()).toList()));
  }
}
