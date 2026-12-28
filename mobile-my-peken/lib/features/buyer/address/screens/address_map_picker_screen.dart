import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../models/user_address.dart';

class AddressMapPickerScreen extends StatefulWidget {
  const AddressMapPickerScreen({
    super.key,
    this.initialPoint,
    this.savedAddresses = const [],
    this.locationService,
  });

  final LatLng? initialPoint;
  final List<UserAddress> savedAddresses;
  final LocationService? locationService;

  @override
  State<AddressMapPickerScreen> createState() => _AddressMapPickerScreenState();
}

class _AddressMapPickerScreenState extends State<AddressMapPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  late final LocationService _locationService = widget.locationService ?? LocationService();

  late LatLng _selectedPoint = widget.initialPoint ?? kDefaultBaliCenter;
  String _resolvedAddress = '';
  bool _mapReady = false;
  bool _resolvingAddress = false;
  bool _locating = false;
  bool _searching = false;
  int _geocodeSeq = 0;

  @override
  void dispose() {
    _mapController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message, {Color color = AppColors.highlight}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  Future<void> _onMapReady() async {
    _mapReady = true;
    if (widget.initialPoint != null) {
      await _resolveAddress(_selectedPoint);
      return;
    }
    try {
      final current = await _locationService.getCurrentPosition();
      if (!mounted) return;
      await _selectPoint(current, moveMap: true);
    } catch (_) {
      if (!mounted) return;
      await _resolveAddress(_selectedPoint);
    }
  }

  Future<void> _resolveAddress(LatLng point) async {
    final seq = ++_geocodeSeq;
    setState(() => _resolvingAddress = true);
    final address = await _locationService.reverseGeocode(point);
    if (!mounted || seq != _geocodeSeq) return;
    setState(() {
      _resolvedAddress = address ?? '';
      _resolvingAddress = false;
    });
  }

  Future<void> _selectPoint(LatLng point, {bool moveMap = false}) async {
    setState(() => _selectedPoint = point);
    if (moveMap && _mapReady) {
      _mapController.move(point, 16);
    }
    await _resolveAddress(point);
  }

  Future<void> _moveToCurrentLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final current = await _locationService.getCurrentPosition();
      if (!mounted) return;
      await _selectPoint(current, moveMap: true);
    } on LocationServiceException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Gagal mengambil lokasi saat ini.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _handleSearch() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty || _searching) return;
    FocusScope.of(context).unfocus();
    setState(() => _searching = true);
    final found = await _locationService.searchLocation(query);
    if (!mounted) return;
    setState(() => _searching = false);
    if (found == null) {
      _showMessage('Lokasi tidak ditemukan. Coba kata kunci lebih spesifik.');
      return;
    }
    await _selectPoint(found, moveMap: true);
  }

  bool _isSamePoint(double lat, double lng) =>
      (lat - _selectedPoint.latitude).abs() < 0.00001 &&
      (lng - _selectedPoint.longitude).abs() < 0.00001;

  void _confirmSelection() {
    Navigator.pop(
      context,
      PickedLocation(
        latitude: _selectedPoint.latitude,
        longitude: _selectedPoint.longitude,
        address: _resolvedAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherMarkers = widget.savedAddresses
        .where((addr) => addr.hasPinpoint && !_isSamePoint(addr.latitude!, addr.longitude!))
        .map(
          (addr) => Marker(
            point: LatLng(addr.latitude!, addr.longitude!),
            width: 32,
            height: 32,
            alignment: Alignment.topCenter,
            child: const Icon(Icons.location_on, color: AppColors.gray, size: 32),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Pinpoint Lokasi')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: 16,
                    onMapReady: _onMapReady,
                    onTap: (_, point) => _selectPoint(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: kOsmTileUrl,
                      userAgentPackageName: kOsmUserAgent,
                    ),
                    if (otherMarkers.isNotEmpty) MarkerLayer(markers: otherMarkers),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedPoint,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_on,
                            color: AppColors.highlight,
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 12,
                  left: 14,
                  right: 14,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.pureWhite,
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _handleSearch(),
                      decoration: InputDecoration(
                        hintText: 'Cari nama jalan atau wilayah...',
                        prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.gray),
                        suffixIcon: _searching
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                              )
                            : IconButton(
                                icon: const Icon(Icons.arrow_forward, size: 18),
                                color: AppColors.brand,
                                onPressed: _handleSearch,
                              ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 14,
                  child: FloatingActionButton.small(
                    backgroundColor: AppColors.pureWhite,
                    foregroundColor: AppColors.brand,
                    tooltip: 'Lokasi saya',
                    onPressed: _locating ? null : _moveToCurrentLocation,
                    child: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.pureWhite,
              border: Border(top: BorderSide(color: AppColors.lightGray)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ketuk peta untuk menentukan titik lokasi',
                    style: TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                  const SizedBox(height: 6),
                  if (_resolvingAddress)
                    const Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Mengambil alamat...',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    )
                  else
                    Text(
                      _resolvedAddress.isNotEmpty
                          ? _resolvedAddress
                          : 'Alamat otomatis tidak ditemukan, koordinat tetap dapat disimpan.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _resolvedAddress.isNotEmpty ? AppColors.black : AppColors.gray,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Lat: ${_selectedPoint.latitude.toStringAsFixed(6)}, '
                    'Lng: ${_selectedPoint.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.gray),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _resolvingAddress ? null : _confirmSelection,
                    child: const Text('Pilih Lokasi Ini'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
