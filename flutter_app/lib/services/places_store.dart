import 'dart:convert';

import 'package:dawei_common/dawei_common.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A named location the user can reuse (saved place or recent).
class SavedPlace {
  final String label;
  final double lat;
  final double lng;
  const SavedPlace(this.label, this.lat, this.lng);

  GeoPoint toPoint() => GeoPoint(lat, lng, label: label);
  Map<String, dynamic> toJson() => {'label': label, 'lat': lat, 'lng': lng};
  factory SavedPlace.fromJson(Map<String, dynamic> j) =>
      SavedPlace(j['label'] as String, (j['lat'] as num).toDouble(), (j['lng'] as num).toDouble());
}

/// Local persistence for Home/Work + recent destinations (shared_preferences).
class PlacesStore {
  PlacesStore._();
  static final PlacesStore instance = PlacesStore._();

  Future<SavedPlace?> _get(String key) async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(key);
    if (s == null) return null;
    return SavedPlace.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }

  Future<void> _set(String key, SavedPlace v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(v.toJson()));
  }

  Future<SavedPlace?> home() => _get('place_home');
  Future<void> setHome(SavedPlace v) => _set('place_home', v);
  Future<SavedPlace?> work() => _get('place_work');
  Future<void> setWork(SavedPlace v) => _set('place_work', v);

  Future<List<SavedPlace>> recents() async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('place_recents') ?? [];
    return list
        .map((s) => SavedPlace.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> addRecent(SavedPlace v) async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('place_recents') ?? [];
    list.removeWhere((s) =>
        (jsonDecode(s) as Map<String, dynamic>)['label'] == v.label);
    list.insert(0, jsonEncode(v.toJson()));
    await p.setStringList('place_recents', list.take(6).toList());
  }
}
