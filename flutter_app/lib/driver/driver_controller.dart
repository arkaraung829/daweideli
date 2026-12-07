import 'dart:async';

import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../services/location_service.dart';

/// Drives the driver experience: online toggle + live GPS streaming, the list of
/// available jobs, accepting a job, and advancing it with camera photo-proof.
/// Works live (Supabase) or preview (simulated job) so it runs without a backend.
class DriverController extends ChangeNotifier {
  final _svc = SupabaseService.instance;
  final _loc = LocationService.instance;
  final _picker = ImagePicker();

  bool online = false;
  List<DeliveryOrder> jobs = [];
  DeliveryOrder? active;
  String? lastProofUrl;

  StreamSubscription<Position>? _gpsSub;
  StreamSubscription<List<DeliveryOrder>>? _jobsSub;

  Future<void> goOnline(bool value) async {
    online = value;
    notifyListeners();
    if (value) {
      await _startGps();
      _startJobs();
    } else {
      await _stop();
      await _svc.setOnline(false).catchError((_) {});
    }
  }

  Future<void> _startGps() async {
    if (!AppConfig.isConfigured) return;
    await _svc.setOnline(true).catchError((_) {});
    final p = await _loc.current();
    if (p != null) await _svc.updateLocation(p.latitude, p.longitude).catchError((_) {});
    _gpsSub = _loc.stream().listen((pos) {
      _svc.updateLocation(pos.latitude, pos.longitude).catchError((_) {});
    });
  }

  void _startJobs() {
    if (AppConfig.isConfigured) {
      _jobsSub = _svc.watchAvailableJobs().listen((list) {
        jobs = list;
        notifyListeners();
      });
    } else {
      // preview: one sample job appears shortly after going online
      Future.delayed(const Duration(seconds: 2), () {
        if (!online) return;
        jobs = [
          DeliveryOrder(
            id: 1042,
            customerId: 'preview',
            pickup: daweiPlaces[0].toPoint(),
            dropoff: daweiPlaces[1].toPoint(),
            distanceKm: 3.2,
            deliveryFee: 2000,
            status: OrderStatus.searching,
            createdAt: DateTime.now(),
          )
        ];
        notifyListeners();
      });
    }
  }

  Future<void> accept(DeliveryOrder o) async {
    if (AppConfig.isConfigured) {
      await _svc.acceptOrder(o.id);
    }
    active = o;
    jobs = [];
    notifyListeners();
  }

  /// Capture a photo with the camera and upload it to the `proofs` bucket.
  Future<String?> _capture(String tag) async {
    final shot = await _picker.pickImage(
        source: ImageSource.camera, imageQuality: 60, maxWidth: 1280);
    if (shot == null) return null;
    if (!AppConfig.isConfigured || active == null) {
      lastProofUrl = shot.path; // preview: just keep the local path
      notifyListeners();
      return shot.path;
    }
    final bytes = await shot.readAsBytes();
    final url = await _svc.uploadProof('order_${active!.id}/$tag.jpg', bytes);
    lastProofUrl = url;
    notifyListeners();
    return url;
  }

  Future<void> markPickedUp() async {
    final url = await _capture('pickup');
    final p = await _loc.current();
    if (AppConfig.isConfigured && active != null) {
      await _svc.advanceStatus(active!.id, 'picked_up',
          proofUrl: url, lat: p?.latitude, lng: p?.longitude);
    }
  }

  Future<void> markDelivered() async {
    final url = await _capture('delivered');
    final p = await _loc.current();
    if (AppConfig.isConfigured && active != null) {
      await _svc.advanceStatus(active!.id, 'delivered',
          proofUrl: url, lat: p?.latitude, lng: p?.longitude);
    }
    active = null;
    notifyListeners();
  }

  Future<void> _stop() async {
    await _gpsSub?.cancel();
    await _jobsSub?.cancel();
    _gpsSub = null;
    _jobsSub = null;
    jobs = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
