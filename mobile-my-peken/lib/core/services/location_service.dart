import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

const LatLng kDefaultBaliCenter = LatLng(-8.670458, 115.212629);
const String kOsmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String kOsmUserAgent = 'com.mypeken.mobile_my_peken';

class PickedLocation {
  const PickedLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String address;

  LatLng get latLng => LatLng(latitude, longitude);
}

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

String formatPlacemarkAddress(Placemark place) {
  final rawParts = [
    place.street,
    place.subLocality,
    place.locality,
    place.subAdministrativeArea,
    place.administrativeArea,
    place.postalCode,
    place.country,
  ];
  final seen = <String>{};
  final cleaned = <String>[];
  for (final raw in rawParts) {
    final part = raw?.trim() ?? '';
    if (part.isEmpty) continue;
    final key = part.toLowerCase();
    if (seen.add(key)) {
      cleaned.add(part);
    }
  }
  return cleaned.join(', ');
}

class LocationService {
  final Geocoding _geocoding = Geocoding();

  Future<LatLng> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        'Layanan GPS belum aktif. Aktifkan lokasi perangkat kamu.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationServiceException('Izin lokasi ditolak.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'Izin lokasi ditolak permanen. Aktifkan lewat pengaturan aplikasi.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return LatLng(position.latitude, position.longitude);
  }

  Future<String?> reverseGeocode(LatLng point) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isEmpty) return null;
      final formatted = formatPlacemarkAddress(placemarks.first);
      return formatted.isNotEmpty ? formatted : null;
    } catch (_) {
      return null;
    }
  }

  Future<LatLng?> searchLocation(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return null;
    try {
      final results = await _geocoding.locationFromAddress(cleanQuery);
      if (results.isEmpty) return null;
      final first = results.first;
      return LatLng(first.latitude, first.longitude);
    } catch (_) {
      return null;
    }
  }
}
