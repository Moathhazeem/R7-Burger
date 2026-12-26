import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../auth/models/user_models.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../menu/providers/menu_provider.dart';
import '../../orders/providers/orders_provider.dart';

class _PrefOption {
  const _PrefOption(this.id, this.label, this.icon);
  final String id;
  final String label;
  final IconData icon;
}

const _prefOptions = [
  _PrefOption('beef', 'لحم أنجوس', Icons.lunch_dining_rounded),
  _PrefOption('crispy', 'دجاج مقرمش', Icons.local_fire_department_rounded),
  _PrefOption('spicy', 'نكهات حارة', Icons.whatshot_rounded),
  _PrefOption('truffle', 'برجر ترافل فاخر', Icons.auto_awesome_rounded),
  _PrefOption('value', 'وجبات توفير', Icons.savings_rounded),
];

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF141414) : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.08);
    final muted = (isDark ? R7Colors.cream : R7Colors.night).withValues(alpha: 0.62);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // User profile header card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showAvatarSheet(context, ref, user.avatarUrl),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: R7Colors.brandRed.withValues(alpha: 0.12),
                            border: Border.all(
                              color: R7Colors.brandRed.withValues(alpha: 0.35),
                              width: 2,
                            ),
                          ),
                          child: ClipOval(
                            child: user.avatarUrl != null &&
                                    user.avatarUrl!.trim().isNotEmpty
                                ? R7FoodImage(
                                    imageUrl: user.avatarUrl!,
                                    width: 68,
                                    height: 68,
                                    borderRadius: BorderRadius.circular(34),
                                  )
                                : Center(
                                    child: Text(
                                      _initials(user.name),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: R7Colors.brandRed,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: -2,
                          left: -2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed,
                              shape: BoxShape.circle,
                              border: Border.all(color: cardBg, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (user.isGuest) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: R7Colors.ratingGold.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'ضيف',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF9A6B00),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          user.email.isNotEmpty ? user.email : 'لم يتم إضافة بريد إلكتروني',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.phone.isNotEmpty ? user.phone : 'لم يتم إضافة رقم جوال',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Loyalty points strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [R7Colors.brandRed, R7Colors.coral],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: R7Colors.ratingGold,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'نقاط ولاء R7',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'استبدل نقاطك بخصومات على وجباتك القادمة',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${user.loyaltyPoints} نقطة',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showEditProfileSheet(context, ref, user),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('تعديل الاسم والإيميل ورقم الجوال'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? R7Colors.coral : R7Colors.brandRed,
                    side: BorderSide(
                      color: (isDark ? R7Colors.coral : R7Colors.brandRed)
                          .withValues(alpha: 0.35),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Saved Delivery Locations
        Row(
          children: [
            const Expanded(
              child: Text(
                'عناوين التوصيل المحفوظة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddAddressSheet(context, ref),
              icon: const Icon(Icons.add_location_alt_rounded, size: 18),
              label: const Text('إضافة موقع'),
              style: TextButton.styleFrom(
                foregroundColor: R7Colors.brandRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...auth.addresses.map((addr) {
          final selected = addr.id == auth.selectedAddress.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? R7Colors.brandRed : border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                ref.read(authProvider.notifier).selectAddress(addr.id);
                showR7Toast(context, 'تم تحديد "${addr.labelAr}" للتوصيل');
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: (selected ? R7Colors.brandRed : R7Colors.coral)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        selected
                            ? Icons.location_on_rounded
                            : Icons.location_on_outlined,
                        color: selected ? R7Colors.brandRed : muted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  addr.labelAr,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (selected) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: R7Colors.brandRed.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'الافتراضي',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: R7Colors.brandRed,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${addr.city} · ${addr.street} · ${addr.building} (${addr.floor})',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final ok = ref
                            .read(authProvider.notifier)
                            .deleteAddress(addr.id);
                        if (!ok) {
                          showR7Toast(
                            context,
                            'يجب الاحتفاظ بعنوان توصيل واحد على الأقل',
                            tone: R7ToastTone.error,
                          );
                        } else {
                          showR7Toast(context, 'تم حذف العنوان');
                        }
                      },
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: auth.addresses.length > 1
                            ? R7Colors.brandRed
                            : muted.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        // AI Taste Preferences
        const Text(
          'تفضيلات الذوق للمساعد الذكي',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'يستخدمها مساعد R7 الذكي لاقتراح الوجبات الأقرب لذوقك',
          style: TextStyle(fontSize: 12, color: muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _prefOptions.map((opt) {
            final active = user.dietaryPrefs.contains(opt.id);
            return FilterChip(
              selected: active,
              onSelected: (checked) {
                final next = [...user.dietaryPrefs];
                if (checked) {
                  if (!next.contains(opt.id)) next.add(opt.id);
                } else {
                  next.remove(opt.id);
                }
                ref.read(authProvider.notifier).updateDietaryPrefs(next);
              },
              avatar: Icon(
                opt.icon,
                size: 16,
                color: active ? Colors.white : R7Colors.brandRed,
              ),
              label: Text(
                opt.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : null,
                ),
              ),
              selectedColor: R7Colors.brandRed,
              backgroundColor: cardBg,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: active ? R7Colors.brandRed : border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        // Settings Card
        const Text(
          'الإعدادات والحساب',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              SwitchListTile(
                value: user.notificationsEnabled,
                activeThumbColor: R7Colors.brandRed,
                onChanged: (_) {
                  ref.read(authProvider.notifier).toggleNotificationsEnabled();
                  showR7Toast(
                    context,
                    user.notificationsEnabled
                        ? 'تم إيقاف الإشعارات'
                        : 'تم تفعيل الإشعارات',
                  );
                },
                secondary: _SettingsIcon(
                  icon: user.notificationsEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_rounded,
                  color: R7Colors.brandRed,
                ),
                title: const Text(
                  'تفعيل الإشعارات',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'تحديثات حالة الطلب والعروض الحصرية',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ),
              Divider(height: 1, color: border),
              SwitchListTile(
                value: isDark,
                activeThumbColor: R7Colors.coral,
                onChanged: (_) => ref.read(authProvider.notifier).toggleTheme(),
                secondary: _SettingsIcon(
                  icon: isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: isDark ? R7Colors.ratingGold : R7Colors.night,
                ),
                title: const Text(
                  'المظهر الداكن',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  isDark ? 'الوضع الليلي مفعّل' : 'الوضع النهاري مفعّل',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ),
              Divider(height: 1, color: border),
              ListTile(
                leading: const _SettingsIcon(
                  icon: Icons.confirmation_number_rounded,
                  color: R7Colors.addToCartGreen,
                ),
                title: const Text(
                  'الكوبونات والعروض',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => context.push('/coupons'),
              ),
              Divider(height: 1, color: border),
              ListTile(
                leading: const _SettingsIcon(
                  icon: Icons.favorite_rounded,
                  color: R7Colors.coral,
                ),
                title: const Text(
                  'وجباتي المفضلة',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => context.go('/favorites'),
              ),
              Divider(height: 1, color: border),
              ListTile(
                leading: const _SettingsIcon(
                  icon: Icons.notifications_none_rounded,
                  color: R7Colors.ratingGold,
                ),
                title: const Text(
                  'مركز الإشعارات',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => context.push('/notifications'),
              ),
              Divider(height: 1, color: border),
              ListTile(
                leading: const _SettingsIcon(
                  icon: Icons.logout_rounded,
                  color: R7Colors.night,
                ),
                title: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  ref.read(authProvider.notifier).signOut();
                  context.go('/onboarding');
                },
              ),
              Divider(height: 1, color: border),
              ListTile(
                leading: const _SettingsIcon(
                  icon: Icons.delete_forever_rounded,
                  color: R7Colors.brandRed,
                ),
                title: const Text(
                  'حذف الحساب',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: R7Colors.brandRed,
                  ),
                ),
                subtitle: Text(
                  'سيتم مسح بيانات الحساب والسلة وسجل الطلبات المحلية',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
                onTap: () => _showDeleteAccountSheet(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'R7';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.characters.take(2).toString();
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }

  Future<void> _showAvatarSheet(
    BuildContext context,
    WidgetRef ref,
    String? currentUrl,
  ) async {
    final controller = TextEditingController(text: currentUrl ?? '');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          6,
          18,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'صورة الحساب الشخصي',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'أدخل رابط صورة مباشر أو اختر شعار R7 كصورة للحساب',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'رابط الصورة (URL)',
                hintText: 'https://...',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref
                          .read(authProvider.notifier)
                          .updateAvatar(R7Config.brandLogoPath);
                      Navigator.pop(ctx);
                      showR7Toast(context, 'تم تعيين شعار R7 كصورة للحساب');
                    },
                    child: const Text('استخدام شعار R7'),
                  ),
                ),
                const SizedBox(width: 8),
                if (currentUrl != null && currentUrl.isNotEmpty)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(authProvider.notifier).updateAvatar(null);
                        Navigator.pop(ctx);
                        showR7Toast(context, 'تمت إزالة الصورة');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: R7Colors.brandRed,
                      ),
                      child: const Text('إزالة الصورة'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () {
                final val = controller.text.trim();
                if (val.isEmpty) {
                  showR7Toast(
                    ctx,
                    'أدخل رابط صورة صحيح',
                    tone: R7ToastTone.error,
                  );
                  return;
                }
                ref.read(authProvider.notifier).updateAvatar(val);
                Navigator.pop(ctx);
                showR7Toast(context, 'تم تحديث صورة الحساب');
              },
              child: const Text('حفظ الصورة'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) async {
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.phone);
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            6,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تعديل بيانات الحساب',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  textDirection: TextDirection.ltr,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  textDirection: TextDirection.ltr,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الجوال',
                    hintText: '+970 59...',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      color: R7Colors.brandRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final email = emailCtrl.text.trim();
                    final phone = phoneCtrl.text.trim();
                    if (name.isEmpty) {
                      setState(() => errorText = 'يرجى إدخال الاسم الكامل.');
                      return;
                    }
                    final emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                    if (email.isNotEmpty && !emailRe.hasMatch(email)) {
                      setState(
                        () => errorText = 'يرجى إدخال بريد إلكتروني صحيح.',
                      );
                      return;
                    }
                    ref.read(authProvider.notifier).updateProfile(
                          name: name,
                          email: email,
                          phone: phone,
                        );
                    Navigator.pop(ctx);
                    showR7Toast(context, 'تم تحديث بيانات حسابك بنجاح');
                  },
                  child: const Text('حفظ التعديلات'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _showAddAddressSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddAddressSheet(),
    );
  }

  Future<void> _showDeleteAccountSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: R7Colors.brandRed,
              size: 42,
            ),
            const SizedBox(height: 8),
            const Text(
              'تأكيد حذف الحساب',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'هل أنت متأكد من حذف حسابك؟ سيتم مسح بياناتك الشخصية، السلة، المفضلة وسجل الطلبات المحلية نهائياً.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await ref.read(authProvider.notifier).deleteAccount();
                ref.read(ordersProvider.notifier).clearAllOrders();
                ref.read(menuProvider.notifier).clearFavorites();
                ref.read(cartProvider.notifier).clear();
                if (context.mounted) {
                  showR7Toast(context, 'تم حذف الحساب ومسح البيانات المحلية');
                  context.go('/onboarding');
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: R7Colors.brandRed,
              ),
              child: const Text('نعم، احذف الحساب'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: color),
    );
  }
}

class _AddAddressSheet extends ConsumerStatefulWidget {
  const _AddAddressSheet();

  @override
  ConsumerState<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<_AddAddressSheet> {
  final _labelCtrl = TextEditingController(text: 'المنزل');
  final _cityCtrl = TextEditingController(text: R7Config.defaultCityAr);
  final _streetCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  LatLng _pin = R7Config.nablusDefaultCustomerCoords;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _cityCtrl.dispose();
    _streetCtrl.dispose();
    _buildingCtrl.dispose();
    _floorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.55,
      builder: (ctx, scrollController) => ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          18,
          4,
          18,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        children: [
          const Text(
            'إضافة موقع توصيل جديد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'اضغط على الخريطة لتحديد الموقع بدقة في نابلس',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 210,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: _pin,
                  initialZoom: 14,
                  onTap: (_, latLng) => setState(() => _pin = latLng),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'ps.r7burger.mobile',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: R7Config.nablusBranchCoords,
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: R7Colors.night,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.restaurant_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      Marker(
                        point: _pin,
                        width: 44,
                        height: 44,
                        child: const Icon(
                          Icons.location_pin,
                          color: R7Colors.brandRed,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'الإحداثيات: ${_pin.latitude.toStringAsFixed(5)}, ${_pin.longitude.toStringAsFixed(5)}',
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _labelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الموقع',
                    hintText: 'المنزل / العمل',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'المدينة',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _streetCtrl,
            decoration: const InputDecoration(
              labelText: 'الشارع / المنطقة',
              hintText: 'مثال: رفيديا - قرب المستشفى',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _buildingCtrl,
                  decoration: const InputDecoration(
                    labelText: 'المبنى / العمارة',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _floorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الطابق / الشقة',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              labelText: 'ملاحظات للمندوب (اختياري)',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).addAddress(
                    labelAr: _labelCtrl.text,
                    city: _cityCtrl.text,
                    street: _streetCtrl.text.trim().isNotEmpty
                        ? _streetCtrl.text.trim()
                        : 'وسط نابلس',
                    building: _buildingCtrl.text,
                    floor: _floorCtrl.text,
                    notes: _notesCtrl.text,
                    lat: _pin.latitude,
                    lng: _pin.longitude,
                  );
              Navigator.pop(context);
              showR7Toast(context, 'تم حفظ موقع التوصيل الجديد');
            },
            icon: const Icon(Icons.check_rounded),
            label: const Text('حفظ الموقع وتحديده'),
          ),
        ],
      ),
    );
  }
}
