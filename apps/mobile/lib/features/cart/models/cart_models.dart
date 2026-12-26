import '../../menu/models/menu_models.dart';

class CartItem {
  const CartItem({
    required this.uid,
    required this.menuItem,
    required this.quantity,
    required this.spiceLevel,
    required this.selectedModifiers,
    required this.kitchenNote,
    required this.unitTotal,
  });

  final String uid;
  final MenuItem menuItem;
  final int quantity;
  final SpiceLevel spiceLevel;
  final List<ModifierOption> selectedModifiers;
  final String kitchenNote;
  final double unitTotal;

  double get lineTotal => unitTotal * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        uid: uid,
        menuItem: menuItem,
        quantity: quantity ?? this.quantity,
        spiceLevel: spiceLevel,
        selectedModifiers: selectedModifiers,
        kitchenNote: kitchenNote,
        unitTotal: unitTotal,
      );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        uid: json['uid'] as String? ?? '',
        menuItem: MenuItem.fromJson(json['menuItem'] as Map<String, dynamic>),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        spiceLevel: SpiceLevelX.fromJson(json['spiceLevel'] as String?),
        selectedModifiers:
            (json['selectedModifiers'] as List<dynamic>? ?? const [])
                .whereType<Map<String, dynamic>>()
                .map(ModifierOption.fromJson)
                .toList(),
        kitchenNote: json['kitchenNote'] as String? ?? '',
        unitTotal: (json['unitTotal'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'menuItem': menuItem.toJson(),
        'quantity': quantity,
        'spiceLevel': spiceLevel.name,
        'selectedModifiers': selectedModifiers.map((m) => m.toJson()).toList(),
        'kitchenNote': kitchenNote,
        'unitTotal': unitTotal,
      };
}

class Coupon {
  const Coupon({
    required this.code,
    required this.titleAr,
    required this.descriptionAr,
    required this.discountType,
    required this.value,
    required this.minOrder,
    this.maxDiscount,
    required this.expiresAt,
    required this.active,
  });

  final String code;
  final String titleAr;
  final String descriptionAr;
  final String discountType; // percent | fixed | free_delivery
  final double value;
  final double minOrder;
  final double? maxDiscount;
  final String expiresAt;
  final bool active;

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
        code: json['code'] as String? ?? '',
        titleAr: json['titleAr'] as String? ?? '',
        descriptionAr: json['descriptionAr'] as String? ?? '',
        discountType: json['discountType'] as String? ?? 'percent',
        value: (json['value'] as num?)?.toDouble() ?? 0,
        minOrder: (json['minOrder'] as num?)?.toDouble() ?? 0,
        maxDiscount: (json['maxDiscount'] as num?)?.toDouble(),
        expiresAt: json['expiresAt'] as String? ?? '',
        active: json['active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'titleAr': titleAr,
        'descriptionAr': descriptionAr,
        'discountType': discountType,
        'value': value,
        'minOrder': minOrder,
        if (maxDiscount != null) 'maxDiscount': maxDiscount,
        'expiresAt': expiresAt,
        'active': active,
      };
}

class CouponValidationResult {
  const CouponValidationResult({
    required this.valid,
    this.coupon,
    required this.discount,
    required this.freeDelivery,
    required this.messageAr,
  });

  final bool valid;
  final Coupon? coupon;
  final double discount;
  final bool freeDelivery;
  final String messageAr;

  factory CouponValidationResult.fromJson(Map<String, dynamic> json) =>
      CouponValidationResult(
        valid: json['valid'] as bool? ?? false,
        coupon: json['coupon'] is Map<String, dynamic>
            ? Coupon.fromJson(json['coupon'] as Map<String, dynamic>)
            : null,
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        freeDelivery: json['freeDelivery'] as bool? ?? false,
        messageAr: json['messageAr'] as String? ?? '',
      );
}
