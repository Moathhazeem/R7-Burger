import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../menu/data/menu_repository.dart';
import '../../menu/models/menu_models.dart';
import '../data/cart_repository.dart';
import '../models/cart_models.dart';

const _kCartKey = 'r7_cart_v1';

class CartState {
  const CartState({
    this.items = const [],
    this.appliedCoupon,
    this.coupons = R7Seed.coupons,
    this.cartRecommendations = const [],
    this.couponMessage,
    this.couponMessageValid = false,
  });

  final List<CartItem> items;
  final Coupon? appliedCoupon;
  final List<Coupon> coupons;
  final List<RecommendationItem> cartRecommendations;
  final String? couponMessage;
  final bool couponMessageValid;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal =>
      items.fold(0, (sum, i) => sum + (i.unitTotal * i.quantity));

  double get discount {
    final c = appliedCoupon;
    if (c == null || subtotal < c.minOrder || c.discountType == 'free_delivery') {
      return 0;
    }
    var disc = c.discountType == 'percent' ? (subtotal * c.value) / 100 : c.value;
    if (c.maxDiscount != null && disc > c.maxDiscount!) {
      disc = c.maxDiscount!;
    }
    return disc.clamp(0, subtotal);
  }

  double get deliveryFee {
    if (items.isEmpty) return 0;
    final freeByTotal = subtotal >= R7Config.freeDeliveryThreshold;
    final freeByCoupon = appliedCoupon != null &&
        appliedCoupon!.discountType == 'free_delivery' &&
        subtotal >= appliedCoupon!.minOrder;
    return (freeByTotal || freeByCoupon) ? 0 : R7Config.baseDeliveryFee;
  }

  double get total => (subtotal - discount + deliveryFee).clamp(0, double.infinity);

  double get freeDeliveryRemaining =>
      (R7Config.freeDeliveryThreshold - subtotal).clamp(0, R7Config.freeDeliveryThreshold);

  double get freeDeliveryProgress =>
      (subtotal / R7Config.freeDeliveryThreshold).clamp(0.0, 1.0);

  CartState copyWith({
    List<CartItem>? items,
    Coupon? appliedCoupon,
    bool clearCoupon = false,
    List<Coupon>? coupons,
    List<RecommendationItem>? cartRecommendations,
    String? couponMessage,
    bool clearCouponMessage = false,
    bool? couponMessageValid,
  }) =>
      CartState(
        items: items ?? this.items,
        appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
        coupons: coupons ?? this.coupons,
        cartRecommendations: cartRecommendations ?? this.cartRecommendations,
        couponMessage:
            clearCouponMessage ? null : (couponMessage ?? this.couponMessage),
        couponMessageValid: couponMessageValid ?? this.couponMessageValid,
      );
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier(this._cartRepo, this._menuRepo, this._storage)
      : super(const CartState()) {
    _init();
  }

  final CartRepository _cartRepo;
  final MenuRepository _menuRepo;
  final SecureStorageService _storage;

  Future<void> _init() async {
    final map = await _storage.readJsonMap(_kCartKey);
    if (map != null) {
      try {
        final savedItems = (map['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList();
        final savedCoupon = map['appliedCoupon'] is Map<String, dynamic>
            ? Coupon.fromJson(map['appliedCoupon'] as Map<String, dynamic>)
            : null;
        state = state.copyWith(items: savedItems, appliedCoupon: savedCoupon);
      } catch (_) {}
    }
    final coupons = await _cartRepo.fetchCoupons();
    state = state.copyWith(coupons: coupons);
    await refreshUpsells();
  }

  Future<void> _persist() async {
    await _storage.writeJson(_kCartKey, {
      'items': state.items.map((e) => e.toJson()).toList(),
      if (state.appliedCoupon != null)
        'appliedCoupon': state.appliedCoupon!.toJson(),
    });
  }

  Future<void> refreshUpsells() async {
    final ids = state.items.map((e) => e.menuItem.id).toList();
    final recs = await _menuRepo.fetchCartRecommendations(ids);
    state = state.copyWith(cartRecommendations: recs);
  }

  void addItem(
    MenuItem item, {
    int quantity = 1,
    SpiceLevel spiceLevel = SpiceLevel.mild,
    List<ModifierOption> modifiers = const [],
    String kitchenNote = '',
  }) {
    final modTotal = modifiers.fold<double>(0, (s, m) => s + m.price);
    final unitTotal = item.price + modTotal;
    final modKey = (modifiers.map((m) => m.id).toList()..sort()).join(',');
    final uid = '${item.id}::${spiceLevel.name}::$modKey::${kitchenNote.trim()}';

    final idx = state.items.indexWhere((c) => c.uid == uid);
    final next = idx >= 0
        ? [
            for (var i = 0; i < state.items.length; i++)
              if (i == idx)
                state.items[i].copyWith(quantity: state.items[i].quantity + quantity)
              else
                state.items[i],
          ]
        : [
            ...state.items,
            CartItem(
              uid: uid,
              menuItem: item,
              quantity: quantity,
              spiceLevel: spiceLevel,
              selectedModifiers: modifiers,
              kitchenNote: kitchenNote,
              unitTotal: unitTotal,
            ),
          ];
    state = state.copyWith(items: next);
    _persist();
    refreshUpsells();
  }

  void updateQuantity(String uid, int delta) {
    final next = state.items
        .map((c) => c.uid == uid ? c.copyWith(quantity: c.quantity + delta) : c)
        .where((c) => c.quantity > 0)
        .toList();
    state = state.copyWith(items: next);
    _persist();
    refreshUpsells();
  }

  void removeItem(String uid) {
    final next = state.items.where((c) => c.uid != uid).toList();
    state = state.copyWith(items: next);
    _persist();
    refreshUpsells();
  }

  void clear() {
    state = state.copyWith(
      items: const [],
      clearCoupon: true,
      clearCouponMessage: true,
    );
    _persist();
    refreshUpsells();
  }

  Future<CouponValidationResult> applyCoupon(String code) async {
    final res = await _cartRepo.validateCoupon(
      code: code,
      subtotal: state.subtotal,
    );
    if (res.valid && res.coupon != null) {
      state = state.copyWith(
        appliedCoupon: res.coupon,
        couponMessage: res.messageAr,
        couponMessageValid: true,
      );
      _persist();
    } else {
      state = state.copyWith(
        couponMessage: res.messageAr,
        couponMessageValid: false,
      );
    }
    return res;
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true, clearCouponMessage: true);
    _persist();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>(
  (ref) => CartNotifier(
    ref.watch(cartRepositoryProvider),
    ref.watch(menuRepositoryProvider),
    ref.watch(secureStorageProvider),
  ),
);
