class DriverLocation {
  const DriverLocation({
    required this.orderId,
    required this.lat,
    required this.lng,
    required this.progress,
    required this.etaMinutes,
    required this.headingDeg,
    required this.updatedAt,
  });

  final String orderId;
  final double lat;
  final double lng;
  final double progress;
  final int etaMinutes;
  final double headingDeg;
  final String updatedAt;

  factory DriverLocation.fromJson(Map<String, dynamic> json) => DriverLocation(
        orderId: json['orderId'] as String? ?? '',
        lat: (json['lat'] as num?)?.toDouble() ?? 32.2211,
        lng: (json['lng'] as num?)?.toDouble() ?? 35.2544,
        progress: (json['progress'] as num?)?.toDouble() ?? 0.35,
        etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 15,
        headingDeg: (json['headingDeg'] as num?)?.toDouble() ?? 225,
        updatedAt: json['updatedAt'] as String? ?? '',
      );
}
