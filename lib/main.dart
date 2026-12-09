import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'models/event_registration.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(nim: '20250801181')..initializeEvents(),
      child: const CampusEventsApp(),
    ),
  );
}

class CampusEventsApp extends StatelessWidget {
  const CampusEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isId = appState.locale.languageCode == 'id';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: isId ? 'Kegiatan Kampus' : 'Campus Events',
      locale: appState.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('id'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const SplashPage(),
    );
  }
}

// 1. SPLASH SCREEN
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShellPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isId = context.watch<AppState>().locale.languageCode == 'id';
    return Scaffold(
      backgroundColor: Colors.teal,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_available, size: 72, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              isId ? 'Kegiatan Kampus' : 'Campus Events',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// SHELL NAVIGASI (List, Summary, Profile)
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isId = state.locale.languageCode == 'id';

    final pages = [
      const EventListPage(),
      const RegisteredSummaryPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.list_alt),
            label: isId ? 'Daftar Event' : 'Events',
          ),
          NavigationDestination(
            icon: const Icon(Icons.check_circle_outline),
            label: isId ? 'Ringkasan' : 'Summary',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: isId ? 'Profil' : 'Profile',
          ),
        ],
      ),
    );
  }
}

// 2. EVENT LIST PAGE
class EventListPage extends StatelessWidget {
  const EventListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isId = state.locale.languageCode == 'id';

    return Scaffold(
      appBar: AppBar(
        title: Text(isId ? 'Kegiatan Kampus' : 'Campus Events'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: state.isLoading && state.events.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: state.events.length,
        itemBuilder: (context, index) {
          final event = state.events[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.withValues(alpha: 0.15),
                foregroundColor: Colors.teal,
                child: Icon(
                  event.isRegistered ? Icons.check : Icons.event,
                ),
              ),
              title: Text(
                event.eventName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                event.isRegistered
                    ? (isId ? 'Sudah terdaftar' : 'Registered')
                    : event.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailFormPage(eventId: event.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// 3. EVENT DETAIL & REGISTRATION FORM PAGE
class EventDetailFormPage extends StatefulWidget {
  final int eventId;
  const EventDetailFormPage({super.key, required this.eventId});

  @override
  State<EventDetailFormPage> createState() => _EventDetailFormPageState();
}

class _EventDetailFormPageState extends State<EventDetailFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _initializedName = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isId = state.locale.languageCode == 'id';

    final EventRegistration? event = state.events
        .cast<EventRegistration?>()
        .firstWhere((e) => e?.id == widget.eventId, orElse: () => null);

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: Text(isId ? 'Detail Event' : 'Event Detail')),
        body: Center(child: Text(isId ? 'Event tidak ditemukan' : 'Event not found')),
      );
    }

    if (!_initializedName && event.studentName.isNotEmpty) {
      _nameController.text = event.studentName;
      _initializedName = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isId ? 'Detail & Pendaftaran' : 'Detail & Registration'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            event.eventName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(event.description),
          const SizedBox(height: 12),
          if (event.latitude != 0.0 || event.longitude != 0.0)
            Text(
              '${isId ? 'Lokasi' : 'Location'}: ${event.latitude.toStringAsFixed(4)}, ${event.longitude.toStringAsFixed(4)}',
              style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w500),
            ),
          const SizedBox(height: 20),
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: isId ? 'Nama Mahasiswa' : 'Student Name',
                hintText: isId ? 'Masukkan nama mahasiswa' : 'Enter student name',
                border: const OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return isId
                      ? 'Nama mahasiswa wajib diisi'
                      : 'Student name is required';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: state.isLoading
                ? null
                : () async {
              if (!_formKey.currentState!.validate()) return;
              await state.registerForEvent(
                eventId: event.id,
                studentName: _nameController.text.trim(),
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isId ? 'Berhasil mendaftar!' : 'Registered successfully!',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.how_to_reg),
            label: Text(isId ? 'Daftar' : 'Register'),
          ),
          if (event.isRegistered) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: state.isLoading
                  ? null
                  : () async {
                await state.cancelRegistration(event.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isId
                          ? 'Pendaftaran dibatalkan'
                          : 'Registration cancelled',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.cancel_outlined),
              label: Text(isId ? 'Batalkan Pendaftaran' : 'Cancel Registration'),
            ),
          ],
        ],
      ),
    );
  }
}

// 4. REGISTERED SUMMARY PAGE
class RegisteredSummaryPage extends StatelessWidget {
  const RegisteredSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isId = state.locale.languageCode == 'id';
    final joined = state.joinedEvents;

    return Scaffold(
      appBar: AppBar(
        title: Text(isId ? 'Ringkasan Pendaftaran' : 'Registration Summary'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${isId ? 'Kegiatan Diikuti' : 'Joined Events'}: ${state.joinedCount}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
          Expanded(
            child: joined.isEmpty
                ? Center(
              child: Text(
                isId
                    ? 'Belum ada kegiatan yang diikuti'
                    : 'No joined events yet',
              ),
            )
                : ListView.builder(
              itemCount: joined.length,
              itemBuilder: (context, index) {
                final item = joined[index];
                return ListTile(
                  leading: const Icon(Icons.verified, color: Colors.teal),
                  title: Text(item.eventName),
                  subtitle: Text(
                    '${item.studentName} â€¢ (${item.latitude.toStringAsFixed(2)}, ${item.longitude.toStringAsFixed(2)})',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 5. PROFILE & SETTINGS PAGE
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isId = state.locale.languageCode == 'id';

    return Scaffold(
      appBar: AppBar(
        title: Text(isId ? 'Profil' : 'Profile'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                child: Icon(Icons.person),
              ),
              title: Text(isId ? 'Mahasiswa (NIM Ganjil)' : 'Student (Odd NIM)'),
              subtitle: Text('NIM: ${state.nim}'),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(isId ? 'Mode Gelap' : 'Dark Mode'),
            value: state.isDarkMode,
            onChanged: (_) => state.toggleDarkMode(),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(isId ? 'Bahasa / Language' : 'Language / Bahasa'),
            subtitle: Text(isId ? 'Indonesia (ID)' : 'English (EN)'),
            trailing: FilledButton(
              onPressed: () => state.toggleLanguage(),
              child: Text(isId ? 'EN' : 'ID'),
            ),
          ),
        ],
      ),
    );
  }
}
