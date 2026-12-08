import 'dart:async';

import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../services/geocode_service.dart';
import '../../services/location_service.dart';
import '../../services/places_store.dart';
import '../../theme.dart';
import 'map_picker_screen.dart';

/// C3 (Uber-style) — "Where to?" search: pickup auto-set to current location,
/// destination search field, Home/Work saved places, recents, and set-on-map.
class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});
  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final _store = PlacesStore.instance;
  final _query = TextEditingController();
  Timer? _debounce;

  GeoPoint? _pickup;
  String _pickupLabel = 'Locating…';
  List<SavedPlace> _results = [];
  SavedPlace? _home, _work;
  List<SavedPlace> _recents = [];

  @override
  void initState() {
    super.initState();
    _loadPickup();
    _loadSaved();
  }

  Future<void> _loadPickup() async {
    final pos = await LocationService.instance.current();
    if (pos == null) {
      setState(() {
        _pickup = const GeoPoint(daweiCenterLat, daweiCenterLng, label: 'Dawei');
        _pickupLabel = 'Dawei (location off)';
      });
      return;
    }
    final label = await GeocodeService.instance.label(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() {
      _pickup = GeoPoint(pos.latitude, pos.longitude, label: 'Current location');
      _pickupLabel = label;
    });
  }

  Future<void> _loadSaved() async {
    final h = await _store.home();
    final w = await _store.work();
    final r = await _store.recents();
    if (!mounted) return;
    setState(() { _home = h; _work = w; _recents = r; });
  }

  void _onQuery(String q) {
    final ql = q.trim().toLowerCase();
    if (ql.isEmpty) {
      setState(() => _results = []);
      return;
    }
    final local = daweiPlaces
        .where((p) => p.name.toLowerCase().contains(ql) || p.nameMy.contains(q))
        .map((p) => SavedPlace(p.name, p.lat, p.lng))
        .toList();
    setState(() => _results = local);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final g = await GeocodeService.instance.search(q);
      if (g != null && mounted) {
        setState(() => _results = [
              ...local.where((p) => p.label != g.label),
              g,
            ]);
      }
    });
  }

  Future<void> _choose(SavedPlace dest) async {
    final booking = context.read<BookingController>();
    booking.setPickup(_pickup ??
        const GeoPoint(daweiCenterLat, daweiCenterLng, label: 'Dawei'));
    booking.setDropoff(dest.toPoint());
    await _store.addRecent(dest);
    if (mounted) context.push('/customer/price');
  }

  Future<void> _pickOnMap() async {
    final res = await Navigator.of(context).push<SavedPlace>(
      MaterialPageRoute(builder: (_) => const MapPickerScreen(title: 'Set drop-off')),
    );
    if (res != null) _choose(res);
  }

  Future<void> _changePickup() async {
    final res = await Navigator.of(context).push<SavedPlace>(
      MaterialPageRoute(builder: (_) => const MapPickerScreen(title: 'Set pickup')),
    );
    if (res != null && mounted) {
      setState(() {
        _pickup = GeoPoint(res.lat, res.lng, label: res.label);
        _pickupLabel = res.label;
      });
    }
  }

  Future<void> _saveSlot(bool isHome) async {
    final res = await Navigator.of(context).push<SavedPlace>(
      MaterialPageRoute(
          builder: (_) =>
              MapPickerScreen(title: isHome ? 'Set Home' : 'Set Work')),
    );
    if (res == null) return;
    final place = SavedPlace(isHome ? 'Home' : 'Work', res.lat, res.lng);
    isHome ? await _store.setHome(place) : await _store.setWork(place);
    _loadSaved();
  }

  @override
  Widget build(BuildContext context) {
    final typing = _query.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Where to deliver?')),
      body: Column(
        children: [
          // Pickup + destination rows (Uber-style stacked inputs)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                _rowField(
                  dotColor: AppColors.success,
                  child: InkWell(
                    onTap: _changePickup,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(_pickupLabel,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _rowField(
                  dotColor: AppColors.danger,
                  square: true,
                  child: TextField(
                    controller: _query,
                    autofocus: true,
                    onChanged: _onQuery,
                    decoration: const InputDecoration(
                      hintText: 'Search destination',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: typing ? _searchResults() : _suggestions(),
          ),
        ],
      ),
    );
  }

  Widget _rowField(
      {required Color dotColor, required Widget child, bool square = false}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: dotColor,
            shape: square ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: square ? BorderRadius.circular(2) : null,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: child),
      ],
    );
  }

  Widget _searchResults() => ListView(
        children: [
          for (final r in _results)
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(r.label),
              onTap: () => _choose(r),
            ),
          ListTile(
            leading: const Icon(Icons.map_outlined, color: AppColors.primary),
            title: const Text('Set location on map'),
            onTap: _pickOnMap,
          ),
        ],
      );

  Widget _suggestions() => ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.map_outlined, color: AppColors.primary),
            title: const Text('Set location on map'),
            onTap: _pickOnMap,
          ),
          const Divider(height: 1),
          _savedTile(Icons.home_outlined, 'Home', _home, () => _saveSlot(true)),
          _savedTile(Icons.work_outline, 'Work', _work, () => _saveSlot(false)),
          if (_recents.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Recent',
                    style: TextStyle(color: AppColors.muted, fontSize: 12)),
              ),
            ),
            for (final r in _recents)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(r.label),
                onTap: () => _choose(r),
              ),
          ],
        ],
      );

  Widget _savedTile(
          IconData icon, String name, SavedPlace? place, VoidCallback onAdd) =>
      ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(name),
        subtitle: place == null ? const Text('Tap to add') : null,
        trailing: place == null ? const Icon(Icons.add) : null,
        onTap: place == null ? onAdd : () => _choose(place),
      );
}
