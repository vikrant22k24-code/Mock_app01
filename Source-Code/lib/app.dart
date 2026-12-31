import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/user_profile.dart';
import 'models/vehicle_inspection.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AppRoute { welcome, login, register, home }

class AutomobileApp extends StatefulWidget {
  const AutomobileApp({super.key});

  @override
  State<AutomobileApp> createState() => _AutomobileAppState();
}

class _AutomobileAppState extends State<AutomobileApp> {
  static const _prefNameKey = 'user_name';
  static const _prefPhoneKey = 'user_phone';
  static const _prefEmailKey = 'user_email';
  static const _prefInspectionsKey = 'inspection_history_v1';

  _AppRoute _route = _AppRoute.welcome;
  UserProfile? _currentUser;
  final Map<String, UserProfile> _registeredUsers = {};
  final List<VehicleInspection> _inspections = [];

  @override
  void initState() {
    super.initState();
    _restoreState();
  }

  Future<void> _restoreState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_prefNameKey);
      final phone = prefs.getString(_prefPhoneKey) ?? '';
      final email = prefs.getString(_prefEmailKey);
      final rawInspections = prefs.getStringList(_prefInspectionsKey) ?? const [];

      final loadedInspections = <VehicleInspection>[];
      for (final raw in rawInspections) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          loadedInspections.add(VehicleInspection.fromJson(decoded));
        }
      }

      if (!mounted) return;
      setState(() {
        if (name != null && email != null) {
          _registeredUsers[email.toLowerCase()] = UserProfile(
            name: name,
            phone: phone,
            email: email,
          );
        }
        if (_inspections.isEmpty && loadedInspections.isNotEmpty) {
          _inspections.addAll(loadedInspections);
        }
      });
    } catch (_) {
      // Safe fallback when SharedPreferences is unavailable (e.g. widget tests).
    }
  }

  Future<void> _saveUser(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefNameKey, profile.name);
      await prefs.setString(_prefPhoneKey, profile.phone);
      await prefs.setString(_prefEmailKey, profile.email);
    } catch (_) {
      // Ignore storage errors so UI flow continues.
    }
  }

  Future<void> _saveInspections() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _inspections.map((i) => jsonEncode(i.toJson())).toList();
      await prefs.setStringList(_prefInspectionsKey, encoded);
    } catch (_) {
      // Ignore storage errors so UI flow continues.
    }
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final cleaned = local.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'User';
    return cleaned
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  void _handleLogin(String email, String password) {
    final key = email.toLowerCase();
    final existing = _registeredUsers[key];
    final profile = existing ??
        UserProfile(
          name: _nameFromEmail(email),
          phone: '',
          email: email,
        );
    setState(() {
      _currentUser = profile;
      _route = _AppRoute.home;
    });
  }

  void _handleRegister(UserProfile profile) {
    _registeredUsers[profile.email.toLowerCase()] = profile;
    _saveUser(profile);
    setState(() {
      _currentUser = profile;
      _route = _AppRoute.home;
    });
  }

  void _handleUpdateProfile(UserProfile updated) {
    final oldKey = _currentUser?.email.toLowerCase();
    if (oldKey != null && oldKey != updated.email.toLowerCase()) {
      _registeredUsers.remove(oldKey);
    }
    _registeredUsers[updated.email.toLowerCase()] = updated;
    _saveUser(updated);
    setState(() {
      _currentUser = updated;
    });
  }

  void _handleSaveInspection(VehicleInspection inspection) {
    setState(() {
      _inspections.insert(0, inspection);
    });
    _saveInspections();
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
      _route = _AppRoute.welcome;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_route) {
      _AppRoute.welcome => WelcomeScreen(
          onLoginTap: () => setState(() => _route = _AppRoute.login),
          onRegisterTap: () => setState(() => _route = _AppRoute.register),
        ),
      _AppRoute.login => LoginScreen(
          onLoginSuccess: _handleLogin,
          onGoToRegister: () => setState(() => _route = _AppRoute.register),
          onBack: () => setState(() => _route = _AppRoute.welcome),
        ),
      _AppRoute.register => RegisterScreen(
          onRegisterSuccess: _handleRegister,
          onGoToLogin: () => setState(() => _route = _AppRoute.login),
          onBack: () => setState(() => _route = _AppRoute.welcome),
        ),
      _AppRoute.home => HomeScreen(
          user: _currentUser ??
              const UserProfile(name: 'Guest', phone: '', email: 'guest@buyrightauto.com'),
          inspections: _inspections,
          onSaveInspection: _handleSaveInspection,
          onUpdateProfile: _handleUpdateProfile,
          onLogout: _handleLogout,
        ),
    };

    return MaterialApp(
      title: 'Automobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: page,
    );
  }
}
