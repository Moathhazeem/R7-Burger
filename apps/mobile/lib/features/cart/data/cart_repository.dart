import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/network/dio_client.dart';
import '../models/cart_models.dart';

class CartRepository {
  CartRepository(this._client);
  final DioClient _client;

  Future<List<Coupon>> fetchCoupons() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>('/coupons');
      final list = (res.data?['coupons'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Coupon.fromJson)
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}
    return R7Seed.coupons;
  }

  Future<CouponValidationResult> validateCoupon({
    required String code,
    required double subtotal,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        '/coupons/validate',
        data: {'code': code, 'subtotal': subtotal},
      );
      return CouponValidationResult.fromJson(res.data ?? const {});
    } catch (_) {
      final upper = code.trim().toUpperCase();
      final match = R7Seed.coupons.where((c) => c.code == upper && c.active);
      if (match.isEmpty) {
        return const CouponValidationResult(
          valid: false,
          discount: 0,
          freeDelivery: false,
          messageAr: 'رمز الكوبون غير صالح أو منتهي الصلاحية.',
        );
      }
      final coupon = match.first;
      if (subtotal < coupon.minOrder) {
        return CouponValidationResult(
          valid: false,
          coupon: coupon,
          discount: 0,
          freeDelivery: false,
          messageAr:
              'الحد الأدنى لتفعيل ${coupon.code} هو ₪${coupon.minOrder.toStringAsFixed(0)}.',
        );
      }
      if (coupon.discountType == 'free_delivery') {
        return CouponValidationResult(
          valid: true,
          coupon: coupon,
          discount: 0,
          freeDelivery: true,
          messageAr: 'تم تفعيل التوصيل المجاني (${coupon.code})!',
        );
      }
      var discount = coupon.discountType == 'percent'
          ? (subtotal * coupon.value) / 100
          : coupon.value;
      if (coupon.maxDiscount != null && discount > coupon.maxDiscount!) {
        discount = coupon.maxDiscount!;
      }
      return CouponValidationResult(
        valid: true,
        coupon: coupon,
        discount: discount.clamp(0, subtotal),
        freeDelivery: false,
        messageAr: 'تم تطبيق خصم ₪${discount.toStringAsFixed(0)} بنجاح (${coupon.code}).',
      );
    }
  }
}

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.watch(dioClientProvider)),
);
