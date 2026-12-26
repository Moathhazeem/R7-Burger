import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/tracking_repository.dart';
import '../models/driver_location.dart';
import '../../orders/models/order_models.dart';
import '../../orders/providers/orders_provider.dart';

class TrackingState {
  const TrackingState({
    this.progress = 0.25,
    this.driverLocation,
  });

  final double progress;
  final DriverLocation? driverLocation;

  TrackingState copyWith({
    double? progress,
    DriverLocation? driverLocation,
  }) =>
      TrackingState(
        progress: progress ?? this.progress,
        driverLocation: driverLocation ?? this.driverLocation,
      );
}

class TrackingNotifier extends StateNotifier<TrackingState> {
  TrackingNotifier(this._repo, this._orderId, OrderStatus? initialStatus)
      : super(TrackingState(progress: _initialProgress(initialStatus))) {
    _sync(initialStatus);
  }

  final TrackingRepository _repo;
  final String _orderId;
  Timer? _timer;

  static double _initialProgress(OrderStatus? status) => switch (status) {
        OrderStatus.delivered => 1.0,
        OrderStatus.outForDelivery => 0.32,
        OrderStatus.preparing => 0.14,
        _ => 0.04,
      };

  void syncForStatus(OrderStatus status) {
    _sync(status);
  }

  Future<void> _sync(OrderStatus? status) async {
    _timer?.cancel();
    if (status == OrderStatus.outForDelivery) {
      await _poll();
      _timer = Timer.periodic(const Duration(seconds: 3), (_) {
        final next = (state.progress + 0.05).clamp(0.0, 0.96);
        state = state.copyWith(progress: next);
        _poll();
      });
    } else {
      final p = _initialProgress(status);
      state = state.copyWith(progress: p);
      await _poll();
    }
  }

  Future<void> _poll() async {
    final loc = await _repo.fetchLocation(
      orderId: _orderId,
      progress: state.progress,
    );
    if (mounted) {
      state = state.copyWith(driverLocation: loc);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final trackingProvider =
    StateNotifierProvider.autoDispose.family<TrackingNotifier, TrackingState, String>(
  (ref, orderId) {
    final status = ref.read(ordersProvider).findById(orderId)?.status;
    return TrackingNotifier(
      ref.watch(trackingRepositoryProvider),
      orderId,
      status,
    );
  },
);
