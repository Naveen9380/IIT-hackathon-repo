// ============================================================
// RoadSoS — Severity Result Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/providers.dart';
import '../../../core/utils/app_router.dart';
import '../../../data/models/models.dart';

// First aid steps keyed by severity
const _firstAid = {
  'CRITICAL': [
    '📞 Call 108 immediately — do this FIRST',
    '🫀 If not breathing — start CPR (30 compressions, 2 breaths)',
    '🩹 Control heavy bleeding — apply firm direct pressure',
    '🚫 DO NOT move victim if spine injury suspected',
    '🔁 Maintain airway — tilt head, lift chin (if no spine injury)',
    '🌡 Keep victim warm — prevent shock',
    '👋 Send someone to flag down help / ambulance',
    '📋 Stay with victim — reassure them you are helping',
  ],
  'MODERATE': [
    '🩹 Apply pressure to bleeding wounds — use cloth or bandage',
    '🚗 Transport to nearest hospital urgently',
    '📞 Call emergency contact — inform them of location',
    '🚫 Do not give food or water to injured person',
    '🦴 Immobilize suspected fractures — use cloth splint',
    '💬 Talk to the victim — keep them calm and awake',
    '📍 Note exact location — share with hospital',
    '🔄 Monitor breathing every 2 minutes',
  ],
  'LOW': [
    '🧘 Keep the person calm and seated safely',
    '🚿 Clean minor wounds with clean water',
    '🩹 Apply bandage or cloth to minor cuts',
    '🌡 Check for signs of shock — pale skin, rapid pulse',
    '⏱ Monitor for 30 minutes — escalate if worsens',
    '📞 Call emergency contact to inform them',
    '🚗 Take to hospital if pain persists after 30 min',
    '💊 Do NOT self-medicate without medical advice',
  ],
};

class SeverityResultScreen extends ConsumerWidget {
  final String severity;
  final String summary;
  final Map<int, String> responses;

  const SeverityResultScreen({
    super.key,
    required this.severity,
    required this.summary,
    required this.responses,
  });

  Color get _severityColor {
    switch (severity) {
      case 'CRITICAL':
        return AppTheme.criticalRed;
      case 'MODERATE':
        return AppTheme.warningAmber;
      default:
        return AppTheme.safeGreen;
    }
  }

  String get _severityIcon {
    switch (severity) {
      case 'CRITICAL':
        return '🔴';
      case 'MODERATE':
        return '🟡';
      default:
        return '🟢';
    }
  }

  String get _severityDescription {
    switch (severity) {
      case 'CRITICAL':
        return 'Life-threatening. Call 108 NOW.';
      case 'MODERATE':
        return 'Serious injury. Hospital required urgently.';
      default:
        return 'Minor injury. Monitor and treat on-site.';
    }
  }

  Future<void> _call108() async {
    final uri = Uri(scheme: 'tel', path: '108');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _sendUpdateToContacts(
      BuildContext context, WidgetRef ref) async {
    final contacts = ref.read(contactsProvider);
    final settings = ref.read(userSettingsProvider);

    final message =
        '🚨 INCIDENT UPDATE — ${settings.userName}\n\n'
        '📋 Summary: $summary\n\n'
        '📞 Nearest hospital has been identified. Situation being managed.\n'
        'Sent via RoadSoS Triage System';

    for (final contact in contacts) {
      if (contact.smsEnabled) {
        final smsUri = Uri(
          scheme: 'sms',
          path: contact.phone,
          queryParameters: {'body': message},
        );
        if (await canLaunchUrl(smsUri)) await launchUrl(smsUri);
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Incident summary sent to all contacts'),
          backgroundColor: AppTheme.safeGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = _firstAid[severity] ?? _firstAid['LOW']!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Triage Result'),
        backgroundColor: AppTheme.surfaceDark,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            ref.read(chatbotProvider.notifier).reset();
            Navigator.pushNamedAndRemoveUntil(
              context, AppRoutes.home, (_) => false);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Severity Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _severityColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _severityColor.withOpacity(0.5), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: _severityColor.withOpacity(0.2),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(_severityIcon, style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                    severity,
                    style: AppTheme.displayLarge.copyWith(
                      color: _severityColor,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _severityDescription,
                    style: AppTheme.bodyLarge.copyWith(
                      color: _severityColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Incident Summary
            Text('Incident Summary', style: AppTheme.headlineMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderDark),
              ),
              child: Text(
                summary,
                style: AppTheme.bodyMedium.copyWith(height: 1.6),
              ),
            ),
            const SizedBox(height: 20),

            // First Aid Steps
            Text('First Aid Steps', style: AppTheme.headlineMedium),
            const SizedBox(height: 12),
            ...steps.asMap().entries.map(
              (e) => _FirstAidStep(
                step: e.key + 1,
                instruction: e.value,
                isCritical: severity == 'CRITICAL' && e.key == 0,
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            if (severity == AppConstants.severityCritical)
              ElevatedButton.icon(
                onPressed: _call108,
                icon: const Icon(Icons.phone_rounded),
                label: const Text('Call 108 — Ambulance Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.criticalRed,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: AppTheme.titleLarge,
                ),
              ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () => _sendUpdateToContacts(context, ref),
              icon: const Icon(Icons.send_rounded),
              label: const Text('Send Update to Contacts'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _severityColor,
                side: BorderSide(color: _severityColor),
                minimumSize: const Size(double.infinity, 56),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.firstAid),
              icon: const Icon(Icons.medical_services_rounded),
              label: const Text('Full First Aid Library'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _FirstAidStep extends StatelessWidget {
  final int step;
  final String instruction;
  final bool isCritical;

  const _FirstAidStep({
    required this.step,
    required this.instruction,
    this.isCritical = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isCritical
            ? AppTheme.criticalRed.withOpacity(0.1)
            : AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCritical
              ? AppTheme.criticalRed.withOpacity(0.4)
              : AppTheme.borderDark,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCritical
                  ? AppTheme.criticalRed
                  : AppTheme.primaryRed.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                '$step',
                style: AppTheme.bodySmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: AppTheme.bodyLarge.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
