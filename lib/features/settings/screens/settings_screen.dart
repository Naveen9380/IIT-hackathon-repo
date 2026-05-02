// ============================================================
// RoadSoS — Settings Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(userSettingsProvider);
    _nameCtrl = TextEditingController(text: settings.userName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(userSettingsProvider);
    final settingsNotifier = ref.read(userSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section('Your Profile'),
            _card(
              child: Column(
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Your Name',
                      helperText: 'Included in SMS alerts',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (v) =>
                        settingsNotifier.setUserName(v.trim()),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () =>
                          settingsNotifier.setUserName(_nameCtrl.text.trim()),
                      child: const Text('Save Name'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _section('Alert Preferences'),
            _card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: settings.smsEnabled,
                    onChanged: (v) => settingsNotifier.setSmsEnabled(v),
                    title: Text('SMS Alerts', style: AppTheme.titleLarge),
                    subtitle: Text(
                      'Send SMS on SOS (works offline)',
                      style: AppTheme.bodySmall,
                    ),
                    activeColor: AppTheme.primaryRed,
                  ),
                  const Divider(color: AppTheme.borderDark),
                  SwitchListTile(
                    value: settings.whatsAppEnabled,
                    onChanged: (v) => settingsNotifier.setWhatsAppEnabled(v),
                    title: Text('WhatsApp Alerts', style: AppTheme.titleLarge),
                    subtitle: Text(
                      'Also send via WhatsApp (requires internet)',
                      style: AppTheme.bodySmall,
                    ),
                    activeColor: AppTheme.primaryRed,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _section('Language'),
            _card(
              child: Column(
                children: AppConstants.supportedLanguages.map((lang) {
                  final isSelected = settings.language == lang['code'];
                  return ListTile(
                    title: Text(lang['name']!, style: AppTheme.titleLarge),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppTheme.primaryRed)
                        : const Icon(Icons.circle_outlined,
                            color: AppTheme.textHint),
                    onTap: () => settingsNotifier.setLanguage(lang['code']!),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            _section('Emergency Numbers (India)'),
            _card(
              child: Column(
                children: [
                  _emergencyRow('🚑', 'Ambulance', '108'),
                  const Divider(color: AppTheme.borderDark),
                  _emergencyRow('👮', 'Police', '100'),
                  const Divider(color: AppTheme.borderDark),
                  _emergencyRow('🔥', 'Fire Brigade', '101'),
                  const Divider(color: AppTheme.borderDark),
                  _emergencyRow('🆘', 'National Emergency', '112'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _section('About'),
            _card(
              child: Column(
                children: [
                  ListTile(
                    title: Text('Version', style: AppTheme.titleLarge),
                    trailing: Text(AppConstants.appVersion,
                        style: AppTheme.bodyMedium),
                  ),
                  const Divider(color: AppTheme.borderDark),
                  ListTile(
                    title: Text('Privacy Policy', style: AppTheme.titleLarge),
                    trailing: const Icon(Icons.open_in_new_rounded,
                        color: AppTheme.textHint, size: 18),
                    onTap: () async {
                      // TODO: Replace with actual privacy policy URL
                      final uri = Uri.parse('https://roadsos.in/privacy');
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    },
                  ),
                  const Divider(color: AppTheme.borderDark),
                  ListTile(
                    title: Text('Open Source Licenses',
                        style: AppTheme.titleLarge),
                    onTap: () => showLicensePage(context: context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title.toUpperCase(),
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.textHint,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _card({required Widget child}) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderDark),
        ),
        child: child,
      );

  Widget _emergencyRow(String icon, String label, String number) {
    return ListTile(
      leading: Text(icon, style: const TextStyle(fontSize: 24)),
      title: Text(label, style: AppTheme.titleLarge),
      trailing: Text(
        number,
        style: AppTheme.headlineMedium.copyWith(color: AppTheme.primaryRed),
      ),
      onTap: () async {
        final uri = Uri(scheme: 'tel', path: number);
        if (await canLaunchUrl(uri)) await launchUrl(uri);
      },
    );
  }
}
