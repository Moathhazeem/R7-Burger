import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/user_models.dart';

const _kSessionKey = 'r7_session_v1';
const _kAccountsKey = 'r7_accounts_v1';

class AuthState {
  const AuthState({
    required this.themeMode,
    required this.hasSeenOnboarding,
    required this.user,
    required this.addresses,
    required this.selectedAddressId,
    required this.notifications,
    this.initialized = false,
  });

  final ThemeMode themeMode;
  final bool hasSeenOnboarding;
  final UserProfile user;
  final List<DeliveryAddress> addresses;
  final String selectedAddressId;
  final List<AppNotification> notifications;
  final bool initialized;

  DeliveryAddress get selectedAddress => addresses.firstWhere(
        (a) => a.id == selectedAddressId,
        orElse: () => addresses.isNotEmpty
            ? addresses.first
            : R7Seed.defaultAddresses.first,
      );

  int get unreadCount => user.notificationsEnabled
      ? notifications.where((n) => !n.read).length
      : 0;

  AuthState copyWith({
    ThemeMode? themeMode,
    bool? hasSeenOnboarding,
    UserProfile? user,
    List<DeliveryAddress>? addresses,
    String? selectedAddressId,
    List<AppNotification>? notifications,
    bool? initialized,
  }) =>
      AuthState(
        themeMode: themeMode ?? this.themeMode,
        hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
        user: user ?? this.user,
        addresses: addresses ?? this.addresses,
        selectedAddressId: selectedAddressId ?? this.selectedAddressId,
        notifications: notifications ?? this.notifications,
        initialized: initialized ?? this.initialized,
      );
}

