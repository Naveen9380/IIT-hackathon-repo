// ============================================================
// RoadSoS — Riverpod Providers (State Management)
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../data/models/models.dart';
import '../services/local_storage_service.dart';
import '../services/emergency_alert_service.dart';

// ── Services ─────────────────────────────────────────
final emergencyAlertServiceProvider = Provider<EmergencyAlertService>((ref) {
  return EmergencyAlertService();
});
final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService.instance;
});

// ── Connectivity ──────────────────────────────────────────
final connectivityProvider = StreamProvider<ConnectivityResult>((ref) {
  return Connectivity().onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.when(
    data: (result) => result != ConnectivityResult.none,
    loading: () => true,
    error: (_, __) => false,
  );
});

// ── Emergency Contacts ────────────────────────────────────
class ContactsNotifier extends StateNotifier<List<EmergencyContact>> {
  final LocalStorageService _storage;

  ContactsNotifier(this._storage)
      : super(_storage.getContacts());

  Future<void> add(EmergencyContact contact) async {
    await _storage.addContact(contact);
    state = _storage.getContacts();
  }

  Future<void> remove(String contactId) async {
    await _storage.removeContact(contactId);
    state = _storage.getContacts();
  }

  Future<void> update(EmergencyContact contact) async {
    await _storage.updateContact(contact);
    state = _storage.getContacts();
  }
}

final contactsProvider =
    StateNotifierProvider<ContactsNotifier, List<EmergencyContact>>((ref) {
  final storage = ref.watch(localStorageProvider);
  return ContactsNotifier(storage);
});

// ── User Settings ─────────────────────────────────────────
class UserSettingsState {
  final String userName;
  final bool smsEnabled;
  final bool whatsAppEnabled;
  final String language;

  const UserSettingsState({
    required this.userName,
    required this.smsEnabled,
    required this.whatsAppEnabled,
    required this.language,
  });

  UserSettingsState copyWith({
    String? userName,
    bool? smsEnabled,
    bool? whatsAppEnabled,
    String? language,
  }) =>
      UserSettingsState(
        userName: userName ?? this.userName,
        smsEnabled: smsEnabled ?? this.smsEnabled,
        whatsAppEnabled: whatsAppEnabled ?? this.whatsAppEnabled,
        language: language ?? this.language,
      );
}

class UserSettingsNotifier extends StateNotifier<UserSettingsState> {
  final LocalStorageService _storage;

  UserSettingsNotifier(this._storage)
      : super(UserSettingsState(
          userName: _storage.userName,
          smsEnabled: _storage.smsEnabled,
          whatsAppEnabled: _storage.whatsAppEnabled,
          language: _storage.language,
        ));

  Future<void> setUserName(String name) async {
    await _storage.setUserName(name);
    state = state.copyWith(userName: name);
  }

  Future<void> setSmsEnabled(bool enabled) async {
    await _storage.setSmsEnabled(enabled);
    state = state.copyWith(smsEnabled: enabled);
  }

  Future<void> setWhatsAppEnabled(bool enabled) async {
    await _storage.setWhatsAppEnabled(enabled);
    state = state.copyWith(whatsAppEnabled: enabled);
  }

  Future<void> setLanguage(String code) async {
    await _storage.setLanguage(code);
    state = state.copyWith(language: code);
  }
}

final userSettingsProvider =
    StateNotifierProvider<UserSettingsNotifier, UserSettingsState>((ref) {
  final storage = ref.watch(localStorageProvider);
  return UserSettingsNotifier(storage);
});

// ── SOS State ─────────────────────────────────────────────
enum SosStatus {
  idle,
  countdown,
  fetchingLocation,
  alertSent,
  offline,
  error,
}

class SosState {
  final SosStatus status;
  final GpsCoordinates? location;
  final String? errorMessage;
  final int countdownSeconds;

  const SosState({
    this.status = SosStatus.idle,
    this.location,
    this.errorMessage,
    this.countdownSeconds = 3,
  });

  SosState copyWith({
    SosStatus? status,
    GpsCoordinates? location,
    String? errorMessage,
    int? countdownSeconds,
  }) =>
      SosState(
        status: status ?? this.status,
        location: location ?? this.location,
        errorMessage: errorMessage ?? this.errorMessage,
        countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      );
}

class SosNotifier extends StateNotifier<SosState> {
  SosNotifier() : super(const SosState());

  void startCountdown() {
    state = state.copyWith(
        status: SosStatus.countdown, countdownSeconds: 3);
  }

  void cancelSos() {
    state = const SosState();
  }

  void setFetchingLocation() {
    state = state.copyWith(status: SosStatus.fetchingLocation);
  }

  void setLocationFound(GpsCoordinates coords) {
    state = state.copyWith(location: coords);
  }

  void setAlertSent() {
    state = state.copyWith(status: SosStatus.alertSent);
  }

  void setOfflineMode() {
    state = state.copyWith(status: SosStatus.offline);
  }

  void setError(String message) {
    state = state.copyWith(
        status: SosStatus.error, errorMessage: message);
  }

  void reset() {
    state = const SosState();
  }
}

final sosProvider = StateNotifierProvider<SosNotifier, SosState>((ref) {
  return SosNotifier();
});

// ── Chatbot State ─────────────────────────────────────────
class ChatbotState {
  final int currentQuestion;
  final Map<int, String> responses;
  final bool isComplete;
  final String? severity;

  const ChatbotState({
    this.currentQuestion = 0,
    this.responses = const {},
    this.isComplete = false,
    this.severity,
  });

  ChatbotState copyWith({
    int? currentQuestion,
    Map<int, String>? responses,
    bool? isComplete,
    String? severity,
  }) =>
      ChatbotState(
        currentQuestion: currentQuestion ?? this.currentQuestion,
        responses: responses ?? this.responses,
        isComplete: isComplete ?? this.isComplete,
        severity: severity ?? this.severity,
      );
}

class ChatbotNotifier extends StateNotifier<ChatbotState> {
  static const int _totalQuestions = 8;

  ChatbotNotifier() : super(const ChatbotState());

  void answer(int questionIndex, String answer) {
    final newResponses = Map<int, String>.from(state.responses);
    newResponses[questionIndex] = answer;
    final isLast = questionIndex >= _totalQuestions - 1;
    state = state.copyWith(
      responses: newResponses,
      currentQuestion: isLast
          ? state.currentQuestion
          : questionIndex + 1,
      isComplete: isLast,
    );
  }

  void goBack() {
    if (state.currentQuestion > 0) {
      state = state.copyWith(
          currentQuestion: state.currentQuestion - 1);
    }
  }

  void setSeverity(String severity) {
    state = state.copyWith(severity: severity);
  }

  void reset() {
    state = const ChatbotState();
  }
}

final chatbotProvider =
    StateNotifierProvider<ChatbotNotifier, ChatbotState>((ref) {
  return ChatbotNotifier();
});
