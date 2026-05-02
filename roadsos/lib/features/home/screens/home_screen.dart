// ============================================================
// RoadSoS — Home / SOS Screen
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/providers.dart';
import '../../../core/utils/app_router.dart';
import '../../../data/models/models.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  Timer? _countdownTimer;
  int _countdown = 3;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _onSosTapped() {
    HapticFeedback.heavyImpact();
    final sosNotifier = ref.read(sosProvider.notifier);
    sosNotifier.startCountdown();

    setState(() => _countdown = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _countdown--);
      if (_countdown <= 0) {
        timer.cancel();
        _firesSos();
      }
    });
  }

  void _cancelSos() {
    _countdownTimer?.cancel();
    ref.read(sosProvider.notifier).cancelSos();
    setState(() => _countdown = 3);
  }

  Future<void> _firesSos() async {
    final sosNotifier = ref.read(sosProvider.notifier);
    final isOnline = ref.read(isOnlineProvider);
    final contacts = ref.read(contactsProvider);
    final settings = ref.read(userSettingsProvider);

    sosNotifier.setFetchingLocation();

    try {
      // Check location permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      GpsCoordinates? coords;
      if (permission != LocationPermission.deniedForever &&
          permission != LocationPermission.denied) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit:
              Duration(seconds: AppConstants.locationTimeoutSeconds),
        );
        coords = GpsCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
        );
        sosNotifier.setLocationFound(coords);
      }

      // Send alerts
      if (contacts.isNotEmpty) {
        await _sendAlerts(contacts, coords, settings, isOnline);
      }

      if (!isOnline) {
        sosNotifier.setOfflineMode();
      } else {
        sosNotifier.setAlertSent();
      }

      if (!mounted) return;
      // Navigate to map
      Navigator.pushNamed(
        context,
        AppRoutes.map,
        arguments: {
          'lat': coords?.latitude,
          'lng': coords?.longitude,
        },
      );
    } catch (e) {
      sosNotifier.setError(e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location unavailable. Sending SMS with manual alert.'),
            backgroundColor: AppTheme.warningAmber,
          ),
        );
        // Still navigate to map even without location
        Navigator.pushNamed(context, AppRoutes.map);
      }
    }
  }

  Future<void> _sendAlerts(
    List<EmergencyContact> contacts,
    GpsCoordinates? coords,
    UserSettingsState settings,
    bool isOnline,
  ) async {
    final now = DateTime.now();
    final timeStr =
        '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    for (final contact in contacts) {
      final smsBody = coords != null
          ? AppConstants.smsTemplateOnline
              .replaceAll('{name}', settings.userName)
              .replaceAll('{mapsLink}', coords.mapsUrl)
              .replaceAll('{time}', timeStr)
              .replaceAll('{severity}', 'Assessing...')
              .replaceAll('{summary}', 'Chatbot triage in progress')
          : AppConstants.smsTemplateOffline
              .replaceAll('{name}', settings.userName)
              .replaceAll('{lat}', '0')
              .replaceAll('{lng}', '0')
              .replaceAll('{time}', timeStr);

      // Send SMS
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

      // Send WhatsApp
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

  @override
  Widget build(BuildContext context) {
    final sosState = ref.watch(sosProvider);
    final contacts = ref.watch(contactsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final isCounting = sosState.status == SosStatus.countdown;
    final isFetching = sosState.status == SosStatus.fetchingLocation;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              _buildStatusBanner(isOnline, contacts.length),
              Expanded(child: _buildBody(isCounting, isFetching)),
              _buildBottomNav(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: AppTheme.displayMedium.copyWith(
                  color: AppTheme.primaryRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                AppConstants.appTagline,
                style: AppTheme.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          _buildMenuButton(context),
        ],
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu_rounded, color: AppTheme.textPrimary),
      color: AppTheme.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        Navigator.pushNamed(context, value);
      },
      itemBuilder: (_) => [
        _menuItem(Icons.contacts_rounded, 'Contacts', AppRoutes.contacts),
        _menuItem(Icons.medical_services_rounded, 'First Aid', AppRoutes.firstAid),
        _menuItem(Icons.settings_rounded, 'Settings', AppRoutes.settings),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
          IconData icon, String label, String route) =>
      PopupMenuItem(
        value: route,
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryRed, size: 20),
            const SizedBox(width: 12),
            Text(label, style: AppTheme.bodyLarge),
          ],
        ),
      );

  Widget _buildStatusBanner(bool isOnline, int contactCount) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderDark),
      ),
      child: Row(
        children: [
          _statusDot(isOnline ? AppTheme.safeGreen : AppTheme.warningAmber),
          const SizedBox(width: 8),
          Text(
            isOnline ? 'Online' : 'Offline Mode',
            style: AppTheme.bodySmall.copyWith(
              color: isOnline ? AppTheme.safeGreen : AppTheme.warningAmber,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _statusDot(
              contactCount > 0 ? AppTheme.safeGreen : AppTheme.warningAmber),
          const SizedBox(width: 8),
          Text(
            contactCount > 0
                ? '$contactCount Contact${contactCount > 1 ? 's' : ''} Saved ✓'
                : 'No Contacts — Tap to Add',
            style: AppTheme.bodySmall.copyWith(
              color: contactCount > 0
                  ? AppTheme.safeGreen
                  : AppTheme.warningAmber,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDot(Color color) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _buildBody(bool isCounting, bool isFetching) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // SOS Button
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (_, child) => Transform.scale(
            scale: _pulseAnimation.value,
            child: child,
          ),
          child: GestureDetector(
            onTap: isCounting ? null : _onSosTapped,
            child: AnimatedBuilder(
              animation: _glowAnimation,
              builder: (_, child) => Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.sosButtonGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryRed
                          .withOpacity(_glowAnimation.value),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: child,
              ),
              child: Center(
                child: isFetching
                    ? const SizedBox(
                        width: 48,
                        height: 48,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : isCounting
                    ? Text(
                        '$_countdown',
                        style: const TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'SOS',
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 4,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'PRESS & HOLD',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.7),
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Tap label or Cancel
        if (isCounting)
          TextButton(
            onPressed: _cancelSos,
            child: Text(
              'Cancel',
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          )
        else
          Text(
            'Tap once to activate SOS',
            style: AppTheme.bodyMedium,
          ),

        const SizedBox(height: 40),

        // Quick action row
        _buildQuickActions(),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _quickAction(
            icon: Icons.chat_bubble_rounded,
            label: 'First Aid\nChatbot',
            onTap: () => Navigator.pushNamed(context, AppRoutes.chatbot),
          ),
          const SizedBox(width: 12),
          _quickAction(
            icon: Icons.medical_services_rounded,
            label: 'Offline\nFirst Aid',
            onTap: () => Navigator.pushNamed(context, AppRoutes.firstAid),
          ),
          const SizedBox(width: 12),
          _quickAction(
            icon: Icons.phone_rounded,
            label: 'Call\n108',
            onTap: () async {
              final uri = Uri(scheme: 'tel', path: '108');
              if (await canLaunchUrl(uri)) await launchUrl(uri);
            },
            color: AppTheme.safeGreen,
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (color ?? AppTheme.primaryRed).withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color ?? AppTheme.primaryRed,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        border: const Border(
          top: BorderSide(color: AppTheme.borderDark),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navItem(Icons.home_rounded, 'Home', true, () {}),
          _navItem(
            Icons.contacts_rounded,
            'Contacts',
            false,
            () => Navigator.pushNamed(context, AppRoutes.contacts),
          ),
          _navItem(
            Icons.medical_information_rounded,
            'First Aid',
            false,
            () => Navigator.pushNamed(context, AppRoutes.firstAid),
          ),
          _navItem(
            Icons.settings_rounded,
            'Settings',
            false,
            () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
      IconData icon, String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: selected ? AppTheme.primaryRed : AppTheme.textHint,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: selected ? AppTheme.primaryRed : AppTheme.textHint,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
