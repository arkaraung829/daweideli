enum KycStatus { pending, approved, rejected }

KycStatus kycFromString(String? s) => KycStatus.values.firstWhere(
      (k) => k.name == s,
      orElse: () => KycStatus.pending,
    );

/// Driver-specific data — mirrors the `drivers` table.
class Driver {
  final String id;
  final String vehicleType;
  final String? plateNo;
  final KycStatus kycStatus;
  final String? kycRejectReason;
  final bool isOnline;
  final double? currentLat;
  final double? currentLng;
  final int commissionOwed; // kyats

  const Driver({
    required this.id,
    this.vehicleType = 'motorbike',
    this.plateNo,
    this.kycStatus = KycStatus.pending,
    this.kycRejectReason,
    this.isOnline = false,
    this.currentLat,
    this.currentLng,
    this.commissionOwed = 0,
  });

  bool get canGoOnline => kycStatus == KycStatus.approved;

  factory Driver.fromJson(Map<String, dynamic> j) => Driver(
        id: j['id'] as String,
        vehicleType: (j['vehicle_type'] ?? 'motorbike') as String,
        plateNo: j['plate_no'] as String?,
        kycStatus: kycFromString(j['kyc_status'] as String?),
        kycRejectReason: j['kyc_reject_reason'] as String?,
        isOnline: (j['is_online'] as bool?) ?? false,
        currentLat: (j['current_lat'] as num?)?.toDouble(),
        currentLng: (j['current_lng'] as num?)?.toDouble(),
        commissionOwed: (j['commission_owed'] as num?)?.toInt() ?? 0,
      );
}
