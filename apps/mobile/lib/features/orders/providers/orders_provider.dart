import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../data/orders_repository.dart';
import '../models/order_models.dart';

const _kOrdersKey = 'r7_orders_v1';
const _kSupportChatsKey = 'r7_support_chats_v1';

class OrdersState {
  const OrdersState({
    required this.orders,
    this.activeOrderId,
    this.supportChats = const {},
    this.submitting = false,
  });

  final List<OrderModel> orders;
  final String? activeOrderId;
  final Map<String, List<SupportMessage>> supportChats;
  final bool submitting;

  OrderModel? get activeOrder {
    if (orders.isEmpty) return null;
    if (activeOrderId != null) {
      final hit = orders.where((o) => o.id == activeOrderId);
      if (hit.isNotEmpty) return hit.first;
    }
    final ongoing = orders.where((o) => o.isActive);
    return ongoing.isNotEmpty ? ongoing.first : orders.first;
  }

  OrderModel? get ongoingOrder {
    final ongoing = orders.where((o) => o.isActive);
    return ongoing.isNotEmpty ? ongoing.first : null;
  }

  OrderModel? findById(String id) {
    final hit = orders.where((o) => o.id == id);
    return hit.isNotEmpty ? hit.first : null;
  }

  List<SupportMessage> messagesForOrder(String orderId, String orderNumber) {
    final existing = supportChats[orderId];
    if (existing != null && existing.isNotEmpty) return existing;
    return [
      SupportMessage(
        id: 'sup-init-$orderId',
        fromUser: false,
        text:
            'مرحباً! فريق دعم مطعم R7 Burger (فرع نابلس) معك بخصوص طلبك $orderNumber. كيف بنقدر نساعدك؟',
        timestamp: _nowTime(),
      ),
    ];
  }

  OrdersState copyWith({
    List<OrderModel>? orders,
    String? activeOrderId,
    bool clearActiveOrderId = false,
    Map<String, List<SupportMessage>>? supportChats,
    bool? submitting,
  }) =>
      OrdersState(
        orders: orders ?? this.orders,
        activeOrderId:
            clearActiveOrderId ? null : (activeOrderId ?? this.activeOrderId),
        supportChats: supportChats ?? this.supportChats,
        submitting: submitting ?? this.submitting,
      );
}

