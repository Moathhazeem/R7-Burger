import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/cart/presentation/cart_sheet.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../constants/r7_config.dart';
import '../theme/r7_theme.dart';
import 'r7_food_image.dart';

class R7MobileShell extends ConsumerWidget {
  const R7MobileShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final cartCount = ref.watch(cartProvider.select((c) => c.itemCount));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF111111) : R7Colors.pureWhite;
    final border =
        (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.08);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(62),
        child: Container(
          color: isDark
              ? R7Colors.night.withValues(alpha: 0.96)
              : R7Colors.cream.withValues(alpha: 0.96),
          child: SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  // Logo button -> HOME
                  GestureDetector(
                    onTap: () => context.go('/'),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: R7Colors.brandRed.withValues(alpha: 0.2),
                        ),
                      ),
                      child: R7FoodImage(
                        imageUrl: R7Config.brandLogoPath,
                        isLogo: true,
                        width: 40,
                        height: 40,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Delivery address -> PROFILE
                  Expanded(
                    child: GestureDetector(
                      onTap: () => context.go('/profile'),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  size: 13, color: R7Colors.brandRed),
                              const SizedBox(width: 2),
                              Text(
                                'التوصيل إلى',
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      (isDark ? R7Colors.cream : R7Colors.night)
                                          .withValues(alpha: 0.6),
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down_rounded,
                                  size: 14),
                            ],
                          ),
                          Text(
                            auth.selectedAddress.labelAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Product search
                  _IconBtn(
                    icon: Icons.search_rounded,
                    iconColor: location.startsWith('/search')
                        ? const Color(0xFFEF4444)
                        : null,
                    onTap: () => context.push('/search'),
                  ),
                  const SizedBox(width: 6),
                  // Notifications
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _IconBtn(
                        icon: Icons.notifications_none_rounded,
                        onTap: () => context.push('/notifications'),
                      ),
                      if (auth.unreadCount > 0)
                        Positioned(
                          top: -3,
                          left: -3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            height: 16,
                            constraints: const BoxConstraints(minWidth: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${auth.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  // Cart button
                  GestureDetector(
                    onTap: () => showCartSheet(context),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: R7Colors.brandRed,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              color: Colors.white, size: 17),
                          if (cartCount > 0) ...[
                            const SizedBox(width: 4),
                            Text(
                              '$cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: barBg,
          border: Border(top: BorderSide(color: border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: [
                _NavTab(
                  label: 'الرئيسية',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  active: location == '/',
                  onTap: () => context.go('/'),
                ),
                _NavTab(
                  label: 'التصنيفات',
                  icon: Icons.lunch_dining_outlined,
                  activeIcon: Icons.lunch_dining_rounded,
                  active: location.startsWith('/categories'),
                  onTap: () => context.go('/categories'),
                ),
                // Center raised Red (#D62828) & White AI Assistant tab
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/assistant'),
                    behavior: HitTestBehavior.opaque,
                    child: Transform.translate(
                      offset: const Offset(0, -10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      R7Colors.brandRed.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: R7Colors.pureWhite,
                              size: 21,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'المساعد',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: R7Colors.brandRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _NavTab(
                  label: 'المفضلة',
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  active: location.startsWith('/favorites'),
                  onTap: () => context.go('/favorites'),
                ),
                _NavTab(
                  label: 'حسابي',
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  active: location.startsWith('/profile') ||
                      location.startsWith('/coupons') ||
                      location.startsWith('/notifications'),
                  onTap: () => context.go('/profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap, this.iconColor});
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : R7Colors.pureWhite,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: (isDark ? Colors.white : R7Colors.night)
                .withValues(alpha: 0.09),
          ),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = active
        ? const Color(0xFFEF4444)
        : (isDark ? R7Colors.cream : R7Colors.night).withValues(alpha: 0.55);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
