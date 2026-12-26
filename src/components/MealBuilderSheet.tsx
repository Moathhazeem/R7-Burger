import { useMemo, useState } from 'react';
import { Flame, Minus, Plus, Sparkles, X } from 'lucide-react';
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
  const { selectedMeal, closeMealBuilder, addToCart } = useApp();
  const [quantity, setQuantity] = useState(1);
  const [spiceLevel, setSpiceLevel] = useState<SpiceLevel>('mild');
  const [selectedMods, setSelectedMods] = useState<ModifierOption[]>([]);
  const [kitchenNote, setKitchenNote] = useState('');

  const upsellItems = useMemo(() => {
    if (!selectedMeal) return [];
    return selectedMeal.comboUpsellIds
      .map((id) => MENU_ITEMS.find((m) => m.id === id))
      .filter((m): m is NonNullable<typeof m> => Boolean(m));
  }, [selectedMeal]);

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
    <div
      className="absolute inset-0 z-50 flex items-end justify-center bg-black/60 backdrop-blur-sm"
      onClick={resetAndClose}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-h-[90%] rounded-t-[28px] bg-[#FAF3E0] dark:bg-[#121212] text-[#0D0D0D] dark:text-[#FAF3E0] flex flex-col overflow-hidden animate-r7-slide-up border-t border-white/10"
      >
        {/* Native Grab Handle */}
        <div className="absolute top-2 left-1/2 -translate-x-1/2 z-20 w-10 h-1 rounded-full bg-white/70" />

        {/* Image Header */}
        <div className="relative h-48 shrink-0 bg-[#0D0D0D]">
          <FoodImage
            src={selectedMeal.imageUrl}
            alt={selectedMeal.nameAr}
            className="w-full h-full object-cover"
          />
          <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-black/30" />
          <button
            onClick={resetAndClose}
            aria-label="إغلاق"
            className="absolute top-3 left-3 w-9 h-9 rounded-full bg-black/60 text-white flex items-center justify-center cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
          <div className="absolute bottom-3 right-4 left-4 text-white">
            <h2 className="text-lg font-extrabold">{selectedMeal.nameAr}</h2>
            <p className="text-[11px] text-white/80 mt-0.5 tabular-nums">
              ₪{selectedMeal.price} · {selectedMeal.calories} سعرة · {selectedMeal.prepMinutes} دقيقة
            </p>
          </div>
        </div>

        {/* Scrollable Customizer Body */}
        <div className="flex-1 overflow-y-auto p-5 sm:p-6 space-y-6">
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
        </div>

        {/* Sticky Bottom Purchase Bar */}
        <div className="shrink-0 p-4 sm:p-5 bg-white dark:bg-[#161616] border-t border-[#0D0D0D]/10 dark:border-white/10 flex items-center gap-3">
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
      </div>
    </div>
  );
}
