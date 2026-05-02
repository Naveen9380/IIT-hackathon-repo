// ============================================================
// RoadSoS — Emergency Details Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';

class EmergencyDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> placeData;

  const EmergencyDetailsScreen({super.key, required this.placeData});

  @override
  Widget build(BuildContext context) {
    final name = placeData['name'] as String? ?? 'Unknown';
    final phone = placeData['phone'] as String? ?? '108';
    final dist = placeData['dist'] as String? ?? '';
    final type = placeData['type'] as String? ?? '🏥';

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text(name),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(type, style: const TextStyle(fontSize: 72)),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(name, style: AppTheme.displayMedium,
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(dist,
                  style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary)),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri(scheme: 'tel', path: phone);
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
              icon: const Icon(Icons.phone_rounded),
              label: Text('Call Now — $phone'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.safeGreen,
                minimumSize: const Size(double.infinity, 60),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                // TODO: Member 2 — navigate to Google Maps directions
                final uri = Uri.parse(
                    'https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(name)}');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.directions_rounded),
              label: const Text('Get Directions'),
            ),
          ],
        ),
      ),
    );
  }
}
