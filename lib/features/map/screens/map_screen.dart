// ============================================================
// RoadSoS — Emergency Map Screen (Placeholder — Member 2 owns)
// Member 1: navigation scaffold + state integration
// ============================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_router.dart';

class MapScreen extends StatefulWidget {
  final double? latitude;
  final double? longitude;

  const MapScreen({super.key, this.latitude, this.longitude});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // TODO: Member 2 — inject GoogleMapController + PlacesAPIService here
  // See: lib/core/services/places_service.dart

  @override
  Widget build(BuildContext context) {
    final hasCoords = widget.latitude != null && widget.longitude != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Nearby Emergency Services'),
        backgroundColor: AppTheme.surfaceDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_rounded),
            tooltip: 'First Aid Chatbot',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.chatbot),
          ),
        ],
      ),
      body: Column(
        children: [
          // Alert sent banner
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: AppTheme.safeGreen.withOpacity(0.15),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppTheme.safeGreen, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '✅ Alert sent to your emergency contacts',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.safeGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Map placeholder — Member 2 replaces with GoogleMap widget
          Expanded(
            flex: 3,
            child: Container(
              color: const Color(0xFF1A1A2E),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map_rounded,
                        size: 80, color: AppTheme.primaryRed.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    Text(
                      hasCoords
                          ? 'Map: ${widget.latitude!.toStringAsFixed(4)}, ${widget.longitude!.toStringAsFixed(4)}'
                          : 'Location unavailable',
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '— Member 2 integrates Google Maps here —',
                      style: AppTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    if (hasCoords)
                      ElevatedButton.icon(
                        onPressed: () async {
                          final uri = Uri.parse(
                            'https://www.google.com/maps/search/hospitals/@${widget.latitude},${widget.longitude},15z',
                          );
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Open in Google Maps'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Places list — Member 2 populates from Places API
          Expanded(
            flex: 2,
            child: _NearbyPlacesList(),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.chatbot),
        backgroundColor: AppTheme.primaryRed,
        icon: const Icon(Icons.chat_rounded),
        label: const Text('Get First Aid Guidance'),
      ),
    );
  }
}

class _NearbyPlacesList extends StatelessWidget {
  // TODO: Member 2 — replace with real data from NearbyPlacesProvider
  final _placeholders = [
    {'name': 'Government Hospital', 'dist': '1.2 km', 'type': '🏥', 'phone': '108'},
    {'name': 'City Police Station', 'dist': '0.8 km', 'type': '👮', 'phone': '100'},
    {'name': 'Apollo Clinic', 'dist': '2.4 km', 'type': '🏥', 'phone': '044-28290200'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.borderDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                Text('Nearby Services', style: AppTheme.headlineMedium),
                const Spacer(),
                Text('Sorted by distance', style: AppTheme.bodySmall),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _placeholders.length,
              itemBuilder: (_, i) {
                final p = _placeholders[i];
                return ListTile(
                  leading: Text(p['type']!,
                      style: const TextStyle(fontSize: 28)),
                  title: Text(p['name']!, style: AppTheme.titleLarge),
                  subtitle: Text(p['dist']!, style: AppTheme.bodySmall),
                  trailing: IconButton(
                    icon: const Icon(Icons.phone_rounded,
                        color: AppTheme.safeGreen),
                    onPressed: () async {
                      final uri = Uri(scheme: 'tel', path: p['phone']);
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    },
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emergencyDetails,
                    arguments: p,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