String _nowTime() {
  try {
    return DateFormat('HH:mm').format(DateTime.now());
  } catch (_) {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}

class OrdersNotifier extends StateNotifier<OrdersState> {
  OrdersNotifier(this._repo, this._storage, this._ref)
      : super(
          OrdersState(
            orders: R7Seed.initialPastOrders(),
            activeOrderId: 'ord-r7-1041',
          ),
        ) {
    _hydrate();
  }

  final OrdersRepository _repo;
  final SecureStorageService _storage;
  final Ref _ref;

  Future<void> _hydrate() async {
    final list = await _storage.readJsonList(_kOrdersKey);
    if (list != null && list.isNotEmpty) {
      try {
        final parsed = list
            .whereType<Map<String, dynamic>>()
            .map(OrderModel.fromJson)
            .toList();
        if (parsed.isNotEmpty) {
          final ongoing = parsed.where((o) => o.isActive);
          state = state.copyWith(
            orders: parsed,
            activeOrderId: ongoing.isNotEmpty ? ongoing.first.id : parsed.first.id,
          );
        }
      } catch (_) {}
    }

    final chatsMap = await _storage.readJsonMap(_kSupportChatsKey);
    if (chatsMap != null) {
      try {
        final restored = <String, List<SupportMessage>>{};
        chatsMap.forEach((key, value) {
          if (value is List) {
            restored[key] = value
                .whereType<Map<String, dynamic>>()
                .map(SupportMessage.fromJson)
                .toList();
          }
        });
        state = state.copyWith(supportChats: restored);
      } catch (_) {}
    }
  }

  Future<void> _persistOrders() async {
    await _storage.writeJson(
      _kOrdersKey,
      state.orders.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _persistSupportChats() async {
    await _storage.writeJson(
      _kSupportChatsKey,
      state.supportChats.map(
        (key, list) => MapEntry(key, list.map((m) => m.toJson()).toList()),
      ),
    );
  }

  String generateIdempotencyKey() {
    final rand = Random().nextInt(999999).toString().padLeft(6, '0');
    return 'idem-${DateTime.now().millisecondsSinceEpoch}-$rand';
  }

  void setActiveOrder(String orderId) {
    state = state.copyWith(activeOrderId: orderId);
  }

  Future<OrderModel> placeOrder({
    required PaymentMethod paymentMethod,
    required String idempotencyKey,
  }) async {
    final cart = _ref.read(cartProvider);
    final auth = _ref.read(authProvider);
    state = state.copyWith(submitting: true);
    try {
      final created = await _repo.createOrder(
        items: cart.items,
        address: auth.selectedAddress,
        paymentMethod: paymentMethod,
        couponCode: cart.appliedCoupon?.code,
        idempotencyKey: idempotencyKey,
      );
      final updated = [
        created,
        ...state.orders.where((o) => o.id != created.id),
      ];
      state = state.copyWith(
        orders: updated,
        activeOrderId: created.id,
        submitting: false,
      );
      await _persistOrders();
      _ref.read(cartProvider.notifier).clear();
      _ref.read(authProvider.notifier).addLoyaltyPoints(created.total.round());
      _ref.read(authProvider.notifier).pushOrderNotification(
            titleAr: 'تم تأكيد طلبك ${created.orderNumber}',
            bodyAr:
                'بدأ المطبخ بتجهيز وجبتك. الوقت المتوقع للتوصيل ${created.etaMinutes} دقيقة.',
            orderId: created.id,
          );
      return created;
    } catch (e) {
      state = state.copyWith(submitting: false);
      rethrow;
    }
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    await _repo.cancelOrder(orderId: orderId, reason: reason);
    final next = state.orders
        .map((o) => o.id == orderId
            ? o.copyWith(status: OrderStatus.cancelled, cancelReason: reason)
            : o)
        .toList();
    state = state.copyWith(orders: next);
    await _persistOrders();
  }

  Future<void> advanceOrderStatus(String orderId, OrderStatus nextStatus) async {
    await _repo.advanceOrderStatus(orderId: orderId, status: nextStatus);
    const progression = [
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    final targetIdx = progression.indexOf(nextStatus);
    final now = _nowTime();
    final eta = switch (nextStatus) {
      OrderStatus.preparing => 18,
      OrderStatus.outForDelivery => 9,
      OrderStatus.delivered => 0,
      _ => 25,
    };

    final next = state.orders.map((o) {
      if (o.id != orderId) return o;
      final newTimeline = [
        for (var i = 0; i < o.timeline.length; i++)
          o.timeline[i].copyWith(
            completed: i <= targetIdx,
            timestamp: i == targetIdx ? now : o.timeline[i].timestamp,
          ),
      ];
      return o.copyWith(status: nextStatus, etaMinutes: eta, timeline: newTimeline);
    }).toList();
    state = state.copyWith(orders: next);
    await _persistOrders();
  }

  Future<void> submitReview({
    required String orderId,
    required int foodRating,
    required int deliveryRating,
    required int packagingRating,
    required int driverRating,
    required String comment,
  }) {
    return _submitReview(
      orderId: orderId,
      foodRating: foodRating,
      deliveryRating: deliveryRating,
      packagingRating: packagingRating,
      driverRating: driverRating,
      comment: comment,
    );
  }

  Future<void> _submitReview({
    required String orderId,
    required int foodRating,
    required int deliveryRating,
    required int packagingRating,
    required int driverRating,
    required String comment,
  }) async {
    await _repo.submitReview(
      orderId: orderId,
      foodRating: foodRating,
      deliveryRating: deliveryRating,
      packagingRating: packagingRating,
      driverRating: driverRating,
      comment: comment.trim(),
    );
    final review = OrderReview(
      foodRating: foodRating,
      deliveryRating: deliveryRating,
      packagingRating: packagingRating,
      driverRating: driverRating,
      comment: comment.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    final next = state.orders
        .map((o) => o.id == orderId ? o.copyWith(review: review) : o)
        .toList();
    state = state.copyWith(orders: next);
    await _persistOrders();
    _ref.read(authProvider.notifier).addLoyaltyPoints(25);
  }

  void reorder(OrderModel order) {
    final cartNotifier = _ref.read(cartProvider.notifier);
    for (final line in order.items) {
      cartNotifier.addItem(
        line.menuItem,
        quantity: line.quantity,
        spiceLevel: line.spiceLevel,
        modifiers: line.selectedModifiers,
        kitchenNote: line.kitchenNote,
      );
    }
  }

  void sendSupportMessage(OrderModel order, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    final current = state.messagesForOrder(order.id, order.orderNumber);
    final now = _nowTime();

    final replyText = _buildStoreSupportReply(order, text);

    final updated = [
      ...current,
      SupportMessage(
        id: 'sup-u-${DateTime.now().millisecondsSinceEpoch}',
        fromUser: true,
        text: text,
        timestamp: now,
      ),
      SupportMessage(
        id: 'sup-r-${DateTime.now().millisecondsSinceEpoch + 1}',
        fromUser: false,
        text: replyText,
        timestamp: now,
      ),
    ];

    state = state.copyWith(
      supportChats: {...state.supportChats, order.id: updated},
    );
    _persistSupportChats();
  }

  String _buildStoreSupportReply(OrderModel order, String userText) {
    final lower = userText.toLowerCase();
    if (lower.contains('متى') || lower.contains('وقت') || lower.contains('وين') || lower.contains('تاخر')) {
      return switch (order.status) {
        OrderStatus.confirmed =>
          'طلبك ${order.orderNumber} مؤكد الآن وسيدخل التحضير فوراً. الوقت المتوقع للتوصيل حوالي ${order.etaMinutes} دقيقة.',
        OrderStatus.preparing =>
          'المطبخ يحضّر طلبك ${order.orderNumber} الآن على الشواية! الوقت المتوقع للوصول ${order.etaMinutes} دقيقة.',
        OrderStatus.outForDelivery =>
          'طلبك ${order.orderNumber} في الطريق مع المندوب ${order.driverName} وسيصلك خلال ${order.etaMinutes} دقيقة.',
        OrderStatus.delivered =>
          'تم تسليم الطلب ${order.orderNumber} بنجاح. إذا في أي ملاحظة لا تتردد بإبلاغنا!',
        OrderStatus.cancelled =>
          'الطلب ${order.orderNumber} تم إلغاؤه مسبقاً. يسعدنا خدمتك بطلب جديد في أي وقت.',
      };
    }
    if (lower.contains('مندوب') || lower.contains('سائق') || lower.contains('اتصال') || lower.contains('رقم')) {
      return 'يمكنك التواصل مباشرة مع المندوب ${order.driverName} على الرقم ${order.driverPhone}، كما أرسلنا له تنبيهاً من طرفنا.';
    }
    if (lower.contains('ملاحظ') || lower.contains('تعديل') || lower.contains('صوص') || lower.contains('بدون')) {
      if (order.canCancel) {
        return 'تم تسجيل ملاحظتك وإبلاغ مطبخ فرع نابلس فوراً لتنفيذها على طلبك ${order.orderNumber}.';
      }
      return 'الطلب خرج مع المندوب بالفعل، لكن تم إبلاغ مشرف الفرع بملاحظتك لمتابعتها معك.';
    }
    return 'تم استلام رسالتك بخصوص الطلب ${order.orderNumber} وإبلاغ مشرف فرع R7 نابلس مباشرة. سنرد عليك بأسرع وقت!';
  }

  void clearAllOrders() {
    state = const OrdersState(orders: [], supportChats: {});
    _storage.delete(_kOrdersKey);
    _storage.delete(_kSupportChatsKey);
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, OrdersState>(
  (ref) => OrdersNotifier(
    ref.watch(ordersRepositoryProvider),
    ref.watch(secureStorageProvider),
    ref,
  ),
);
