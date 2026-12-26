import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/menu_models.dart';
import '../data/menu_repository.dart';
import '../providers/menu_provider.dart';

Future<void> showMealBuilderSheet(BuildContext context, MenuItem item) async {
  await context.push<void>('/product/${Uri.encodeComponent(item.slug)}');
}

class ProductRouteScreen extends ConsumerWidget {
  const ProductRouteScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(menuProvider).items.where((m) => m.slug == slug).toList();
    final item = matches.isEmpty ? null : matches.first;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: const Center(child: Text('الوجبة غير متاحة حالياً')),
      );
    }
    return MealBuilderSheet(item: item);
  }
}

class MealBuilderSheet extends ConsumerStatefulWidget {
  const MealBuilderSheet({super.key, required this.item});
  final MenuItem item;

  @override
  ConsumerState<MealBuilderSheet> createState() => _MealBuilderSheetState();
}

class _MealBuilderSheetState extends ConsumerState<MealBuilderSheet> {
  int _quantity = 1;
  SpiceLevel _spiceLevel = SpiceLevel.mild;
  final List<ModifierOption> _selectedMods = [];
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _toggleMod(ModifierOption mod) {
    setState(() {
      final exists = _selectedMods.any((m) => m.id == mod.id);
      if (exists) {
        _selectedMods.removeWhere((m) => m.id == mod.id);
      } else {
        _selectedMods.add(mod);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF121212) : R7Colors.cream;
    final cardBg = isDark ? const Color(0xFF1A1A1A) : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.1);

    final addons = widget.item.modifiers
        .where((m) => m.group == 'addon' || m.group == 'sauce' || m.group == 'size')
        .toList();
    final exclusions =
        widget.item.modifiers.where((m) => m.group == 'exclusion').toList();

    final allItems = ref.watch(menuProvider).items;
    final upsells = widget.item.comboUpsellIds
        .map((id) => allItems.where((m) => m.id == id))
        .where((hit) => hit.isNotEmpty)
        .map((hit) => hit.first)
        .toList();

    final modsTotal = _selectedMods.fold<double>(0, (s, m) => s + m.price);
    final finalTotal = (widget.item.price + modsTotal) * _quantity;

    return Scaffold(
      backgroundColor: bg,
      body: Column(
        children: [
          // Full-page product header
          SizedBox(
            height: 195,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                R7FoodImage(imageUrl: widget.item.imageUrl),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xD80D0D0D), Colors.transparent, Color(0x55000000)],
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.6),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  right: 16,
                  left: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.nameAr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₪${widget.item.price.toStringAsFixed(0)} · ${widget.item.calories} سعرة · ${widget.item.prepMinutes} دقيقة',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Scrollable customization body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.item.descriptionAr,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: (isDark ? R7Colors.cream : R7Colors.night)
                        .withValues(alpha: 0.78),
                  ),
                ),
                if (widget.item.allergens.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'مسببات الحساسية: ${widget.item.allergens.join(' · ')}',
                    style: TextStyle(
                      fontSize: 11,
                      color: (isDark ? R7Colors.cream : R7Colors.night)
                          .withValues(alpha: 0.55),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Text('اقتراحات تناسب ذوقك', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                FutureBuilder<List<RecommendationItem>>(
                  future: ref.read(menuRepositoryProvider).fetchProductRecommendations(
                    current: widget.item,
                    catalog: allItems,
                    categoryHistory: ref.read(cartProvider).items.map((line) => line.menuItem.categoryId).toList(),
                    pastItemSlugs: ref.read(cartProvider).items.map((line) => line.menuItem.slug).toList(),
                    cartItemSlugs: ref.read(cartProvider).items.map((line) => line.menuItem.slug).toList(),
                    favoriteSlugs: allItems.where((item) => ref.read(menuProvider).favorites.contains(item.id)).map((item) => item.slug).toList(),
                  ),
                  builder: (context, snapshot) {
                    final recommendations = snapshot.data ?? const <RecommendationItem>[];
                    if (recommendations.isEmpty) return const SizedBox.shrink();
                    return Column(children: recommendations.map((rec) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: R7FoodImage(imageUrl: rec.item.imageUrl, width: 48, height: 48, borderRadius: BorderRadius.circular(10)),
                      title: Text(rec.item.nameAr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      subtitle: Text(rec.reasonAr, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Text('₪${rec.item.price.toStringAsFixed(0)}'),
                      onTap: () => showMealBuilderSheet(context, rec.item),
                    )).toList());
                  },
                ),
                const SizedBox(height: 20),

                // Spice Level
                const Row(
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        color: R7Colors.brandRed, size: 18),
                    SizedBox(width: 6),
                    Text('درجة الحرارة',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: SpiceLevel.values.map((level) {
                    final active = _spiceLevel == level;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () => setState(() => _spiceLevel = level),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? R7Colors.brandRed : cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active ? R7Colors.brandRed : border,
                              ),
                            ),
                            child: Text(
                              level.labelAr,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                if (addons.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('الإضافات والصوصات',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < addons.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: border),
                          _ModifierRow(
                            mod: addons[i],
                            checked: _selectedMods.any((m) => m.id == addons[i].id),
                            onTap: () => _toggleMod(addons[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                if (exclusions.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('استثناءات المطبخ',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: exclusions.map((mod) {
                      final checked = _selectedMods.any((m) => m.id == mod.id);
                      return InkWell(
                        onTap: () => _toggleMod(mod),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: checked
                                ? (isDark ? R7Colors.cream : R7Colors.night)
                                : cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: checked ? Colors.transparent : border,
                            ),
                          ),
                          child: Text(
                            mod.nameAr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: checked
                                  ? (isDark ? R7Colors.night : Colors.white)
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 20),
                const Text('ملاحظة للمطبخ',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'مثال: الخبز محمّص زيادة، الصوص على جنب...',
                  ),
                ),

                if (upsells.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          color: R7Colors.brandRed, size: 17),
                      SizedBox(width: 6),
                      Text(
                        'أكمل وجبتك (اقتراح ذكي)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: R7Colors.brandRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: upsells.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) {
                        final up = upsells[idx];
                        return Container(
                          width: 210,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              R7FoodImage(
                                imageUrl: up.imageUrl,
                                width: 54,
                                height: 54,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      up.nameAr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 11, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '₪${up.price.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            ref
                                                .read(cartProvider.notifier)
                                                .addItem(up);
                                            showR7Toast(
                                              context,
                                              'أُضيف "${up.nameAr}" إلى السلة',
                                              tone: R7ToastTone.success,
                                            );
                                          },
                                          child: const Text(
                                            '+ أضف',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: R7Colors.addToCartGreen,
                                            ),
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
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Sticky bottom purchase bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(top: BorderSide(color: border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.white : R7Colors.night)
                          .withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(
                              () => _quantity = (_quantity - 1).clamp(1, 20)),
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                        SizedBox(
                          width: 24,
                          child: Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(
                              () => _quantity = (_quantity + 1).clamp(1, 20)),
                          icon: const Icon(Icons.add_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.addToCartGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          ref.read(cartProvider.notifier).addItem(
                                widget.item,
                                quantity: _quantity,
                                spiceLevel: _spiceLevel,
                                modifiers: List.of(_selectedMods),
                                kitchenNote: _noteCtrl.text,
                              );
                          Navigator.of(context).pop();
                          showR7Toast(
                            context,
                            'أُضيف "${widget.item.nameAr}" إلى السلة',
                            tone: R7ToastTone.success,
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('أضف إلى السلة',
                                style: TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              '₪${finalTotal.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModifierRow extends StatelessWidget {
  const _ModifierRow({
    required this.mod,
    required this.checked,
    required this.onTap,
  });

  final ModifierOption mod;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: checked ? R7Colors.addToCartGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: checked
                      ? R7Colors.addToCartGreen
                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mod.nameAr,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              mod.price > 0 ? '+₪${mod.price.toStringAsFixed(0)}' : 'مجاني',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.72),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
