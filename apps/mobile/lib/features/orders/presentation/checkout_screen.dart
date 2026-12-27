import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/order_models.dart';
import '../providers/orders_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _showNewAddress = false;
  LatLng _pin = R7Config.nablusDefaultCustomerCoords;
  late final String _idempotencyKey;

  final _labelCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _idempotencyKey =
        ref.read(ordersProvider.notifier).generateIdempotencyKey();
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _streetCtrl.dispose();
    _buildingCtrl.dispose();
    _floorCtrl.dispose();
    super.dispose();
  }

  void _saveAddress() {
    if (_streetCtrl.text.trim().isEmpty) {
      showR7Toast(context, 'يرجى إدخال اسم الشارع والحي',
          tone: R7ToastTone.error);
      return;
    }
    ref.read(authProvider.notifier).addAddress(
          labelAr: _labelCtrl.text,
          city: R7Config.defaultCityAr,
          street: _streetCtrl.text,
          building: _buildingCtrl.text,
          floor: _floorCtrl.text,
          lat: _pin.latitude,
          lng: _pin.longitude,
        );
    setState(() => _showNewAddress = false);
    _labelCtrl.clear();
    _streetCtrl.clear();
    _buildingCtrl.clear();
    _floorCtrl.clear();
    showR7Toast(context, 'تم حفظ العنوان الجديد', tone: R7ToastTone.success);
  }

  Future<void> _confirmOrder() async {
    try {
      final order = await ref.read(ordersProvider.notifier).placeOrder(
            paymentMethod: _paymentMethod,
            idempotencyKey: _idempotencyKey,
          );
      if (!mounted) return;
      showR7Toast(
        context,
        'تم تأكيد الطلب ${order.orderNumber}!',
        tone: R7ToastTone.success,
      );
      context.go('/notifications');
    } catch (e) {
      if (!mounted) return;
      showR7Toast(context, e.toString(), tone: R7ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final auth = ref.watch(authProvider);
    final submitting = ref.watch(ordersProvider.select((s) => s.submitting));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border =
        (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    if (cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('إتمام الطلب')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('سلتك فارغة',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('أضف وجبتك من القائمة للمتابعة إلى صفحة الدفع.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: R7Colors.brandRed,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context.go('/'),
                  child: const Text('العودة للقائمة',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('إتمام الطلب'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Delivery Address Card + Interactive flutter_map picker
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            color: R7Colors.brandRed, size: 19),
                        SizedBox(width: 6),
                        Text('عنوان التوصيل',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _showNewAddress = !_showNewAddress),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('عنوان جديد',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...auth.addresses.map((addr) {
                  final selected = addr.id == auth.selectedAddress.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => ref
                          .read(authProvider.notifier)
                          .selectAddress(addr.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selected
                              ? R7Colors.brandRed.withValues(alpha: 0.06)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? R7Colors.brandRed : border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(addr.labelAr,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${addr.city} · ${addr.street} · ${addr.building}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: (isDark
                                              ? R7Colors.cream
                                              : R7Colors.night)
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_circle_rounded,
                                  color: R7Colors.brandRed, size: 19),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (_showNewAddress) ...[
                  const Divider(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 170,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: _pin,
                          initialZoom: 14.2,
                          onTap: (_, point) => setState(() => _pin = point),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.r7burger.mobile',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _pin,
                                width: 42,
                                height: 42,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: R7Colors.brandRed,
                                  size: 38,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'اضغط على خريطة نابلس لتثبيت موقعك الدقيق',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _labelCtrl,
                          decoration: const InputDecoration(
                              hintText: 'التسمية (المنزل)', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _streetCtrl,
                          decoration: const InputDecoration(
                              hintText: 'الشارع والحي', isDense: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _buildingCtrl,
                          decoration: const InputDecoration(
                              hintText: 'البناية', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _floorCtrl,
                          decoration: const InputDecoration(
                              hintText: 'الطابق / الشقة', isDense: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? R7Colors.cream : R7Colors.night,
                      foregroundColor: isDark ? R7Colors.night : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saveAddress,
                    child: const Text('حفظ العنوان',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Payment method selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('طريقة الدفع',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                ...PaymentMethod.values.map((method) {
                  final active = _paymentMethod == method;
                  final icon = switch (method) {
                    PaymentMethod.cash => Icons.payments_outlined,
                    PaymentMethod.card => Icons.credit_card_rounded,
                    PaymentMethod.wallet =>
                      Icons.account_balance_wallet_outlined,
                  };
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _paymentMethod = method),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: active
                              ? R7Colors.brandRed.withValues(alpha: 0.06)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: active ? R7Colors.brandRed : border),
                        ),
                        child: Row(
                          children: [
                            Icon(icon,
                                color: active ? R7Colors.brandRed : null),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method.titleAr,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800)),
                                  Text(
                                    method.descAr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: (isDark
                                              ? R7Colors.cream
                                              : R7Colors.night)
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (active)
                              const Icon(Icons.check_circle_rounded,
                                  color: R7Colors.brandRed, size: 19),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Summary & Idempotent Submit
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ملخص الطلب',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...cart.items.map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.quantity}× ${line.menuItem.nameAr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          '₪${line.lineTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 18, color: border),
                _RowLine(
                    'المجموع الفرعي', '₪${cart.subtotal.toStringAsFixed(0)}'),
                if (cart.appliedCoupon != null && cart.discount > 0)
                  _RowLine(
                    'كوبون ${cart.appliedCoupon!.code}',
                    '-₪${cart.discount.toStringAsFixed(0)}',
                    color: R7Colors.addToCartGreen,
                  ),
                _RowLine(
                  'رسوم التوصيل',
                  cart.deliveryFee == 0
                      ? 'مجاني'
                      : '₪${cart.deliveryFee.toStringAsFixed(0)}',
                ),
                Divider(height: 18, color: border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الإجمالي',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(
                      '₪${cart.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: R7Colors.brandRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: submitting ? null : _confirmOrder,
                    child: submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'تأكيد الطلب · ₪${cart.total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.verified_user_rounded,
                        size: 14, color: R7Colors.addToCartGreen),
                    SizedBox(width: 5),
                    Text('معاملة محمية بمفتاح منع التكرار',
                        style: TextStyle(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 13,
                color: color ??
                    Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
              )),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
