import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/network/dio_client.dart';
import '../models/driver_location.dart';

class TrackingRepository {
  TrackingRepository(this._client);
  final DioClient _client;

  Future<DriverLocation> fetchLocation({
    required String orderId,
    required double progress,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        '/tracking/$orderId',
        queryParameters: {'progress': progress.clamp(0.0, 1.0)},
      );
      if (res.data != null) {
        return DriverLocation.fromJson(res.data!);
      }
    } catch (_) {}
    // Local interpolation fallback from Nablus branch to Rafidia
    const start = R7Config.nablusBranchCoords;
    const end = R7Config.nablusDefaultCustomerCoords;
    final p = progress.clamp(0.0, 1.0);
    return DriverLocation(
      orderId: orderId,
      lat: start.latitude + (end.latitude - start.latitude) * p,
      lng: start.longitude + (end.longitude - start.longitude) * p,
      progress: p,
      etaMinutes: ((1 - p) * 20).round().clamp(1, 30),
      headingDeg: 225,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
}

final trackingRepositoryProvider = Provider<TrackingRepository>(
  (ref) => TrackingRepository(ref.watch(dioClientProvider)),
);
