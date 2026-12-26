import { useEffect, useMemo, useState } from 'react';
import { ArrowRight, Flame, Minus, Plus, Sparkles } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { MENU_ITEMS } from '../shared/catalog';
import type { ModifierOption, SpiceLevel } from '../types';
import { FoodImage } from './FoodImage';

const SPICE_OPTIONS: { key: SpiceLevel; label: string }[] = [
  { key: 'mild', label: 'عادي' },
  { key: 'medium', label: 'متوسط' },
  { key: 'hot', label: 'حار' },
  { key: 'fire', label: 'ناري' },
];

export function MealBuilderSheet() {
  const { selectedMeal, closeMealBuilder, addToCart, openMealBuilder, cart, favorites, orders, interactions } = useApp();
  const [quantity, setQuantity] = useState(1);
  const [spiceLevel, setSpiceLevel] = useState<SpiceLevel>('mild');
  const [selectedMods, setSelectedMods] = useState<ModifierOption[]>([]);
  const [kitchenNote, setKitchenNote] = useState('');
  const [relatedItems, setRelatedItems] = useState<{ item: (typeof MENU_ITEMS)[number]; reasonAr: string }[]>([]);
  const [relatedLoading, setRelatedLoading] = useState(false);

  useEffect(() => {
    setQuantity(1);
    setSpiceLevel('mild');
    setSelectedMods([]);
    setKitchenNote('');
  }, [selectedMeal?.id]);

  const favoriteKey = favorites.join('|');
  const cartKey = cart.map((line) => line.menuItem.id).join('|');
  const orderCategories = orders.flatMap((order) => order.items.map((line) => line.menuItem.categoryId));
  const pastItemSlugs = orders.flatMap((order) => order.items.map((line) => line.menuItem.slug));
  const categoryKey = orderCategories.join('|');
  const pastItemKey = pastItemSlugs.join('|');
  const interactionKey = interactions.slice(-30).map((entry) => `${entry.itemId}:${entry.action}`).join('|');

  const upsellItems = useMemo(() => {
    if (!selectedMeal) return [];
    return selectedMeal.comboUpsellIds
      .map((id) => MENU_ITEMS.find((m) => m.id === id))
      .filter((m): m is NonNullable<typeof m> => Boolean(m));
  }, [selectedMeal]);

  useEffect(() => {
    if (!selectedMeal) { setRelatedItems([]); return; }
    let cancelled = false;
    const fallback = () => {
      const preferredCategories = new Set([selectedMeal.categoryId, ...orderCategories]);
      const interacted = new Set([...favorites, ...cart.map((line) => line.menuItem.id), ...interactions.map((entry) => entry.itemId), ...pastItemSlugs.map((slug) => MENU_ITEMS.find((item) => item.slug === slug)?.id ?? slug)]);
      return MENU_ITEMS.filter((item) => item.id !== selectedMeal.id && item.slug !== selectedMeal.slug)
        .map((item) => {
          const categoryMatch = preferredCategories.has(item.categoryId);
          const interestMatch = interacted.has(item.id);
          const tagOverlap = item.tags.filter((tag) => selectedMeal.tags.includes(tag)).length;
          const score = (item.id === selectedMeal.id ? -1000 : 0) + (categoryMatch ? 30 : 0) + (interestMatch ? 20 : 0) + tagOverlap * 4 + item.rating;
          const reasonAr = categoryMatch ? 'من فئتك المفضلة' : interestMatch ? 'يتوافق مع تفاعلاتك' : 'اختيار محبوب من قائمة R7';
          return { item, score, reasonAr };
        }).sort((a, b) => b.score - a.score).slice(0, 3).map(({ item, reasonAr }) => ({ item, reasonAr }));
    };
    setRelatedItems(fallback());
    setRelatedLoading(true);
    void fetch('/api/recommendations', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        currentProductSlug: selectedMeal.slug,
        categoryHistory: orderCategories.map((id) => id.replace(/^cat-/, '')),
        pastItemSlugs,
        favoriteSlugs: favorites.map((id) => MENU_ITEMS.find((item) => item.id === id)?.slug).filter(Boolean),
        cartItemSlugs: cart.map((line) => line.menuItem.slug),
        interactions: interactions.slice(-30).map(({ itemId, action }) => ({ itemSlug: MENU_ITEMS.find((item) => item.id === itemId)?.slug, action })),
      }),
    }).then(async (response) => {
      if (!response.ok) throw new Error('recommendation fallback');
      const data = await response.json();
      const recommendations = Array.isArray(data.recommendations) ? data.recommendations.flatMap((entry: { slug?: string; reasonAr?: string; item?: { slug?: string } }) => {
        const slug = entry.slug || entry.item?.slug;
        const item = MENU_ITEMS.find((candidate) => candidate.slug === slug && candidate.slug !== selectedMeal.slug);
        return item ? [{ item, reasonAr: entry.reasonAr || 'اختيار يناسب طلبك' }] : [];
      }).slice(0, 3) : [];
      if (!cancelled && recommendations.length) setRelatedItems(recommendations);
    }).catch(() => {
      if (!cancelled) setRelatedItems(fallback());
    }).finally(() => {
      if (!cancelled) setRelatedLoading(false);
    });
    return () => { cancelled = true; };
  }, [selectedMeal, favoriteKey, cartKey, categoryKey, pastItemKey, interactionKey]);

  if (!selectedMeal) return null;

  const modsTotal = selectedMods.reduce((sum, m) => sum + m.price, 0);
  const finalTotal = (selectedMeal.price + modsTotal) * quantity;

  const toggleMod = (mod: ModifierOption) => {
    setSelectedMods((prev) =>
      prev.some((m) => m.id === mod.id)
        ? prev.filter((m) => m.id !== mod.id)
        : [...prev, mod]
    );
  };

  const resetAndClose = () => {
    setQuantity(1);
    setSpiceLevel('mild');
    setSelectedMods([]);
    setKitchenNote('');
    closeMealBuilder();
  };

  const handleAdd = () => {
    addToCart(selectedMeal, {
      quantity,
      spiceLevel,
      modifiers: selectedMods,
      kitchenNote,
    });
    resetAndClose();
  };

  const addons = selectedMeal.modifiers.filter((m) => m.group === 'addon' || m.group === 'sauce' || m.group === 'size');
  const exclusions = selectedMeal.modifiers.filter((m) => m.group === 'exclusion');

  return (
    <section className="min-h-full px-4 pt-3 pb-6 space-y-4 bg-[#FAF3E0] dark:bg-[#121212] text-[#0D0D0D] dark:text-[#FAF3E0]">

        {/* Image Header */}
        <div className="relative h-52 rounded-2xl overflow-hidden bg-[#0D0D0D]">
          <FoodImage
            src={selectedMeal.imageUrl}
            alt={selectedMeal.nameAr}
            className="w-full h-full object-cover"
          />
          <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-black/30" />
          <button
            onClick={resetAndClose}
            aria-label="العودة"
            className="absolute top-3 left-3 w-10 h-10 rounded-full bg-black/60 text-white flex items-center justify-center cursor-pointer"
          >
            <ArrowRight className="w-5 h-5" />
          </button>
          <div className="absolute bottom-3 right-4 left-4 text-white">
            <h2 className="text-lg font-extrabold">{selectedMeal.nameAr}</h2>
            <p className="text-[11px] text-white/80 mt-0.5 tabular-nums">
              ₪{selectedMeal.price} · {selectedMeal.calories} سعرة · {selectedMeal.prepMinutes} دقيقة
            </p>
          </div>
        </div>

        {/* Scrollable Customizer Body */}
        <div className="space-y-5 py-1">
          <p className="text-sm leading-relaxed text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
            {selectedMeal.descriptionAr}
          </p>

          {selectedMeal.allergens.length > 0 && (
            <p className="text-xs text-[#0D0D0D]/55 dark:text-[#FAF3E0]/55">
              مسببات الحساسية: {selectedMeal.allergens.join(' · ')}
            </p>
          )}

          {/* Spice Level */}
          <div className="space-y-2.5">
            <h3 className="text-sm font-bold flex items-center gap-1.5">
              <Flame className="w-4 h-4 text-[#D62828]" />
              <span>درجة الحرارة</span>
            </h3>
            <div className="grid grid-cols-4 gap-2">
              {SPICE_OPTIONS.map((opt) => (
                <button
                  key={opt.key}
                  onClick={() => setSpiceLevel(opt.key)}
                  className={`h-10 rounded-xl text-xs font-semibold border transition-colors cursor-pointer ${
                    spiceLevel === opt.key
                      ? 'bg-[#D62828] border-[#D62828] text-white'
                      : 'bg-white dark:bg-[#1C1C1C] border-[#0D0D0D]/12 dark:border-white/12'
                  }`}
                >
                  {opt.label}
                </button>
              ))}
            </div>
          </div>

          {/* Addons & Sauces */}
          {addons.length > 0 && (
            <div className="space-y-2.5">
              <h3 className="text-sm font-bold">الإضافات والصوصات</h3>
              <div className="divide-y divide-[#0D0D0D]/8 dark:divide-white/8 rounded-2xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10">
                {addons.map((mod) => {
                  const checked = selectedMods.some((m) => m.id === mod.id);
                  return (
                    <button
                      key={mod.id}
                      onClick={() => toggleMod(mod)}
                      className="w-full px-4 py-3 flex items-center justify-between text-sm hover:bg-[#0D0D0D]/3 dark:hover:bg-white/4 transition-colors cursor-pointer"
                    >
                      <span className="flex items-center gap-3">
                        <span
                          className={`w-5 h-5 rounded-md border flex items-center justify-center text-xs font-bold ${
                            checked
                              ? 'bg-[#43A047] border-[#43A047] text-white'
                              : 'border-[#0D0D0D]/25 dark:border-white/25'
                          }`}
                        >
                          {checked ? '✓' : ''}
                        </span>
                        <span className="font-medium">{mod.nameAr}</span>
                      </span>
                      <span className="font-semibold tabular-nums text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
                        {mod.price > 0 ? `+₪${mod.price}` : 'مجاني'}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {/* Exclusions */}
          {exclusions.length > 0 && (
            <div className="space-y-2.5">
              <h3 className="text-sm font-bold">استثناءات المطبخ</h3>
              <div className="flex flex-wrap gap-2">
                {exclusions.map((mod) => {
                  const checked = selectedMods.some((m) => m.id === mod.id);
                  return (
                    <button
                      key={mod.id}
                      onClick={() => toggleMod(mod)}
                      className={`h-9 px-3.5 rounded-xl text-xs font-semibold border transition-colors cursor-pointer ${
                        checked
                          ? 'bg-[#0D0D0D] dark:bg-[#FAF3E0] text-white dark:text-[#0D0D0D] border-transparent'
                          : 'bg-white dark:bg-[#1C1C1C] border-[#0D0D0D]/12 dark:border-white/12'
                      }`}
                    >
                      {mod.nameAr}
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {/* Kitchen Note */}
          <div className="space-y-2">
            <label className="text-sm font-bold block">ملاحظة للمطبخ</label>
            <textarea
              rows={2}
              value={kitchenNote}
              onChange={(e) => setKitchenNote(e.target.value)}
              placeholder="مثال: الخبز محمّص زيادة، الصوص على جنب..."
              className="w-full rounded-xl p-3 text-sm bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/12 dark:border-white/12 focus:outline-none focus:ring-2 focus:ring-[#D62828]"
            />
          </div>

          {/* AI Upsell Section */}
          {upsellItems.length > 0 && (
            <div className="space-y-2.5 pt-2">
              <h3 className="text-sm font-bold flex items-center gap-1.5 text-[#D62828] dark:text-[#FF6347]">
                <Sparkles className="w-4 h-4" />
                <span>أكمل وجبتك (اقتراح ذكي)</span>
              </h3>
              <div className="flex gap-3 overflow-x-auto no-scrollbar pb-1">
                {upsellItems.map((up) => (
                  <div
                    key={up.id}
                    className="w-48 shrink-0 p-2.5 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex items-center gap-2.5"
                  >
                    <FoodImage
                      src={up.imageUrl}
                      alt={up.nameAr}
                      className="w-12 h-12 rounded-lg object-cover shrink-0"
                    />
                    <div className="min-w-0 flex-1">
                      <div className="text-xs font-semibold truncate">{up.nameAr}</div>
                      <div className="flex items-center justify-between mt-1">
                        <span className="text-xs font-bold tabular-nums">₪{up.price}</span>
                        <button
                          onClick={() => addToCart(up)}
                          className="text-[11px] font-bold text-[#43A047] hover:underline cursor-pointer"
                        >
                          + أضف
                        </button>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          <section className="space-y-2.5 pt-1">
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold flex items-center gap-1.5 text-[#D62828] dark:text-[#FF6347]">
                <Sparkles className="w-4 h-4" />
                <span>قد يعجبك أيضاً</span>
              </h3>
              {relatedLoading && <span className="text-[10px] text-[#0D0D0D]/50 dark:text-[#FAF3E0]/50">يتم التحديث…</span>}
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
              {relatedItems.map(({ item, reasonAr }) => (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => openMealBuilder(item)}
                  className="text-right p-2.5 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex sm:flex-col items-center sm:items-stretch gap-3 hover:border-[#D62828]/40 transition-colors cursor-pointer"
                >
                  <FoodImage src={item.imageUrl} alt={item.nameAr} className="w-16 h-16 sm:w-full sm:h-28 rounded-lg object-cover shrink-0" />
                  <span className="min-w-0 flex-1 sm:flex-none">
                    <span className="block text-xs font-bold truncate">{item.nameAr}</span>
                    <span className="block text-[10px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 truncate mt-1">{reasonAr}</span>
                  </span>
                  <span className="text-xs font-extrabold tabular-nums">₪{item.price}</span>
                </button>
              ))}
            </div>
          </section>
        </div>

        {/* Sticky Bottom Purchase Bar */}
        <div className="sticky bottom-0 p-3 sm:p-4 bg-white dark:bg-[#161616] border border-[#0D0D0D]/10 dark:border-white/10 rounded-2xl flex items-center gap-3">
          <div className="flex items-center gap-2 h-12 px-2 rounded-xl bg-[#0D0D0D]/6 dark:bg-white/8">
            <button
              onClick={() => setQuantity((q) => Math.max(1, q - 1))}
              aria-label="تقليل الكمية"
              className="w-9 h-9 rounded-lg bg-white dark:bg-[#242424] flex items-center justify-center cursor-pointer"
            >
              <Minus className="w-4 h-4" />
            </button>
            <span className="w-7 text-center font-bold tabular-nums">{quantity}</span>
            <button
              onClick={() => setQuantity((q) => q + 1)}
              aria-label="زيادة الكمية"
              className="w-9 h-9 rounded-lg bg-white dark:bg-[#242424] flex items-center justify-center cursor-pointer"
            >
              <Plus className="w-4 h-4" />
            </button>
          </div>

          <button
            onClick={handleAdd}
            className="flex-1 h-12 rounded-xl bg-[#43A047] hover:bg-[#388E3C] text-white font-bold text-sm sm:text-base flex items-center justify-between px-5 transition-colors cursor-pointer"
          >
            <span>أضف إلى السلة</span>
            <span className="tabular-nums">₪{finalTotal.toFixed(0)}</span>
          </button>
        </div>
    </section>
  );
}
