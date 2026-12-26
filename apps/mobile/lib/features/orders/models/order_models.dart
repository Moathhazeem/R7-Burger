import '../../auth/models/user_models.dart';
import '../../cart/models/cart_models.dart';

enum OrderStatus { confirmed, preparing, outForDelivery, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get apiValue => switch (this) {
        OrderStatus.confirmed => 'confirmed',
        OrderStatus.preparing => 'preparing',
        OrderStatus.outForDelivery => 'out_for_delivery',
        OrderStatus.delivered => 'delivered',
        OrderStatus.cancelled => 'cancelled',
      };

  String get labelAr => switch (this) {
        OrderStatus.confirmed => 'تم التأكيد',
        OrderStatus.preparing => 'قيد التحضير',
        OrderStatus.outForDelivery => 'خرج للتوصيل',
        OrderStatus.delivered => 'مكتمل',
        OrderStatus.cancelled => 'ملغي',
      };

  static OrderStatus fromApi(String? value) => switch (value) {
        'preparing' => OrderStatus.preparing,
        'out_for_delivery' => OrderStatus.outForDelivery,
        'delivered' => OrderStatus.delivered,
        'cancelled' => OrderStatus.cancelled,
        _ => OrderStatus.confirmed,
      };
}

enum PaymentMethod { cash, card, wallet }

extension PaymentMethodX on PaymentMethod {
  String get apiValue => name;
  String get titleAr => switch (this) {
        PaymentMethod.cash => 'الدفع نقداً عند الاستلام',
        PaymentMethod.card => 'بطاقة بنكية آمنة',
        PaymentMethod.wallet => 'محفظة R7 الرقمية',
      };

  String get descAr => switch (this) {
        PaymentMethod.cash => 'ادفع للمندوب عند استلام الوجبة ساخنة',
        PaymentMethod.card => 'Visa / Mastercard بدفع إلكتروني مشفّر',
        PaymentMethod.wallet => 'استخدام الرصيد أو نقاط الولاء',
      };

  static PaymentMethod fromApi(String? value) => switch (value) {
        'card' => PaymentMethod.card,
        'wallet' => PaymentMethod.wallet,
        _ => PaymentMethod.cash,
      };
}

class OrderTimelineStep {
  const OrderTimelineStep({
    required this.status,
    required this.titleAr,
    required this.timestamp,
    required this.completed,
  });

  final OrderStatus status;
  final String titleAr;
  final String timestamp;
  final bool completed;

  OrderTimelineStep copyWith({String? timestamp, bool? completed}) =>
      OrderTimelineStep(
        status: status,
        titleAr: titleAr,
        timestamp: timestamp ?? this.timestamp,
        completed: completed ?? this.completed,
      );

