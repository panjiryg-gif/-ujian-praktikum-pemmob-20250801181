import 'package:flutter/material.dart';
import '../models/event_registration.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final String nim;
  final ApiService _apiService;
  final LocalStorageService _storageService;
  final LocationService _locationService;

  AppState({
    required this.nim,
    ApiService? apiService,
    LocalStorageService? storageService,
    LocationService? locationService,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? LocalStorageService(),
        _locationService = locationService ?? LocationService();

  List<EventRegistration> _events = [];
  bool _isLoading = false;
  bool _isDarkMode = false;
  Locale _locale = const Locale('en');

  List<EventRegistration> get events => List.unmodifiable(_events);
  List<EventRegistration> get joinedEvents =>
      _events.where((e) => e.isRegistered).toList();
  int get joinedCount => countRegisteredEvents(_events);
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  Locale get locale => _locale;

  static int countRegisteredEvents(List<EventRegistration> list) {
    return list.where((item) => item.isRegistered).length;
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleLanguage() {
    _locale = _locale.languageCode == 'en'
        ? const Locale('id')
        : const Locale('en');
    notifyListeners();
  }

  Future<void> initializeEvents() async {
    _isLoading = true;
    notifyListeners();
    try {
      final saved = await _storageService.loadEvents();
      if (saved.isNotEmpty) {
        _events = saved;
      } else {
        final fetched = await _apiService.fetchInitialEvents();
        _events = fetched;
        await _storageService.saveEvents(_events);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerForEvent({
    required int eventId,
    required String studentName,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final coords = await _locationService.getCurrentCoordinates();
      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx == -1) return;

      final target = _events[idx];
      await _apiService.registerEventPost(
        nim: nim,
        studentName: studentName,
        event: target,
        latitude: coords.latitude,
        longitude: coords.longitude,
      );

      _events[idx] = target.copyWith(
        studentName: studentName,
        description: '${target.description} [$nim]',
        isRegistered: true,
        latitude: coords.latitude,
        longitude: coords.longitude,
      );
      await _storageService.saveEvents(_events);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelRegistration(int eventId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.cancelRegistrationDelete(eventId);
      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx != -1) {
        _events[idx] = _events[idx].copyWith(
          isRegistered: false,
          studentName: '',
        );
        await _storageService.saveEvents(_events);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}