import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../services/pharmacy_service.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';

class PharmacyMapScreen extends StatefulWidget {
  const PharmacyMapScreen({super.key});

  @override
  State<PharmacyMapScreen> createState() => _PharmacyMapScreenState();
}

class _PharmacyMapScreenState extends State<PharmacyMapScreen> {
  final MapController _mapController = MapController();
  final PageController _carouselController = PageController(viewportFraction: 0.85);

  Position? _userPosition;
  List<Pharmacy> _pharmacies = [];
  int _selectedIndex = 0;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Harita açılışta boş gelir; kullanıcı "Eczane Bul" butonuna basınca arama başlar.
    // initState'te ağır API çağrısı yapılırsa ANR oluşur.
  }

  @override
  void dispose() {
    _mapController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  Future<void> _findPharmacies() async {
    setState(() {
      _loading = true;
      _error = null;
      _pharmacies = [];
    });

    try {
      // 1. Konum izni kontrol
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() {
          _error = lookupAppLocalizations(Localizations.localeOf(context)).mapPermissionDenied;
          _loading = false;
        });
        return;
      }

      // 2. Konum al
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      // Emülatör (Genellikle Googleplex ABD konumu verir) için Türkiye (İTÜ Maslak) fallback.
      if (pos.longitude < -50 || pos.longitude > 50) {
        pos = Position(
          latitude: 41.1045, // İTÜ Maslak
          longitude: 29.0230,
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      }

      // 3. Eczaneleri çek
      final pharmacies = await PharmacyService().fetchNearby(
        lat: pos.latitude,
        lng: pos.longitude,
        radius: 3000,
      );

      if (!mounted) return;
      setState(() {
        _userPosition = pos;
        _pharmacies = pharmacies;
        _loading = false;
        _selectedIndex = 0;
      });

      // Haritayı kullanıcı konumuna götür
      _mapController.move(
        LatLng(pos.latitude, pos.longitude),
        15.0,
      );
    } catch (e) {
      if (!mounted) return;
      final loc = lookupAppLocalizations(Localizations.localeOf(context));
      String errorMsg = e.toString();
      if (errorMsg.contains('timed out') || errorMsg.contains('zaman aşımı')) {
        errorMsg = loc.apiTimeoutError;
      } else if (errorMsg.contains('unsuccessful') || errorMsg.contains('başarısız')) {
        errorMsg = loc.apiFailureError;
      }
      setState(() {
        _error = loc.mapError(errorMsg);
        _loading = false;
      });
    }
  }

  Future<void> _openDirections(Pharmacy pharmacy) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${pharmacy.lat},${pharmacy.lng}'
      '&travelmode=walking',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      final loc = lookupAppLocalizations(Localizations.localeOf(context));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.mapAppOpenError)),
      );
    }
  }

  void _selectPharmacy(int index) {
    setState(() => _selectedIndex = index);
    final p = _pharmacies[index];
    _mapController.move(LatLng(p.lat, p.lng), 16.0);
    _carouselController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = lookupAppLocalizations(Localizations.localeOf(context));
    final userLatLng = _userPosition != null
        ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
        : const LatLng(41.0082, 28.9784); // Istanbul fallback

    return Scaffold(
      body: Stack(
        children: [
          // ── Harita ──────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userLatLng,
              initialZoom: 14.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.medicine_reminder',
                maxZoom: 19,
              ),
              // Kullanıcı konumu
              if (_userPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userLatLng,
                      width: 44,
                      height: 44,
                      child: _UserMarker(),
                    ),
                  ],
                ),
              // Eczane marker'ları
              MarkerLayer(
                markers: List.generate(_pharmacies.length, (i) {
                  final p = _pharmacies[i];
                  final isSelected = i == _selectedIndex;
                  return Marker(
                    point: LatLng(p.lat, p.lng),
                    width: isSelected ? 52 : 40,
                    height: isSelected ? 52 : 40,
                    child: GestureDetector(
                      onTap: () => _selectPharmacy(i),
                      child: _PharmacyMarker(selected: isSelected),
                    ),
                  );
                }),
              ),
            ],
          ),

          // ── Üst başlık ──────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withAlpha(230),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.local_pharmacy,
                                color: theme.colorScheme.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                        _loading
                            ? loc.mapSearching
                            : _pharmacies.isEmpty && _error == null && _userPosition == null
                                ? loc.mapSearchPrompt
                                : _pharmacies.isEmpty
                                    ? loc.mapNotFound
                                    : loc.mapFound(_pharmacies.length),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MapButton(
                      icon: Icons.my_location,
                      tooltip: loc.mapLocationButton,
                      onTap: () {
                        if (_userPosition != null) {
                          _mapController.move(userLatLng, 15);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Yükleme / Hata / Boş durum ──────────────────────
          if (_loading)
            Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(loc.mapSearching),
                    ],
                  ),
                ),
              ),
            ),

          if (_error != null && !_loading)
            Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_off,
                          size: 48,
                          color: theme.colorScheme.error),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _findPharmacies,
                        icon: const Icon(Icons.refresh),
                        label: Text(loc.mapRetryButton),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Alt Carousel ─────────────────────────────────────
          if (_pharmacies.isNotEmpty && !_loading)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 130,
                child: PageView.builder(
                  controller: _carouselController,
                  itemCount: _pharmacies.length,
                  onPageChanged: (index) {
                    setState(() => _selectedIndex = index);
                    final p = _pharmacies[index];
                    _mapController.move(LatLng(p.lat, p.lng), 16.0);
                  },
                  itemBuilder: (context, index) {
                    final p = _pharmacies[index];
                    final distance = _userPosition != null
                        ? PharmacyService().distanceBetween(
                            p,
                            _userPosition!.latitude,
                            _userPosition!.longitude,
                          )
                        : null;
                    final isSelected = index == _selectedIndex;
                    return AnimatedScale(
                      scale: isSelected ? 1.0 : 0.95,
                      duration: const Duration(milliseconds: 200),
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 6),
                        child: _PharmacyCard(
                          pharmacy: p,
                          distance: distance,
                          isSelected: isSelected,
                          onDirections: () => _openDirections(p),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
      // FAB: Yenile
      floatingActionButton: !_loading
          ? FloatingActionButton.extended(
              onPressed: _findPharmacies,
              icon: const Icon(Icons.search),
              label: Text(loc.mapSearchButton),
              tooltip: loc.mapSearchTooltip,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ─── Kullanıcı Konumu Marker ───────────────────────────────────────
class _UserMarker extends StatefulWidget {
  @override
  State<_UserMarker> createState() => _UserMarkerState();
}

class _UserMarkerState extends State<_UserMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);
  late final Animation<double> _scale =
      Tween(begin: 1.0, end: 1.4).animate(
    CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.blue.withAlpha(50),
        ),
        child: Center(
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withAlpha(100),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Eczane Marker ────────────────────────────────────────────────
class _PharmacyMarker extends StatelessWidget {
  final bool selected;
  const _PharmacyMarker({this.selected = false});

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(120),
            blurRadius: selected ? 12 : 6,
            spreadRadius: selected ? 2 : 0,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.local_pharmacy, color: Colors.white, size: 20),
      ),
    );
  }
}

// ─── Harita Butonu (üst) ──────────────────────────────────────────
class _MapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _MapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withAlpha(230),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 20),
        ),
      ),
    );
  }
}

// ─── Eczane Carousel Kartı ────────────────────────────────────────
class _PharmacyCard extends StatelessWidget {
  final Pharmacy pharmacy;
  final double? distance;
  final bool isSelected;
  final VoidCallback onDirections;

  const _PharmacyCard({
    required this.pharmacy,
    required this.distance,
    required this.isSelected,
    required this.onDirections,
  });

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = lookupAppLocalizations(Localizations.localeOf(context));
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: isSelected
            ? Border.all(color: theme.colorScheme.primary, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.local_pharmacy,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  pharmacy.name.isEmpty ? loc.dutyPharmacy : pharmacy.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (pharmacy.address != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    pharmacy.address!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(140),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (distance != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.directions_walk,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDistance(distance!),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: onDirections,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.directions, size: 16),
            label: Text(
              lookupAppLocalizations(Localizations.localeOf(context))
                  .mapDirectionsButton,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
