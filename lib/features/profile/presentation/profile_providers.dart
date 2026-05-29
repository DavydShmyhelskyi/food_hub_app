import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/preferences_data_source.dart';
import '../data/profile_repository_impl.dart';
import '../data/storage_data_source.dart';
import '../domain/profile_repository.dart';

// ─── Repository providers ────────────────────────────────────────────────────

final preferencesDataSourceProvider = Provider<PreferencesDataSource>(
  (_) => PreferencesDataSource(),
);

final storageDataSourceProvider = Provider<StorageDataSource>(
  (_) => StorageDataSource(),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(
    ref.watch(preferencesDataSourceProvider),
    ref.watch(storageDataSourceProvider),
  ),
);

// ─── Firestore user-profile stream ───────────────────────────────────────────
// Streams the users/{uid} document in real-time.

final userProfileStreamProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final user = authAsync.value;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snap) => snap.data());
});

// ─── Settings ────────────────────────────────────────────────────────────────

class SettingsState {
  final ThemeMode themeMode;
  final String languageCode;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'en',
  });

  SettingsState copyWith({ThemeMode? themeMode, String? languageCode}) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
      );
}

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() async {
    final repo = ref.watch(profileRepositoryProvider);
    final theme = await repo.getTheme();
    final lang = await repo.getLanguage();
    return SettingsState(
      themeMode: _parseTheme(theme),
      languageCode: lang,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.saveTheme(_themeString(mode));
    state = AsyncData((state.value ?? const SettingsState()).copyWith(themeMode: mode));
  }

  Future<void> setLanguage(String code) async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.saveLanguage(code);
    state = AsyncData((state.value ?? const SettingsState()).copyWith(languageCode: code));
  }

  ThemeMode _parseTheme(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

// ─── Photo upload notifier ────────────────────────────────────────────────────
// State = String? (the base64-encoded photo string on success, null before any upload)

class ProfileNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<void> uploadPhoto(XFile xfile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<String?>(
      () => ref.read(profileRepositoryProvider).uploadProfilePhoto(xfile),
    );
  }
}

final profileNotifierProvider = AsyncNotifierProvider<ProfileNotifier, String?>(
  ProfileNotifier.new,
);
