// lib/features/property/widgets/google_maps_picker.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

class GoogleMapsPicker extends StatefulWidget {
  final Function(LatLng location, String address) onLocationSelected;
  final LatLng? initialLocation;
  final double mapHeight;

  const GoogleMapsPicker({
    super.key,
    required this.onLocationSelected,
    this.initialLocation,
    this.mapHeight = 300,
  });

  @override
  State<GoogleMapsPicker> createState() => _GoogleMapsPickerState();
}

class _GoogleMapsPickerState extends State<GoogleMapsPicker> {
  LatLng? _selectedLocation;
  String _selectedAddress = '';
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  // Default location (Abidjan, Côte d'Ivoire)
  static const LatLng _defaultLocation = LatLng(5.3600, -4.0083);

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation ?? _defaultLocation;
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
      });
      _updateAddress(_selectedLocation!);
    } catch (e) {
      // Use default location if geolocation fails
      debugPrint('Error getting location: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _updateAddress(LatLng location) async {
    // Geocoding can fail or be unsupported on some platforms (like Web)
    try {
      if (kIsWeb) {
        // Optionnel: utiliser l'API Geocoding de Google via HTTP ici
        // Pour l'instant on met juste un message générique
        setState(() {
          _selectedAddress = 'Coordonnées: ${location.latitude.round()}, ${location.longitude.round()}';
        });
        return;
      }

      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      ).timeout(const Duration(seconds: 5), onTimeout: () => []);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        setState(() {
          _selectedAddress = '${placemark.street ?? ""}, ${placemark.locality ?? ""}, ${placemark.country ?? ""}';
        });
      } else {
        setState(() {
          _selectedAddress = 'Coordonnées: ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (e) {
      debugPrint('Geocoding not available or failed: $e');
      setState(() {
        _selectedAddress = 'Position sélectionnée (${location.latitude.toStringAsFixed(2)}, ${location.longitude.toStringAsFixed(2)})';
      });
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _updateAddress(location);
    widget.onLocationSelected(location, _selectedAddress);
  }

  void _confirmLocation() {
    if (_selectedLocation != null) {
      widget.onLocationSelected(_selectedLocation!, _selectedAddress);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Position confirmée: ${_selectedAddress.isNotEmpty ? _selectedAddress : 'Coordonnées: ${_selectedLocation!.latitude.toStringAsFixed(4)}, ${_selectedLocation!.longitude.toStringAsFixed(4)}'}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Map
        Container(
          height: widget.mapHeight,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _selectedLocation ?? _defaultLocation,
                  zoom: 14,
                ),
                onMapCreated: (controller) => _mapController = controller,
                onTap: _onMapTap,
                markers: _selectedLocation != null
                    ? {
                        Marker(
                          markerId: const MarkerId('selected_location'),
                          position: _selectedLocation!,
                          draggable: true,
                          onDragEnd: _onMapTap,
                        ),
                      }
                    : {},
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
              ),
              // Loading overlay
              if (_isLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              // Current location button
              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton.small(
                  onPressed: _getCurrentLocation,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.my_location, color: Colors.blue),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Bouton pour utiliser la position actuelle
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _getCurrentLocation,
            icon: const Icon(Icons.location_searching),
            label: const Text('Utiliser ma position actuelle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[100],
              foregroundColor: Colors.blue[800],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Coordonnées GPS
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _selectedLocation?.latitude.toString() ?? '',
                readOnly: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Latitude',
                  suffixIcon: Icon(Icons.place),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: _selectedLocation?.longitude.toString() ?? '',
                readOnly: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Longitude',
                  suffixIcon: Icon(Icons.location_on),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Adresse sélectionnée
        if (_selectedAddress.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              border: Border.all(color: Colors.green[200]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedAddress,
                    style: TextStyle(color: Colors.green[800]),
                  ),
                ),
              ],
            ),
          ),
        
        const SizedBox(height: 16),
        
        // Bouton de confirmation
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _selectedLocation != null ? _confirmLocation : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Confirmer cette position',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}

