import 'package:image_picker/image_picker.dart';
import '../domain/profile_repository.dart';
import 'preferences_data_source.dart';
import 'storage_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final PreferencesDataSource _prefs;
  final StorageDataSource _storage;

  ProfileRepositoryImpl(this._prefs, this._storage);

  @override
  Future<String> getTheme() => _prefs.getTheme();

  @override
  Future<void> saveTheme(String theme) => _prefs.saveTheme(theme);

  @override
  Future<String> getLanguage() => _prefs.getLanguage();

  @override
  Future<void> saveLanguage(String language) => _prefs.saveLanguage(language);

  @override
  Future<String> uploadProfilePhoto(XFile xfile) =>
      _storage.uploadProfilePhoto(xfile);
}
