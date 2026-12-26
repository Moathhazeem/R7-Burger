class UserProfile {
  const UserProfile({
    required this.isAuthenticated,
    required this.isGuest,
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.loyaltyPoints,
    required this.dietaryPrefs,
    this.notificationsEnabled = true,
  });

  final bool isAuthenticated;
  final bool isGuest;
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final int loyaltyPoints;
  final List<String> dietaryPrefs;
  final bool notificationsEnabled;

  UserProfile copyWith({
    bool? isAuthenticated,
    bool? isGuest,
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    bool clearAvatar = false,
    int? loyaltyPoints,
    List<String>? dietaryPrefs,
    bool? notificationsEnabled,
  }) =>
      UserProfile(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        isGuest: isGuest ?? this.isGuest,
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
        loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
        dietaryPrefs: dietaryPrefs ?? this.dietaryPrefs,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        isAuthenticated: json['isAuthenticated'] as bool? ?? false,
        isGuest: json['isGuest'] as bool? ?? true,
        id: json['id'] as String? ?? 'guest-user',
        name: json['name'] as String? ?? 'ضيف R7',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
        loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt() ?? 180,
        dietaryPrefs: (json['dietaryPrefs'] as List<dynamic>? ?? const ['beef', 'spicy'])
            .map((e) => e.toString())
            .toList(),
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'isAuthenticated': isAuthenticated,
        'isGuest': isGuest,
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        'loyaltyPoints': loyaltyPoints,
        'dietaryPrefs': dietaryPrefs,
        'notificationsEnabled': notificationsEnabled,
      };
}

class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.labelAr,
    required this.city,
    required this.street,
    required this.building,
    required this.floor,
    this.notes,
    required this.lat,
    required this.lng,
    this.isDefault = false,
  });

  final String id;
  final String labelAr;
  final String city;
  final String street;
  final String building;
  final String floor;
  final String? notes;
  final double lat;
  final double lng;
  final bool isDefault;

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) => DeliveryAddress(
        id: json['id'] as String? ?? '',
        labelAr: json['labelAr'] as String? ?? '',
        city: json['city'] as String? ?? 'نابلس',
        street: json['street'] as String? ?? '',
        building: json['building'] as String? ?? '',
        floor: json['floor'] as String? ?? '',
        notes: json['notes'] as String?,
        lat: (json['lat'] as num?)?.toDouble() ?? 32.2228,
        lng: (json['lng'] as num?)?.toDouble() ?? 35.2396,
        isDefault: json['isDefault'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelAr': labelAr,
        'city': city,
        'street': street,
        'building': building,
        'floor': floor,
        if (notes != null) 'notes': notes,
        'lat': lat,
        'lng': lng,
        'isDefault': isDefault,
      };
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.titleAr,
    required this.bodyAr,
    required this.createdAt,
    required this.read,
    required this.type,
    this.orderId,
  });

  final String id;
  final String titleAr;
  final String bodyAr;
  final String createdAt;
  final bool read;
  final String type; // order | offer | ai | system
  final String? orderId;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        titleAr: titleAr,
        bodyAr: bodyAr,
        createdAt: createdAt,
        read: read ?? this.read,
        type: type,
        orderId: orderId,
      );

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String? ?? '',
        titleAr: json['titleAr'] as String? ?? '',
        bodyAr: json['bodyAr'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
        read: json['read'] as bool? ?? false,
        type: json['type'] as String? ?? 'system',
        orderId: json['orderId'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleAr': titleAr,
        'bodyAr': bodyAr,
        'createdAt': createdAt,
        'read': read,
        'type': type,
        if (orderId != null) 'orderId': orderId,
      };
}

class LocalAccount {
  const LocalAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String name;
  final String email;
  final String phone;
  final String password;

  factory LocalAccount.fromJson(Map<String, dynamic> json) => LocalAccount(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        password: json['password'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      };
}
