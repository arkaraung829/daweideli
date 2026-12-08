import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../services/location_service.dart';
import '../../services/places_store.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C2 — Customer home (Uber/Grab style): full-screen map + a draggable sheet
/// with the "Where to?" bar, always-present Home/Work shortcuts, and recents.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});
  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _store = PlacesStore.instance;
  SavedPlace? _home, _work;
  List<SavedPlace> _recents = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await _store.home();
    final w = await _store.work();
    final r = await _store.recents();
    if (mounted) setState(() { _home = h; _work = w; _recents = r; });
  }

  Future<void> _quickBook(SavedPlace dest) async {
    final booking = context.read<BookingController>();
    final pos = await LocationService.instance.current();
    booking.setPickup(pos != null
        ? GeoPoint(pos.latitude, pos.longitude, label: 'Current location')
        : const GeoPoint(daweiCenterLat, daweiCenterLng, label: 'Dawei'));
    booking.setDropoff(dest.toPoint());
    await _store.addRecent(dest);
    if (mounted) context.push('/customer/price');
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? '';
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const MapView(),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circle(Icons.menu, () => context.push('/customer/profile')),
                    _circle(Icons.receipt_long_outlined,
                        () => context.push('/customer/history')),
                  ],
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.42,
            minChildSize: 0.42,
            maxChildSize: 0.85,
            builder: (context, controller) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16)],
              ),
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Text('Hi ${name.split(' ').first} 👋',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 20)),
                  const Text('Send anything across Dawei',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 14),
                  // Where to? search bar
                  InkWell(
                    onTap: () => context.push('/customer/new'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: AppColors.primary),
                          SizedBox(width: 10),
                          Text('ဘယ်ကိုပို့မလဲ?  ·  Where to?',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Always-present Home / Work / More shortcuts
                  Row(
                    children: [
                      _shortcut(Icons.home_outlined, 'Home', _home),
                      const SizedBox(width: 10),
                      _shortcut(Icons.work_outline, 'Work', _work),
                      const SizedBox(width: 10),
                      _shortcutRaw(Icons.add, 'More',
                          () => context.push('/customer/new')),
                    ],
                  ),
                  if (_recents.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Recent',
                        style: TextStyle(color: AppColors.muted, fontSize: 12)),
                    for (final r in _recents)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.history, color: AppColors.muted),
                        title: Text(r.label,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () => _quickBook(r),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcut(IconData icon, String name, SavedPlace? place) => _shortcutRaw(
        icon,
        place == null ? 'Set $name'.toLowerCase().replaceFirst('set ', 'Set ') : name,
        () => place == null ? context.push('/customer/new') : _quickBook(place),
      );

  Widget _shortcutRaw(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(height: 4),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      );

  Widget _circle(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppColors.text)),
      );
}
