import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_registration.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<EventRegistration>> fetchInitialEvents() async {
    final response = await http.get(Uri.parse('$_baseUrl?_limit=5'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load events');
    }
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return EventRegistration(
        id: (map['id'] as num).toInt(),
        studentName: '',
        eventName: (map['title'] as String?) ?? 'Campus Event',
        description: (map['body'] as String?) ?? '',
        isRegistered: false,
        latitude: 0.0,
        longitude: 0.0,
      );
    }).toList();
  }

  Future<void> registerEventPost({
    required String nim,
    required String studentName,
    required EventRegistration event,
    required double latitude,
    required double longitude,
  }) async {
    final payload = {
      'studentName': studentName,
      'eventName': event.eventName,
      'description': '${event.description} - NIM: $nim',
      'latitude': latitude,
      'longitude': longitude,
      'userId': 1,
    };

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to register event');
    }
  }

  Future<void> cancelRegistrationDelete(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to cancel registration');
    }
  }
}
