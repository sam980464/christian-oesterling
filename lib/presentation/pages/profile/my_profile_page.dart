import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:music_swap/app.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';
import 'package:music_swap/presentation/pages/profile/legal_page.dart';
import 'package:music_swap/services/notification_service.dart';

import '../../../core/di/service_locator.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../presentation/pages/ads/ad_form_page.dart';
import '../../../presentation/viewmodels/auth_viewmodel.dart';

class MyProfilePage extends ConsumerStatefulWidget {
  const MyProfilePage({super.key});

  @override
  ConsumerState<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends ConsumerState<MyProfilePage> {
  final _pushNotifications = ValueNotifier<bool>(true);
  final _emailNotifications = ValueNotifier<bool>(true);
  late Future<String> _usernameFuture;

  @override
  void initState() {
    super.initState();
    _loadNotificationPrefs();
    final uid = sl<IAuthRepository>().currentUser?.uid;
    _usernameFuture = uid != null ? _getUsername(uid) : Future.value('N/A');
  }

  @override
  void dispose() {
    _pushNotifications.dispose();
    _emailNotifications.dispose();
    super.dispose();
  }

  Future<void> _loadNotificationPrefs() async {
    final uid = sl<IAuthRepository>().currentUser?.uid;
    if (uid == null) return;
    final data = await sl<IAuthRepository>().getUserData(uid);
    if (data != null && mounted) {
      _pushNotifications.value = data['pushNotifications'] ?? true;
      _emailNotifications.value = data['emailNotifications'] ?? true;
    }
  }

  Future<void> _saveNotificationPref(String key, bool value) async {
    final uid = sl<IAuthRepository>().currentUser?.uid;
    if (uid == null) return;
    await sl<IAuthRepository>().saveUserField(uid, key, value);
  }

  Future<String> _getUsername(String uid) async {
    final data = await sl<IAuthRepository>().getUserData(uid);
    final username = data?['username']?.toString().trim() ?? '';
    if (username.isNotEmpty) return username;
    return sl<IAuthRepository>().currentUser?.displayName ?? 'N/A';
  }

  Future<void> _changeEmail(BuildContext context) async {
    final newEmailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool loading = false;
    String? error;
    final l10n = context.l10n;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(l10n.changeEmailTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: newEmailCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.changeEmailNewEmail),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? l10n.changeEmailEnterNew
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.changeEmailCurrentPassword),
                  obscureText: true,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? l10n.changeEmailEnterPassword
                      : null,
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!,
                      style: const TextStyle(
                          color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.changeEmailCancel)),
            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDlgState(() { loading = true; error = null; });
                      try {
                        await sl<IAuthRepository>().changeEmail(
                          currentPassword: passwordCtrl.text.trim(),
                          newEmail: newEmailCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(l10n.changeEmailSuccessTitle),
                              content: Text(l10n.changeEmailSuccessBody(
                                  newEmailCtrl.text.trim())),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: Text(l10n.ok)),
                              ],
                            ),
                          );
                        }
                      } catch (e) {
                        setDlgState(() {
                          error = e.toString().replaceFirst(
                              RegExp(r'^.*Exception: '), '');
                          loading = false;
                        });
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.changeEmailUpdate),
            ),
          ],
        ),
      ),
    );
    newEmailCtrl.dispose();
    passwordCtrl.dispose();
  }

  Future<void> _changePassword(BuildContext context) async {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool loading = false;
    String? error;
    final l10n = context.l10n;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(l10n.changePasswordTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentPassCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.changePasswordCurrent),
                  obscureText: true,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? l10n.changePasswordEnterCurrent
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newPassCtrl,
                  decoration:
                      InputDecoration(labelText: l10n.changePasswordNew),
                  obscureText: true,
                  validator: (v) =>
                      v == null || v.trim().length < 6
                          ? l10n.passwordTooShort
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmPassCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.changePasswordConfirm),
                  obscureText: true,
                  validator: (v) => v != newPassCtrl.text
                      ? l10n.changePasswordMismatch
                      : null,
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!,
                      style: const TextStyle(
                          color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.changeEmailCancel)),
            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDlgState(() { loading = true; error = null; });
                      try {
                        await sl<IAuthRepository>().changePassword(
                          currentPassword: currentPassCtrl.text.trim(),
                          newPassword: newPassCtrl.text.trim(),
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    l10n.changePasswordSuccess)),
                          );
                        }
                      } catch (e) {
                        setDlgState(() {
                          error = e.toString().replaceFirst(
                              RegExp(r'^.*Exception: '), '');
                          loading = false;
                        });
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.changePasswordUpdate),
            ),
          ],
        ),
      ),
    );
    currentPassCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteAccountTitle),
        content: Text(l10n.deleteAccountConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.changeEmailCancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAccountDelete,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(authViewModelProvider.notifier).logout();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deleteAccountSuccess)),
        );
        context.replace('/');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deleteAccountError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = sl<IAuthRepository>().currentUser;
    final l10n = context.l10n;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue[100],
                child: const Icon(Icons.person,
                    size: 50, color: Colors.blue),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                user?.email ?? 'Guest',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            if (user != null)
              FutureBuilder<String>(
                future: _usernameFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2));
                  }
                  return Center(
                    child: Text(
                      '${l10n.profileUsername}: ${snapshot.data ?? "N/A"}',
                      style: const TextStyle(
                          fontSize: 14, color: Colors.black54),
                    ),
                  );
                },
              )
            else
              Center(
                child: Text(
                  '${l10n.profileUsername}: N/A',
                  style: const TextStyle(
                      fontSize: 14, color: Colors.black54),
                ),
              ),
            const SizedBox(height: 8),
            const Divider(),
            Text(l10n.profileNotifications,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: _pushNotifications,
              builder: (_, push, __) => SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined,
                    color: Colors.blue),
                title: Text(l10n.profilePushNotifications),
                value: push,
                onChanged: (val) {
                  _pushNotifications.value = val;
                  _saveNotificationPref('pushNotifications', val);
                  if (val) {
                    NotificationService.enableToken();
                  } else {
                    NotificationService.deleteToken();
                  }
                },
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _emailNotifications,
              builder: (_, email, __) => SwitchListTile(
                secondary: const Icon(Icons.email_outlined,
                    color: Colors.blue),
                title: Text(l10n.profileEmailNotifications),
                value: email,
                onChanged: (val) {
                  _emailNotifications.value = val;
                  _saveNotificationPref('emailNotifications', val);
                },
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            Text(l10n.profileAccount,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.email_outlined,
                  color: Colors.blue),
              title: Text(l10n.profileChangeEmail),
              onTap: () => _changeEmail(context),
            ),
            ListTile(
              leading:
                  const Icon(Icons.lock_outline, color: Colors.blue),
              title: Text(l10n.profileChangePassword),
              onTap: () => _changePassword(context),
            ),
            ListTile(
              leading:
                  const Icon(Icons.delete, color: Colors.red),
              title: Text(l10n.profileDeleteAccount),
              onTap: () => _deleteAccount(context),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent,
                  color: Colors.red),
              title: Text(l10n.profileContactSupport),
              subtitle: const Text('christianoesterling@gmx.de'),
              onTap: () async {
                final uri = Uri(
                  scheme: 'mailto',
                  path: 'christianoesterling@gmx.de',
                  queryParameters: {
                    'subject': 'MusicSwap Support Request'
                  },
                );
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
            ),
            const SizedBox(height: 8),
            const Divider(),
            _LanguageTile(),
            const SizedBox(height: 8),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.gavel_outlined, color: Colors.blue),
              title: Text(l10n.profileLegal),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LegalPage()),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            // ── Publisher section (only for publisher role) ──
            Consumer(
              builder: (ctx, r, _) {
                if (r.watch(userRoleProvider).valueOrNull != UserRole.publisher) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ctx.l10n.publisherSection,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ListTile(
                      leading: const Icon(Icons.campaign_outlined,
                          color: Color(0xFF2563EB)),
                      title: Text(ctx.l10n.createAdvertisement),
                      subtitle: Text(ctx.l10n.publishAdvertisementSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(builder: (_) => const AdFormPage()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                  ],
                );
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.logout, color: Colors.red),
              title: Text(l10n.profileLogout),
              onTap: () async {
                await ref
                    .read(authViewModelProvider.notifier)
                    .logout();
                if (context.mounted) {
                  Navigator.of(context).pop();
                  context.go('/');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Language Tile ────────────────────────────────────────────────────────────

class _LanguageTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context);

    return ListTile(
      leading: const Icon(Icons.language, color: Colors.blue),
      title: const Text('Language'),
      trailing: PopupMenuButton<Locale>(
        onSelected: (locale) => MusicMarketApp.setLocale(context, locale),
        itemBuilder: (_) => [
          _item(const Locale('en'), 'English', current),
          _item(const Locale('de'), 'Deutsch', current),
        ],
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current.languageCode == 'de' ? 'Deutsch' : 'English',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<Locale> _item(Locale locale, String label, Locale current) {
    final selected = current.languageCode == locale.languageCode;
    return PopupMenuItem<Locale>(
      value: locale,
      child: Row(
        children: [
          if (selected)
            const Icon(Icons.check, size: 16, color: Colors.blue)
          else
            const SizedBox(width: 16),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
