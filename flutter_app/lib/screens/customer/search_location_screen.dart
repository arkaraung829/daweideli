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

enum _Field { pickup, dest }

/// C3 (Uber-style) — "Where to?" search. Both pickup and destination are
/// editable/typeable; the focused field drives the results. "Set on map" is an
/// option for the active field. Pickup defaults to the current location.
class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});
  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final _store = PlacesStore.instance;
  final _pickupCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  final _destFocus = FocusNode();
  Timer? _debounce;

  _Field _active = _Field.dest;
  GeoPoint? _pickup;
  GeoPoint? _dropoff;

  List<SavedPlace> _results = [];
  SavedPlace? _home, _work;
  List<SavedPlace> _recents = [];

  @override
  void initState() {
    super.initState();
    _loadPickup();
    _loadSaved();
    WidgetsBinding.instance.addPostFrameCallback((_) => _destFocus.requestFocus());
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _destCtrl.dispose();
    _destFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadPickup() async {
    final pos = await LocationService.instance.current();
    if (pos == null) {
      _pickup = const GeoPoint(daweiCenterLat, daweiCenterLng, label: 'Dawei');
      _pickupCtrl.text = 'Dawei (location off)';
      setState(() {});
      return;
    }
    final label = await GeocodeService.instance.label(pos.latitude, pos.longitude);
    if (!mounted) return;
    _pickup = GeoPoint(pos.latitude, pos.longitude, label: label);
    _pickupCtrl.text = label;
    setState(() {});
  }

  Future<void> _loadSaved() async {
    final h = await _store.home();
    final w = await _store.work();
    final r = await _store.recents();
    if (!mounted) return;
    setState(() { _home = h; _work = w; _recents = r; });
  }

  TextEditingController get _activeCtrl =>
      _active == _Field.pickup ? _pickupCtrl : _destCtrl;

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
        setState(() =>
            _results = [...local.where((p) => p.label != g.label), g]);
      }
    });
  }

  /// Apply a chosen place to the active field. If it completes a pickup+dropoff
  /// pair (picking the destination), proceed to pricing.
  Future<void> _apply(SavedPlace place) async {
    if (_active == _Field.pickup) {
      _pickup = place.toPoint();
      _pickupCtrl.text = place.label;
      setState(() { _results = []; _active = _Field.dest; });
      _destFocus.requestFocus();
      return;
    }
    _dropoff = place.toPoint();
    _destCtrl.text = place.label;
    await _store.addRecent(place);
    _proceed();
  }

  void _proceed() {
    if (_pickup == null || _dropoff == null) return;
    final booking = context.read<BookingController>();
    booking.setPickup(_pickup!);
    booking.setDropoff(_dropoff!);
    context.push('/customer/price');
  }

  Future<void> _pickOnMap() async {
    final res = await Navigator.of(context).push<SavedPlace>(
      MaterialPageRoute(
          builder: (_) => MapPickerScreen(
              title: _active == _Field.pickup ? 'Set pickup' : 'Set drop-off')),
    );
    if (res != null) _apply(res);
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
    final typing = _activeCtrl.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Where to deliver?'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                _field(
                  dotColor: AppColors.success,
                  controller: _pickupCtrl,
                  hint: 'Pickup location',
                  onTap: () => setState(() => _active = _Field.pickup),
                  onChanged: (v) { _active = _Field.pickup; _onQuery(v); },
                ),
                const Divider(height: 1),
                _field(
                  dotColor: AppColors.danger,
                  square: true,
                  controller: _destCtrl,
                  focusNode: _destFocus,
                  hint: 'Where to deliver?',
                  onTap: () => setState(() => _active = _Field.dest),
                  onChanged: (v) { _active = _Field.dest; _onQuery(v); },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(child: typing ? _searchResults() : _suggestions()),
        ],
      ),
    );
  }

  Widget _field({
    required Color dotColor,
    required TextEditingController controller,
    required String hint,
    required VoidCallback onTap,
    required ValueChanged<String> onChanged,
    FocusNode? focusNode,
    bool square = false,
  }) {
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
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onTap: () {
              onTap();
              // Select all so a pre-filled value can be replaced immediately.
              controller.selection = TextSelection(
                  baseOffset: 0, extentOffset: controller.text.length);
            },
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      splashRadius: 18,
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchResults() => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          for (final r in _results)
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(r.label),
              onTap: () => _apply(r),
            ),
          ListTile(
            leading: const Icon(Icons.map_outlined, color: AppColors.primary),
            title: Text(_active == _Field.pickup
                ? 'Set pickup on map'
                : 'Set drop-off on map'),
            onTap: _pickOnMap,
          ),
        ],
      );

  Widget _suggestions() => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          ListTile(
            leading: const Icon(Icons.map_outlined, color: AppColors.primary),
            title: Text(_active == _Field.pickup
                ? 'Set pickup on map'
                : 'Set drop-off on map'),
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
                onTap: () => _apply(r),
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
        onTap: place == null ? onAdd : () => _apply(place),
      );
}
