// ============================================================
// RoadSoS — Data Models
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';

/// Emergency Contact saved by user
class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String? relation;
  final bool smsEnabled;
  final bool whatsAppEnabled;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relation,
    this.smsEnabled = true,
    this.whatsAppEnabled = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
        'smsEnabled': smsEnabled,
        'whatsAppEnabled': whatsAppEnabled,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        relation: json['relation'] as String?,
        smsEnabled: json['smsEnabled'] as bool? ?? true,
        whatsAppEnabled: json['whatsAppEnabled'] as bool? ?? true,
      );

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? relation,
    bool? smsEnabled,
    bool? whatsAppEnabled,
  }) =>
      EmergencyContact(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        relation: relation ?? this.relation,
        smsEnabled: smsEnabled ?? this.smsEnabled,
        whatsAppEnabled: whatsAppEnabled ?? this.whatsAppEnabled,
      );
}

/// GPS Coordinates
class GpsCoordinates {
  final double latitude;
  final double longitude;
  final double? accuracy;

  const GpsCoordinates({
    required this.latitude,
    required this.longitude,
    this.accuracy,
  });

  String get mapsUrl =>
      'https://maps.google.com/?q=$latitude,$longitude';

  String get plainText => 'Lat: $latitude, Lng: $longitude';

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
      };

  factory GpsCoordinates.fromJson(Map<String, dynamic> json) => GpsCoordinates(
        latitude: json['latitude'] as double,
        longitude: json['longitude'] as double,
        accuracy: json['accuracy'] as double?,
      );
}

/// Severity classification result from triage chatbot
enum SeverityLevel { critical, moderate, low }

extension SeverityLevelExt on SeverityLevel {
  String get label {
    switch (this) {
      case SeverityLevel.critical:
        return 'CRITICAL';
      case SeverityLevel.moderate:
        return 'MODERATE';
      case SeverityLevel.low:
        return 'LOW';
    }
  }

  String get description {
    switch (this) {
      case SeverityLevel.critical:
        return 'Life-threatening. Call 108 immediately.';
      case SeverityLevel.moderate:
        return 'Serious but stable. Hospital required.';
      case SeverityLevel.low:
        return 'Minor. Monitor and treat at site.';
    }
  }
}

/// Incident record stored in Firestore
class Incident {
  final String id;
  final String userId; // Anonymous Firebase UID
  final GpsCoordinates location;
  final String severity;
  final String summary;
  final Map<String, String> chatbotResponses;
  final DateTime timestamp;
  final bool alertSent;

  const Incident({
    required this.id,
    required this.userId,
    required this.location,
    required this.severity,
    required this.summary,
    required this.chatbotResponses,
    required this.timestamp,
    this.alertSent = false,
  });

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'location': location.toJson(),
        'severity': severity,
        'summary': summary,
        'chatbotResponses': chatbotResponses,
        'timestamp': FieldValue.serverTimestamp(),
        'alertSent': alertSent,
      };

  factory Incident.fromFirestore(
          DocumentSnapshot<Map<String, dynamic>> doc) =>
      Incident(
        id: doc.id,
        userId: doc['userId'] as String,
        location: GpsCoordinates.fromJson(
            doc['location'] as Map<String, dynamic>),
        severity: doc['severity'] as String,
        summary: doc['summary'] as String,
        chatbotResponses: Map<String, String>.from(
            doc['chatbotResponses'] as Map),
        timestamp: (doc['timestamp'] as Timestamp).toDate(),
        alertSent: doc['alertSent'] as bool? ?? false,
      );
}

/// A nearby emergency service (hospital, police, fire station)
class NearbyPlace {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final String? phone;
  final PlaceType type;
  final double? rating;
  final bool isOpen;

  const NearbyPlace({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.phone,
    required this.type,
    this.rating,
    this.isOpen = true,
  });
}

enum PlaceType { hospital, police, fireStation }

extension PlaceTypeExt on PlaceType {
  String get label {
    switch (this) {
      case PlaceType.hospital:
        return 'Hospital';
      case PlaceType.police:
        return 'Police';
      case PlaceType.fireStation:
        return 'Fire Station';
    }
  }

  String get apiType {
    switch (this) {
      case PlaceType.hospital:
        return 'hospital';
      case PlaceType.police:
        return 'police';
      case PlaceType.fireStation:
        return 'fire_station';
    }
  }
}

/// Triage chatbot question model
class ChatbotQuestion {
  final int id;
  final String question;
  final List<String> options;
  final String? hint;

  const ChatbotQuestion({
    required this.id,
    required this.question,
    required this.options,
    this.hint,
  });
}

/// First Aid Article from offline library
class FirstAidArticle {
  final String id;
  final String category;
  final String title;
  final String titleHi; // Hindi
  final List<String> steps;
  final List<String> stepsHi; // Hindi
  final String? urgencyNote;
  final bool requiresAmbulance;

  const FirstAidArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.titleHi,
    required this.steps,
    required this.stepsHi,
    this.urgencyNote,
    this.requiresAmbulance = false,
  });

  factory FirstAidArticle.fromJson(Map<String, dynamic> json) =>
      FirstAidArticle(
        id: json['id'] as String,
        category: json['category'] as String,
        title: json['title'] as String,
        titleHi: json['title_hi'] as String? ?? json['title'] as String,
        steps: List<String>.from(json['steps'] as List),
        stepsHi: List<String>.from(
            json['steps_hi'] as List? ?? json['steps'] as List),
        urgencyNote: json['urgency_note'] as String?,
        requiresAmbulance: json['requires_ambulance'] as bool? ?? false,
      );
}
