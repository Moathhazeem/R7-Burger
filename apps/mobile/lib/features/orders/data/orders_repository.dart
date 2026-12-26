import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/models/user_models.dart';
import '../../cart/models/cart_models.dart';
import '../models/order_models.dart';

class OrdersRepository {
  OrdersRepository(this._client);
  final DioClient _client;

  Future<OrderModel> createOrder({
    required List<CartItem> items,
    required DeliveryAddress address,
    required PaymentMethod paymentMethod,
    String? couponCode,
    required String idempotencyKey,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        '/orders',
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
        data: {
          'items': items.map((e) => e.toJson()).toList(),
          'address': address.toJson(),
          'paymentMethod': paymentMethod.apiValue,
          if (couponCode != null) 'couponCode': couponCode,
          'idempotencyKey': idempotencyKey,
        },
      );
      final orderMap = res.data?['order'];
      if (orderMap is Map<String, dynamic>) {
        return OrderModel.fromJson(orderMap);
      }
      throw ApiException('تعذر تأكيد الطلب من الخادم.');
    } catch (e) {
      throw ApiException(_client.extractErrorMessage(e, fallback: 'تعذر إرسال الطلب.'));
    }
  }

  Future<void> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        '/orders/$orderId/cancel',
        data: {'reason': reason},
      );
    } catch (e) {
      throw ApiException(_client.extractErrorMessage(e, fallback: 'لا يمكن إلغاء هذا الطلب.'));
    }
  }

  Future<void> advanceOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        '/orders/$orderId/advance',
        data: {'status': status.apiValue},
      );
    } catch (_) {
      // Allow UI progression even when offline.
    }
  }

  Future<void> submitReview({
    required String orderId,
    required int foodRating,
    required int deliveryRating,
    required int packagingRating,
    required int driverRating,
    required String comment,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        '/orders/$orderId/review',
        data: {
          'foodRating': foodRating,
          'deliveryRating': deliveryRating,
          'packagingRating': packagingRating,
          'driverRating': driverRating,
          'comment': comment,
        },
      );
    } catch (e) {
      throw ApiException(_client.extractErrorMessage(e, fallback: 'تعذر حفظ التقييم.'));
    }
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(dioClientProvider)),
);
