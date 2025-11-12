import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/location_service.dart';

class LocationMapScreen extends StatefulWidget {
  final Map<String, double>? customerLocation;
  final String? customerAddress;
  final bool showBothLocations;

  const LocationMapScreen({
    super.key,
    this.customerLocation,
    this.customerAddress,
    this.showBothLocations = true,
  });

  @override
  State<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends State<LocationMapScreen> {
  final LocationService _locationService = LocationService();

  Future<void> _openInGoogleMaps(double lat, double lng, String label) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final laundryLocation = _locationService.getLaundryLocation();
    final customerLocation = widget.customerLocation;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Map'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.blue, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SnowShine Laundry Services',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Near Chuka University',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              Text(
                                'Lat: ${laundryLocation['latitude']!.toStringAsFixed(6)}, '
                                'Lng: ${laundryLocation['longitude']!.toStringAsFixed(6)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openInGoogleMaps(
                          laundryLocation['latitude']!,
                          laundryLocation['longitude']!,
                          'SnowShine Laundry Services',
                        ),
                        icon: const Icon(Icons.map),
                        label: const Text('Open in Google Maps'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (customerLocation != null && widget.showBothLocations) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.home, color: Colors.red, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Delivery Location',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  widget.customerAddress ?? 'Customer Location',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  'Lat: ${customerLocation['latitude']!.toStringAsFixed(6)}, '
                                  'Lng: ${customerLocation['longitude']!.toStringAsFixed(6)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _openInGoogleMaps(
                            customerLocation['latitude']!,
                            customerLocation['longitude']!,
                            'Delivery Location',
                          ),
                          icon: const Icon(Icons.map),
                          label: const Text('Open in Google Maps'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Click "Open in Google Maps" to view the location on an interactive map.',
                        style: TextStyle(color: Colors.blue.shade900),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

