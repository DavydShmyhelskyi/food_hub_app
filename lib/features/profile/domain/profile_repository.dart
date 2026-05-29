import 'package:image_picker/image_picker.dart';

abstract class ProfileRepository {
  Future<String> getTheme();
  Future<void> saveTheme(String theme);
  Future<String> getLanguage();
  Future<void> saveLanguage(String language);
  /// Uploads a photo and returns the public download URL.
  /// Throws on failure — never returns null silently.
  Future<String> uploadProfilePhoto(XFile xfile);
}
