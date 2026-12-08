import 'package:flutter/material.dart';

import '../../services/places_store.dart';
import '../../theme.dart';
import 'map_picker_screen.dart';

/// Manage Home / Work saved places (set, change, remove).
class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});
  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  final _store = PlacesStore.instance;
  SavedPlace? _home, _work;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await _store.home();
    final w = await _store.work();
    if (mounted) setState(() { _home = h; _work = w; });
  }

  Future<void> _edit(bool isHome) async {
    final res = await Navigator.of(context).push<SavedPlace>(
      MaterialPageRoute(
          builder: (_) =>
              MapPickerScreen(title: isHome ? 'Set Home' : 'Set Work')),
    );
    if (res == null) return;
    final place = SavedPlace(isHome ? 'Home' : 'Work', res.lat, res.lng);
    isHome ? await _store.setHome(place) : await _store.setWork(place);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: ListView(
        children: [
          _tile(Icons.home_outlined, 'Home', _home, () => _edit(true)),
          _tile(Icons.work_outline, 'Work', _work, () => _edit(false)),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String name, SavedPlace? place, VoidCallback onEdit) =>
      ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(name),
        subtitle: Text(place?.label ?? 'Not set',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: TextButton(
          onPressed: onEdit,
          child: Text(place == null ? 'Set' : 'Change'),
        ),
        onTap: onEdit,
      );
}
