import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../services/location_service.dart';
import '../../services/places_store.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C2 — Customer home (Uber-style): full-screen map + a sheet with the
/// "Where to?" bar and quick access to Home / Work / recent destinations.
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

  /// One-tap book: pickup = current location, drop-off = the chosen place.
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
    final quick = <SavedPlace>[
      if (_home != null) _home!,
      if (_work != null) _work!,
      ..._recents.take(2),
    ];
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
        ],
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hi ${name.split(' ').first}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            // Where to? search bar
            InkWell(
              onTap: () => context.push('/customer/new'),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.muted),
                    SizedBox(width: 10),
                    Text('ဘယ်ကိုပို့မလဲ?  ·  Where to?',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            // Quick access to saved / recent places
            for (final p in quick)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_iconFor(p.label), color: AppColors.muted),
                title: Text(p.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => _quickBook(p),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String label) {
    if (label == 'Home') return Icons.home_outlined;
    if (label == 'Work') return Icons.work_outline;
    return Icons.history;
  }

  Widget _circle(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppColors.text)),
      );
}