  factory OrderTimelineStep.fromJson(Map<String, dynamic> json) =>
      OrderTimelineStep(
        status: OrderStatusX.fromApi(json['status'] as String?),
        titleAr: json['titleAr'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '--:--',
        completed: json['completed'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'status': status.apiValue,
        'titleAr': titleAr,
        'timestamp': timestamp,
        'completed': completed,
      };
}

class OrderReview {
  const OrderReview({
    required this.foodRating,
    required this.deliveryRating,
    required this.packagingRating,
    required this.driverRating,
    required this.comment,
    required this.createdAt,
  });

  final int foodRating;
  final int deliveryRating;
  final int packagingRating;
  final int driverRating;
  final String comment;
  final String createdAt;

  factory OrderReview.fromJson(Map<String, dynamic> json) => OrderReview(
        foodRating: (json['foodRating'] as num?)?.toInt() ?? 5,
        deliveryRating: (json['deliveryRating'] as num?)?.toInt() ?? 5,
        packagingRating: (json['packagingRating'] as num?)?.toInt() ?? 5,
        driverRating: (json['driverRating'] as num?)?.toInt() ?? 5,
        comment: json['comment'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'foodRating': foodRating,
        'deliveryRating': deliveryRating,
        'packagingRating': packagingRating,
        'driverRating': driverRating,
        'comment': comment,
        'createdAt': createdAt,
      };
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    this.idempotencyKey,
    required this.status,
    required this.items,
    required this.address,
    required this.paymentMethod,
    this.couponCode,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.etaMinutes,
    required this.driverName,
    required this.driverPhone,
    required this.createdAt,
    this.cancelReason,
    required this.timeline,
    this.review,
  });

  final String id;
  final String orderNumber;
  final String? idempotencyKey;
  final OrderStatus status;
  final List<CartItem> items;
  final DeliveryAddress address;
  final PaymentMethod paymentMethod;
  final String? couponCode;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  final int etaMinutes;
  final String driverName;
  final String driverPhone;
  final String createdAt;
  final String? cancelReason;
  final List<OrderTimelineStep> timeline;
  final OrderReview? review;

  bool get isActive =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;

  bool get canCancel =>
      status == OrderStatus.confirmed || status == OrderStatus.preparing;

  OrderModel copyWith({
    OrderStatus? status,
    int? etaMinutes,
    String? cancelReason,
    List<OrderTimelineStep>? timeline,
    OrderReview? review,
  }) =>
      OrderModel(
        id: id,
        orderNumber: orderNumber,
        idempotencyKey: idempotencyKey,
        status: status ?? this.status,
        items: items,
        address: address,
        paymentMethod: paymentMethod,
        couponCode: couponCode,
        subtotal: subtotal,
        discount: discount,
        deliveryFee: deliveryFee,
        total: total,
        etaMinutes: etaMinutes ?? this.etaMinutes,
        driverName: driverName,
        driverPhone: driverPhone,
        createdAt: createdAt,
        cancelReason: cancelReason ?? this.cancelReason,
        timeline: timeline ?? this.timeline,
        review: review ?? this.review,
      );

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String? ?? '',
        orderNumber: json['orderNumber'] as String? ?? '',
        idempotencyKey: json['idempotencyKey'] as String?,
        status: OrderStatusX.fromApi(json['status'] as String?),
        items: (json['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList(),
        address: DeliveryAddress.fromJson(
          json['address'] as Map<String, dynamic>? ?? const {},
        ),
        paymentMethod: PaymentMethodX.fromApi(json['paymentMethod'] as String?),
        couponCode: json['couponCode'] as String?,
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num?)?.toDouble() ?? 0,
        etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 25,
        driverName: json['driverName'] as String? ?? 'أحمد أبو عيشة',
        driverPhone: json['driverPhone'] as String? ?? '+970 59 712 4408',
        createdAt: json['createdAt'] as String? ?? '',
        cancelReason: json['cancelReason'] as String?,
        timeline: (json['timeline'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(OrderTimelineStep.fromJson)
            .toList(),
        review: json['review'] is Map<String, dynamic>
            ? OrderReview.fromJson(json['review'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderNumber': orderNumber,
        if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
        'status': status.apiValue,
        'items': items.map((e) => e.toJson()).toList(),
        'address': address.toJson(),
        'paymentMethod': paymentMethod.apiValue,
        if (couponCode != null) 'couponCode': couponCode,
        'subtotal': subtotal,
        'discount': discount,
        'deliveryFee': deliveryFee,
        'total': total,
        'etaMinutes': etaMinutes,
        'driverName': driverName,
        'driverPhone': driverPhone,
        'createdAt': createdAt,
        if (cancelReason != null) 'cancelReason': cancelReason,
        'timeline': timeline.map((e) => e.toJson()).toList(),
        if (review != null) 'review': review!.toJson(),
      };
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final bool fromUser;
  final String text;
  final String timestamp;

  factory SupportMessage.fromJson(Map<String, dynamic> json) => SupportMessage(
        id: json['id'] as String? ?? '',
        fromUser: json['fromUser'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromUser': fromUser,
        'text': text,
        'timestamp': timestamp,
      };
}
