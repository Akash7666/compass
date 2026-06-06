import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/config/theme/colors.dart';
import '../../providers/compass_provider.dart';
import '../../providers/location_provider.dart';

/// Expandable map showing the user, the destination marker and a direct
/// great-circle-approximating line between them.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _controller;
  bool _followUser = true;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(compassViewModelProvider);
    final loc = ref.watch(currentLocationProvider).valueOrNull ??
        data.currentLocation;

    final markers = <Marker>{};
    final polylines = <Polyline>{};

    LatLng? userLatLng;
    if (loc != null) {
      userLatLng = LatLng(loc.latitude, loc.longitude);
      markers.add(Marker(
        markerId: const MarkerId('me'),
        position: userLatLng,
        infoWindow: const InfoWindow(title: 'You'),
      ));
    }
    if (data.destination != null) {
      final dest =
          LatLng(data.destination!.latitude, data.destination!.longitude);
      markers.add(Marker(
        markerId: const MarkerId('dest'),
        position: dest,
        infoWindow: InfoWindow(title: data.destination!.name),
      ));
      if (userLatLng != null) {
        polylines.add(Polyline(
          polylineId: const PolylineId('route'),
          points: [userLatLng, dest],
          color: AppColors.glowCyan,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(12)],
        ));
      }
    }

    final initial = userLatLng ??
        (data.destination != null
            ? LatLng(data.destination!.latitude, data.destination!.longitude)
            : const LatLng(20, 0));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          IconButton(
            icon: Icon(_followUser
                ? Icons.my_location
                : Icons.location_searching),
            onPressed: () {
              setState(() => _followUser = !_followUser);
              if (_followUser && userLatLng != null) {
                _controller?.animateCamera(
                    CameraUpdate.newLatLng(userLatLng));
              }
            },
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: initial, zoom: 6),
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        compassEnabled: true,
        markers: markers,
        polylines: polylines,
        onMapCreated: (c) {
          _controller = c;
          if (markers.length > 1) _fitBounds(markers);
        },
      ),
      floatingActionButton: data.destination == null || userLatLng == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.glowBlue,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.fit_screen),
              label: const Text('Fit'),
              onPressed: () => _fitBounds(markers),
            ),
    );
  }

  void _fitBounds(Set<Marker> markers) {
    if (_controller == null || markers.length < 2) return;
    final lats = markers.map((m) => m.position.latitude);
    final lngs = markers.map((m) => m.position.longitude);
    final bounds = LatLngBounds(
      southwest: LatLng(lats.reduce((a, b) => a < b ? a : b),
          lngs.reduce((a, b) => a < b ? a : b)),
      northeast: LatLng(lats.reduce((a, b) => a > b ? a : b),
          lngs.reduce((a, b) => a > b ? a : b)),
    );
    _controller!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }
}