const _defaultUser = UserProfile(
  isAuthenticated: false,
  isGuest: true,
  id: 'guest-user',
  name: 'ضيف R7',
  email: '',
  phone: '',
  loyaltyPoints: 180,
  dietaryPrefs: ['beef', 'spicy'],
  notificationsEnabled: true,
);

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._storage)
      : super(
          const AuthState(
            themeMode: ThemeMode.light,
            hasSeenOnboarding: false,
            user: _defaultUser,
            addresses: R7Seed.defaultAddresses,
            selectedAddressId: 'addr-home',
            notifications: R7Seed.defaultNotifications,
          ),
        ) {
    _hydrate();
  }

  final SecureStorageService _storage;

  Future<void> _hydrate() async {
    final map = await _storage.readJsonMap(_kSessionKey);
    if (map == null) {
      state = state.copyWith(initialized: true);
      return;
    }
    try {
      final rawTheme = map['themeMode'] as String?;
      final theme = rawTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
      final rawAddresses = (map['addresses'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DeliveryAddress.fromJson)
          .toList();
      final addresses =
          rawAddresses.isNotEmpty ? rawAddresses : R7Seed.defaultAddresses;
      final rawNotifs = (map['notifications'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList();
      state = state.copyWith(
        themeMode: theme,
        hasSeenOnboarding: map['hasSeenOnboarding'] as bool? ?? false,
        user: map['user'] is Map<String, dynamic>
            ? UserProfile.fromJson(map['user'] as Map<String, dynamic>)
            : _defaultUser,
        addresses: addresses,
        selectedAddressId:
            map['selectedAddressId'] as String? ?? addresses.first.id,
        notifications:
            rawNotifs.isNotEmpty ? rawNotifs : R7Seed.defaultNotifications,
        initialized: true,
      );
    } catch (_) {
      state = state.copyWith(initialized: true);
    }
  }

  Future<void> _persist() async {
    await _storage.writeJson(_kSessionKey, {
      'themeMode': state.themeMode == ThemeMode.dark ? 'dark' : 'light',
      'hasSeenOnboarding': state.hasSeenOnboarding,
      'user': state.user.toJson(),
      'addresses': state.addresses.map((e) => e.toJson()).toList(),
      'selectedAddressId': state.selectedAddressId,
      'notifications': state.notifications.map((e) => e.toJson()).toList(),
    });
  }

  void toggleTheme() {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
    _persist();
  }

  void continueAsGuest() {
    state = state.copyWith(
      hasSeenOnboarding: true,
      user: _defaultUser,
    );
    _persist();
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (cleanEmail.isEmpty || !emailRe.hasMatch(cleanEmail)) {
      return 'يرجى إدخال بريد إلكتروني صحيح.';
    }
    if (password.isEmpty) {
      return 'يرجى إدخال كلمة المرور.';
    }
    final list = await _storage.readJsonList(_kAccountsKey) ?? const [];
    final accounts =
        list.whereType<Map<String, dynamic>>().map(LocalAccount.fromJson).toList();
    final matched = accounts.where((a) => a.email.toLowerCase() == cleanEmail);
    if (matched.isNotEmpty && matched.first.password != password) {
      return 'كلمة المرور غير صحيحة لهذا الحساب.';
    }
    final account = matched.isNotEmpty ? matched.first : null;
    state = state.copyWith(
      hasSeenOnboarding: true,
      user: state.user.copyWith(
        isAuthenticated: true,
        isGuest: false,
        id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        name: account?.name ?? cleanEmail.split('@').first,
        email: cleanEmail,
        phone: account?.phone ?? '',
      ),
    );
    await _persist();
    return null;
  }

  Future<String?> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) async {
    final name = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();
    final digits = cleanPhone.replaceAll(RegExp(r'\D'), '');
    final emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (name.isEmpty) return 'يرجى إدخال الاسم الكامل.';
    if (cleanEmail.isEmpty || !emailRe.hasMatch(cleanEmail)) {
      return 'يرجى إدخال بريد إلكتروني صحيح.';
    }
    if (digits.length < 7) return 'يرجى إدخال رقم جوال صحيح.';
    if (password.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف أو أرقام على الأقل.';
    }
    if (password != confirmPassword) return 'كلمتا المرور غير متطابقتين.';
    if (!acceptedTerms) {
      return 'يرجى الموافقة على الشروط والأحكام لإتمام إنشاء الحساب.';
    }

    final formattedPhone =
        cleanPhone.startsWith('+') ? cleanPhone : '+970 $cleanPhone';
    final rawList = await _storage.readJsonList(_kAccountsKey) ?? const [];
    final accounts = rawList
        .whereType<Map<String, dynamic>>()
        .map(LocalAccount.fromJson)
        .where((a) => a.email.toLowerCase() != cleanEmail)
        .toList();
    accounts.add(
      LocalAccount(
        name: name,
        email: cleanEmail,
        phone: formattedPhone,
        password: password,
      ),
    );
    await _storage.writeJson(
      _kAccountsKey,
      accounts.map((a) => a.toJson()).toList(),
    );

    state = state.copyWith(
      hasSeenOnboarding: true,
      user: state.user.copyWith(
        isAuthenticated: true,
        isGuest: false,
        id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: cleanEmail,
        phone: formattedPhone,
      ),
    );
    await _persist();
    return null;
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    state = state.copyWith(
      user: state.user.copyWith(
        name: name.trim().isNotEmpty ? name.trim() : state.user.name,
        email: email.trim(),
        phone: phone.trim(),
        isAuthenticated: true,
        isGuest: false,
      ),
    );
    _persist();
  }

  void updateAvatar(String? url) {
    state = state.copyWith(
      user: state.user.copyWith(
        avatarUrl: url,
        clearAvatar: url == null || url.isEmpty,
      ),
    );
    _persist();
  }

  void updateDietaryPrefs(List<String> prefs) {
    state = state.copyWith(user: state.user.copyWith(dietaryPrefs: prefs));
    _persist();
  }

  void addLoyaltyPoints(int delta) {
    state = state.copyWith(
      user: state.user.copyWith(loyaltyPoints: state.user.loyaltyPoints + delta),
    );
    _persist();
  }

  void toggleNotificationsEnabled() {
    state = state.copyWith(
      user: state.user.copyWith(
        notificationsEnabled: !state.user.notificationsEnabled,
      ),
    );
    _persist();
  }

  void pushOrderNotification({
    required String titleAr,
    required String bodyAr,
    String? orderId,
  }) {
    if (!state.user.notificationsEnabled) return;
    final next = [
      AppNotification(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        titleAr: titleAr,
        bodyAr: bodyAr,
        createdAt: 'الآن',
        read: false,
        type: 'order',
        orderId: orderId,
      ),
      ...state.notifications,
    ];
    state = state.copyWith(notifications: next);
    _persist();
  }

  void markAllNotificationsRead() {
    state = state.copyWith(
      notifications: state.notifications.map((n) => n.copyWith(read: true)).toList(),
    );
    _persist();
  }

  void selectAddress(String id) {
    state = state.copyWith(selectedAddressId: id);
    _persist();
  }

  DeliveryAddress addAddress({
    required String labelAr,
    required String city,
    required String street,
    required String building,
    required String floor,
    String? notes,
    required double lat,
    required double lng,
  }) {
    final addr = DeliveryAddress(
      id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
      labelAr: labelAr.trim().isNotEmpty ? labelAr.trim() : 'موقع جديد',
      city: city.trim().isNotEmpty ? city.trim() : 'نابلس',
      street: street.trim(),
      building: building.trim().isNotEmpty ? building.trim() : 'مبنى 1',
      floor: floor.trim().isNotEmpty ? floor.trim() : 'الأرضي',
      notes: notes?.trim(),
      lat: lat,
      lng: lng,
    );
    state = state.copyWith(
      addresses: [addr, ...state.addresses],
      selectedAddressId: addr.id,
    );
    _persist();
    return addr;
  }

  bool deleteAddress(String id) {
    if (state.addresses.length <= 1) return false;
    final next = state.addresses.where((a) => a.id != id).toList();
    final nextSelected =
        state.selectedAddressId == id ? next.first.id : state.selectedAddressId;
    state = state.copyWith(addresses: next, selectedAddressId: nextSelected);
    _persist();
    return true;
  }

  void signOut() {
    state = state.copyWith(
      hasSeenOnboarding: false,
      user: _defaultUser,
    );
    _persist();
  }

  Future<void> deleteAccount() async {
    await _storage.delete(_kSessionKey);
    state = AuthState(
      themeMode: state.themeMode,
      hasSeenOnboarding: false,
      user: _defaultUser,
      addresses: R7Seed.defaultAddresses,
      selectedAddressId: R7Seed.defaultAddresses.first.id,
      notifications: const [],
      initialized: true,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(secureStorageProvider)),
);
