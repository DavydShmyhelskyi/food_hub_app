import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/presentation/auth_providers.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
    final uploadState = ref.watch(profileNotifierProvider);

    // ── Real-time Firestore profile document ─────────────────────────────────
    final firestoreProfile = ref.watch(userProfileStreamProvider).value;
    final photoBase64 = firestoreProfile?['photoBase64'] as String?;

    // ── Listen for upload result → show SnackBar ─────────────────────────────
    ref.listen<AsyncValue<String?>>(profileNotifierProvider, (previous, next) {
      if (next.isLoading) return; // still in progress

      if (next.hasError) {
        final msg = next.error.toString();
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $msg'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: l.close,
              textColor: Theme.of(context).colorScheme.onError,
              onPressed: ScaffoldMessenger.of(context).hideCurrentSnackBar,
            ),
          ),
        );
      } else if (next.hasValue && next.value != null) {
        // value is the download URL — upload succeeded
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.profileUpdated)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),

            // ── Avatar with upload button ────────────────────────────────
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                // Show a progress ring around the avatar while uploading
                if (uploadState.isLoading)
                  const SizedBox(
                    width: 128,
                    height: 128,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                CircleAvatar(
                  radius: 56,
                  backgroundImage: photoBase64 != null
                      ? MemoryImage(base64Decode(photoBase64))
                      : null,
                  child: photoBase64 == null
                      ? const Icon(Icons.person, size: 56)
                      : null,
                ),
                FloatingActionButton.small(
                  heroTag: 'photo_fab',
                  onPressed: uploadState.isLoading
                      ? null
                      : () => _showPhotoOptions(context, ref, l),
                  child: uploadState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_alt),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text(
              user?.displayName ?? user?.email ?? '',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (user?.email != null)
              Text(
                user!.email!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),

            const SizedBox(height: 32),

            // ── Menu card ───────────────────────────────────────────────
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.favorite_border),
                    title: Text(l.myFavorites),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.favorites),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined),
                    title: Text(l.settings),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.logout,
                        color: Theme.of(context).colorScheme.error),
                    title: Text(
                      l.signOut,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                    ),
                    onTap: () => _confirmSignOut(context, ref, l),
                  ),
                ],
              ),
            ),

            // Debug: show last upload error if any (helps during development)
            if (uploadState.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: Theme.of(context).colorScheme.onErrorContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            uploadState.error.toString(),
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                                fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showPhotoOptions(
      BuildContext context, WidgetRef ref, AppLocalizations l) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.fromGallery),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(context, ref, l, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l.fromCamera),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(context, ref, l, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUpload(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    ImageSource source,
  ) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: source, imageQuality: 80);
      if (xfile == null) return; // user cancelled

      await ref.read(profileNotifierProvider.notifier).uploadPhoto(xfile);
    } catch (e) {
      // Unexpected picker-level error (e.g. permission denied by OS)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not pick image: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _confirmSignOut(
      BuildContext context, WidgetRef ref, AppLocalizations l) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.signOut),
        content: Text(l.confirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authNotifierProvider.notifier).signOut();
            },
            child: Text(l.signOut),
          ),
        ],
      ),
    );
  }
}
