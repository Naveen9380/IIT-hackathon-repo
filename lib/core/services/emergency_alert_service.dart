// ============================================================
// RoadSoS — Emergency Alert Service
// ============================================================

import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../../data/models/models.dart';

class EmergencyAlertService {
  /// Triggers emergency alerts (SMS, WhatsApp) to saved contacts.
  /// Automatically fetches GPS coordinates if existingCoords is not provided.
  Future<void> triggerEmergencyAlerts({
    required List<EmergencyContact> contacts,
    required String userName,
    required bool isOnline,
    GpsCoordinates? existingCoords,
  }) async {
    GpsCoordinates? coords = existingCoords;

    // Fetch location if not provided
    if (coords == null) {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          try {
            Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: AppConstants.locationTimeoutSeconds),
            );
            coords = GpsCoordinates(
              latitude: position.latitude,
              longitude: position.longitude,
              accuracy: position.accuracy,
            );
          } catch (e) {
            // Location fetch failed or timed out, proceed without it
          }
        }
      }
    }

    final now = DateTime.now();
    final timeStr =
        '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    for (final contact in contacts) {
      // Determine message template based on availability of location and internet
      final smsBody = coords != null
          ? AppConstants.smsTemplateOnline
              .replaceAll('{name}', userName)
              .replaceAll('{mapsLink}', coords.mapsUrl)
              .replaceAll('{time}', timeStr)
              .replaceAll('{severity}', 'Assessing...')
              .replaceAll('{summary}', 'Chatbot triage in progress')
          : AppConstants.smsTemplateOffline
              .replaceAll('{name}', userName)
              .replaceAll('{lat}', '0')
              .replaceAll('{lng}', '0')
              .replaceAll('{time}', timeStr);

      // Send SMS via default messaging app
      if (contact.smsEnabled) {
        final smsUri = Uri(
          scheme: 'sms',
          path: contact.phone,
          queryParameters: {'body': smsBody},
        );
        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
        }
      }

      // Send WhatsApp message if enabled and online
      if (contact.whatsAppEnabled && isOnline) {
        final encoded = Uri.encodeComponent(smsBody);
        final wa = Uri.parse(
            'https://wa.me/${contact.phone.replaceAll('+', '')}?text=$encoded');
        if (await canLaunchUrl(wa)) {
          await launchUrl(wa, mode: LaunchMode.externalApplication);
        }
      }
    }
  }
}
