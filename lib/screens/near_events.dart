import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../providers/event_provider.dart';
import '../widgets/event_card.dart';

class NearEventsPage extends StatefulWidget {
  const NearEventsPage({super.key});

  @override
  State<NearEventsPage> createState() => _NearEventsPageState();
}

class _NearEventsPageState extends State<NearEventsPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final success = await locationProvider.getCurrentLocation();
    setState(() {
      _loading = false;
    });
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get location. Showing all events.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = Provider.of<LocationProvider>(context);
    final eventProvider = Provider.of<EventProvider>(context);
    
    // Default center: Addis Ababa (not Chicago)
    final defaultCenter = const LatLng(9.0320, 38.7468);
    
    final nearbyEvents = locationProvider.currentPosition != null
        ? locationProvider.getNearbyEvents(eventProvider.events, radiusKm: 20)
        : eventProvider.events;

    return Scaffold(
      appBar: AppBar(title: const Text('Events Near You'), backgroundColor: Colors.deepPurple),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 250,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: locationProvider.currentPosition != null
                          ? LatLng(locationProvider.currentPosition!.latitude, locationProvider.currentPosition!.longitude)
                          : defaultCenter, // Addis Ababa
                      initialZoom: 12,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.event_management',
                      ),
                      MarkerLayer(
                        markers: [
                          if (locationProvider.currentPosition != null)
                            Marker(
                              width: 40,
                              height: 40,
                              point: LatLng(locationProvider.currentPosition!.latitude, locationProvider.currentPosition!.longitude),
                              child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
                            ),
                          ...nearbyEvents.map((event) => Marker(
                                width: 30,
                                height: 30,
                                point: LatLng(event.latitude, event.longitude),
                                child: GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      builder: (_) => Container(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            Text(event.location),
                                            ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(_);
                                                Navigator.pushNamed(context, '/event-detail', arguments: event.id);
                                              },
                                              child: const Text('View Details'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Icon(Icons.location_pin, color: Colors.red, size: 30),
                                ),
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Nearby Events', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  child: nearbyEvents.isEmpty
                      ? const Center(child: Text('No events nearby within 20km'))
                      : ListView.builder(
                          itemCount: nearbyEvents.length,
                          itemBuilder: (ctx, idx) => EventCard(event: nearbyEvents[idx], showCategory: false),
                        ),
                ),
              ],
            ),
    );
  }
}