import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../../orders/models/order_models.dart';
import '../../orders/providers/orders_provider.dart';
import '../providers/tracking_provider.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);
    final order = ordersState.findById(orderId) ?? ordersState.activeOrder;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تتبع الطلب')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('لا يوجد طلب للتتبع حالياً',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: R7Colors.brandRed),
                onPressed: () => context.go('/'),
                child: const Text('تصفح القائمة'),
              ),
            ],
          ),
        ),
      );
    }

    final tracking = ref.watch(trackingProvider(order.id));
    final branchPt = R7Config.nablusBranchCoords;
    final customerPt = LatLng(order.address.lat, order.address.lng);
    final driverPt = tracking.driverLocation != null
        ? LatLng(tracking.driverLocation!.lat, tracking.driverLocation!.lng)
        : LatLng(
            branchPt.latitude +
                (customerPt.latitude - branchPt.latitude) * tracking.progress,
            branchPt.longitude +
                (customerPt.longitude - branchPt.longitude) * tracking.progress,
          );

    final nextStep = switch (order.status) {
      OrderStatus.confirmed => (OrderStatus.preparing, 'تحديث: بدأ التحضير'),
      OrderStatus.preparing => (
          OrderStatus.outForDelivery,
          'تحديث: خرج مع المندوب'
        ),
      OrderStatus.outForDelivery => (
          OrderStatus.delivered,
          'تحديث: تم التسليم'
        ),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'تتبع الطلب ${order.orderNumber}',
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        ),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Action chips row (Support Chat + Cancel)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: R7Colors.brandRed,
                    side: BorderSide(color: border),
                    backgroundColor: surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onPressed: () => _openSupportChatSheet(context, order.id),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                  label: const Text('دعم الطلب',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ),
              if (order.canCancel) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: R7Colors.brandRed,
                      side: BorderSide(
                          color: R7Colors.brandRed.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    onPressed: () => _openCancelSheet(context, ref, order),
                    icon: const Icon(Icons.cancel_outlined, size: 17),
                    label: const Text('إلغاء الطلب',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Live flutter_map tracking card
          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SizedBox(
                  height: 230,
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(
                            (branchPt.latitude + customerPt.latitude) / 2,
                            (branchPt.longitude + customerPt.longitude) / 2,
                          ),
                          initialZoom: 14.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.r7burger.mobile',
                          ),
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: [branchPt, customerPt],
                                color: R7Colors.brandRed.withValues(alpha: 0.35),
                                strokeWidth: 4,
                              ),
                              Polyline(
                                points: [branchPt, driverPt],
                                color: R7Colors.brandRed,
                                strokeWidth: 5,
                              ),
                            ],
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: branchPt,
                                width: 34,
                                height: 34,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: R7Colors.night,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: R7Colors.cream, width: 2.5),
                                  ),
                                  child: const Icon(Icons.storefront_rounded,
                                      size: 17, color: R7Colors.cream),
                                ),
                              ),
                              Marker(
                                point: customerPt,
                                width: 34,
                                height: 34,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: R7Colors.addToCartGreen,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2.5),
                                  ),
                                  child: const Icon(Icons.home_rounded,
                                      size: 17, color: Colors.white),
                                ),
                              ),
                              Marker(
                                point: driverPt,
                                width: 38,
                                height: 38,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: R7Colors.brandRed,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: R7Colors.brandRed
                                            .withValues(alpha: 0.4),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.delivery_dining_rounded,
                                    size: 19,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: (isDark ? R7Colors.night : Colors.white)
                                .withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: border),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.storefront_rounded,
                                  size: 15, color: R7Colors.brandRed),
                              SizedBox(width: 5),
                              Text(
                                R7Config.branchLabelAr,
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: R7Colors.night,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.delivery_dining_rounded,
                                  size: 15, color: R7Colors.successNeon),
                              const SizedBox(width: 5),
                              Text(
                                order.status == OrderStatus.delivered
                                    ? 'تم التوصيل'
                                    : order.status == OrderStatus.cancelled
                                        ? 'تم الإلغاء'
                                        : 'الوصول خلال ${tracking.driverLocation?.etaMinutes ?? order.etaMinutes} دقيقة',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Driver row + simulate next status
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              order.driverName.isNotEmpty
                                  ? order.driverName.characters.first
                                  : 'م',
                              style: const TextStyle(
                                color: R7Colors.brandRed,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('المندوب: ${order.driverName}',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800)),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    order.driverPhone,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: (isDark
                                              ? R7Colors.cream
                                              : R7Colors.night)
                                          .withValues(alpha: 0.6),
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: R7Colors.addToCartGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => showR7Toast(
                              context,
                              'اتصال بالمندوب: ${order.driverPhone}',
                              tone: R7ToastTone.info,
                            ),
                            icon: const Icon(Icons.phone_rounded, size: 18),
                          ),
                        ],
                      ),
                      if (nextStep != null && order.status != OrderStatus.cancelled) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  isDark ? R7Colors.cream : R7Colors.night,
                              foregroundColor:
                                  isDark ? R7Colors.night : Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11)),
                            ),
                            onPressed: () {
                              ref
                                  .read(ordersProvider.notifier)
                                  .advanceOrderStatus(order.id, nextStep.$1);
                              ref
                                  .read(trackingProvider(order.id).notifier)
                                  .syncForStatus(nextStep.$1);
                            },
                            child: Text(nextStep.$2,
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Timeline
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
                const Text('مراحل الطلب',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                if (order.status == OrderStatus.cancelled)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: R7Colors.brandRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cancel_rounded,
                            color: R7Colors.brandRed),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('تم إلغاء هذا الطلب',
                                  style: TextStyle(
                                      color: R7Colors.brandRed,
                                      fontWeight: FontWeight.w800)),
                              Text(
                                'السبب: ${order.cancelReason ?? "طلب العميل"}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(order.timeline.length, (i) {
                    final step = order.timeline[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: step.completed
                                  ? R7Colors.addToCartGreen
                                  : (isDark ? Colors.white : R7Colors.night)
                                      .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: step.completed
                                ? const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 16)
                                : Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800),
                                  ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step.titleAr,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: step.completed
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: step.completed
                                    ? null
                                    : (isDark ? R7Colors.cream : R7Colors.night)
                                        .withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                          Text(
                            step.timestamp,
                            style: TextStyle(
                              fontSize: 11,
                              color: (isDark ? R7Colors.cream : R7Colors.night)
                                  .withValues(alpha: 0.55),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                if (order.status == OrderStatus.delivered) ...[
                  Divider(height: 20, color: border),
                  Row(
                    children: [
                      Expanded(
                        child: order.review == null
                            ? FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: R7Colors.ratingGold,
                                  foregroundColor: R7Colors.night,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    _openRatingSheet(context, ref, order),
                                icon: const Icon(Icons.star_rounded, size: 18),
                                label: const Text('قيّم تجربتك (+25 نقطة)',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800)),
                              )
                            : Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: R7Colors.ratingGold
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'تم التقييم (${order.review!.foodRating}/5)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          ref.read(ordersProvider.notifier).reorder(order);
                          showR7Toast(
                            context,
                            'تمت إعادة إضافة الأصناف للسلة',
                            tone: R7ToastTone.success,
                          );
                          showCartSheet(context);
                        },
                        child: const Text('إعادة الطلب',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Receipt summary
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
                const Text('تفاصيل الفاتورة',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...order.items.map(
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
                Divider(height: 16, color: border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الإجمالي',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w900)),
                    Text(
                      '₪${order.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSupportChatSheet(BuildContext context, String orderId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderSupportChatSheet(orderId: orderId),
    );
  }

  Future<void> _openCancelSheet(
    BuildContext context,
    WidgetRef ref,
    OrderModel order,
  ) {
    var selectedReason = R7Seed.cancelReasons.first;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('إلغاء الطلب ${order.orderNumber}',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(
                    'يمكنك الإلغاء قبل خروج الطلب مع المندوب. اختر سبب الإلغاء:',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  ...R7Seed.cancelReasons.map((reason) {
                    final active = selectedReason == reason;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => setState(() => selectedReason = reason),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: active
                                ? R7Colors.brandRed.withValues(alpha: 0.08)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? R7Colors.brandRed
                                  : Theme.of(ctx).dividerColor,
                            ),
                          ),
                          child: Text(
                            reason,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: active
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: R7Colors.brandRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            try {
                              await ref
                                  .read(ordersProvider.notifier)
                                  .cancelOrder(order.id, selectedReason);
                              if (!ctx.mounted) return;
                              Navigator.of(ctx).pop();
                              showR7Toast(context, 'تم إلغاء الطلب بنجاح');
                            } catch (e) {
                              if (!ctx.mounted) return;
                              showR7Toast(ctx, e.toString(),
                                  tone: R7ToastTone.error);
                            }
                          },
                          child: const Text('تأكيد الإلغاء',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('تراجع'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openRatingSheet(
    BuildContext context,
    WidgetRef ref,
    OrderModel order,
  ) {
    var food = 5;
    var delivery = 5;
    var packaging = 5;
    var driver = 5;
    final commentCtrl = TextEditingController();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('قيّم تجربتك مع R7 Burger',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                _StarRow('جودة وطعم الطعام', food, (v) => setState(() => food = v)),
                _StarRow('سرعة التوصيل', delivery, (v) => setState(() => delivery = v)),
                _StarRow('التغليف وحرارة الوجبة', packaging, (v) => setState(() => packaging = v)),
                _StarRow('تعامل المندوب', driver, (v) => setState(() => driver = v)),
                const SizedBox(height: 10),
                TextField(
                  controller: commentCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'اكتب رأيك أو ملاحظتك للمطبخ...',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.addToCartGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          try {
                            await ref.read(ordersProvider.notifier).submitReview(
                                orderId: order.id,
                                foodRating: food,
                                deliveryRating: delivery,
                                packagingRating: packaging,
                                driverRating: driver,
                                comment: commentCtrl.text,
                              );
                            if (!context.mounted) return;
                            Navigator.of(ctx).pop();
                            showR7Toast(context, 'شكراً لتقييمك! تمت إضافة 25 نقطة ولاء.', tone: R7ToastTone.success);
                          } catch (_) {
                            if (context.mounted) showR7Toast(context, 'تعذر حفظ التقييم. حاول مرة أخرى.', tone: R7ToastTone.error);
                          }
                        },
                        child: const Text('إرسال التقييم',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('لاحقاً'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow(this.label, this.value, this.onChange);
  final String label;
  final int value;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Row(
          children: List.generate(5, (i) {
            final star = i + 1;
            return IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => onChange(star),
              icon: Icon(
                star <= value ? Icons.star_rounded : Icons.star_border_rounded,
                color: R7Colors.ratingGold,
                size: 26,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _OrderSupportChatSheet extends ConsumerStatefulWidget {
  const _OrderSupportChatSheet({required this.orderId});
  final String orderId;

  @override
  ConsumerState<_OrderSupportChatSheet> createState() =>
      _OrderSupportChatSheetState();
}

class _OrderSupportChatSheetState
    extends ConsumerState<_OrderSupportChatSheet> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  static const _quickInquiries = [
    'متى يصل طلبي؟',
    'أريد إضافة ملاحظة للمطبخ',
    'بدي أتواصل مع المندوب',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(OrderModel order, [String? preset]) {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _ctrl.clear();
    ref.read(ordersProvider.notifier).sendSupportMessage(order, text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);
    final order =
        ordersState.findById(widget.orderId) ?? ordersState.activeOrder;
    if (order == null) return const SizedBox.shrink();

    final messages = ordersState.messagesForOrder(order.id, order.orderNumber);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF141414) : R7Colors.cream;
    final surface = isDark ? const Color(0xFF1E1E1E) : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.08);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.78,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Brand red store chat header
            Container(
              color: R7Colors.brandRed,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: R7Colors.pureWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.storefront_rounded,
                        color: R7Colors.brandRed, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'دعم الطلب ${order.orderNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'محادثة مباشرة مع فرع R7 نابلس',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    color: Colors.white,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            // Messages
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(14),
                itemCount: messages.length,
                itemBuilder: (_, idx) {
                  final m = messages[idx];
                  return Align(
                    alignment: m.fromUser
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: m.fromUser ? R7Colors.brandRed : surface,
                        borderRadius: BorderRadius.circular(16),
                        border: m.fromUser ? null : Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.text,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: m.fromUser ? Colors.white : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            m.timestamp,
                            style: TextStyle(
                              fontSize: 9,
                              color: m.fromUser
                                  ? Colors.white70
                                  : (isDark ? R7Colors.cream : R7Colors.night)
                                      .withValues(alpha: 0.5),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quick inquiry chips
            Container(
              height: 42,
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: border)),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: _quickInquiries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final q = _quickInquiries[idx];
                  return InkWell(
                    onTap: () => _send(order, q),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Text(q,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  );
                },
              ),
            ),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161616) : R7Colors.pureWhite,
                border: Border(top: BorderSide(color: border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(order),
                        decoration: const InputDecoration(
                          hintText: 'اكتب استفسارك للمحل عن وضع الطلب...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: R7Colors.brandRed,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(44, 44),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _send(order),
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
