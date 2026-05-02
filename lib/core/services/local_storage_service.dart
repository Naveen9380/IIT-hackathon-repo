// ============================================================
// RoadSoS — Local Storage Service
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../../data/models/models.dart';

class LocalStorageService {
  LocalStorageService._();

  static LocalStorageService? _instance;
  static LocalStorageService get instance {
    _instance ??= LocalStorageService._();
    return _instance!;
  }

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    if (_prefs == null) {
      throw StateError(
          'LocalStorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ── Emergency Contacts ────────────────────────────────────

  List<EmergencyContact> getContacts() {
    final raw = _p.getStringList(AppConstants.keyEmergencyContacts) ?? [];
    return raw
        .map((e) => EmergencyContact.fromJson(jsonDecode(e)))
        .toList();
  }

  Future<void> saveContacts(List<EmergencyContact> contacts) async {
    final encoded = contacts.map((c) => jsonEncode(c.toJson())).toList();
    await _p.setStringList(AppConstants.keyEmergencyContacts, encoded);
  }

  Future<void> addContact(EmergencyContact contact) async {
    final contacts = getContacts();
    if (contacts.length >= AppConstants.maxEmergencyContacts) {
      throw Exception('Maximum ${AppConstants.maxEmergencyContacts} contacts allowed.');
    }
    contacts.add(contact);
    await saveContacts(contacts);
  }

  Future<void> removeContact(String contactId) async {
    final contacts = getContacts()
        .where((c) => c.id != contactId)
        .toList();
    await saveContacts(contacts);
  }

  Future<void> updateContact(EmergencyContact updated) async {
    final contacts = getContacts()
        .map((c) => c.id == updated.id ? updated : c)
        .toList();
    await saveContacts(contacts);
  }

  // ── User Preferences ──────────────────────────────────────

  String get userName =>
      _p.getString(AppConstants.keyUserName) ?? 'Emergency User';

  Future<void> setUserName(String name) =>
      _p.setString(AppConstants.keyUserName, name);

  bool get smsEnabled =>
      _p.getBool(AppConstants.keySmsEnabled) ?? true;

  Future<void> setSmsEnabled(bool enabled) =>
      _p.setBool(AppConstants.keySmsEnabled, enabled);

  bool get whatsAppEnabled =>
      _p.getBool(AppConstants.keyWhatsAppEnabled) ?? true;

  Future<void> setWhatsAppEnabled(bool enabled) =>
      _p.setBool(AppConstants.keyWhatsAppEnabled, enabled);

  String get language =>
      _p.getString(AppConstants.keyLanguage) ?? 'en';

  Future<void> setLanguage(String code) =>
      _p.setString(AppConstants.keyLanguage, code);

  bool get onboardingDone =>
      _p.getBool(AppConstants.keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone() =>
      _p.setBool(AppConstants.keyOnboardingDone, true);

  // ── Clear all ─────────────────────────────────────────────

  Future<void> clearAll() => _p.clear();
}
