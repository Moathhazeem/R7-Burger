import { useMemo, useRef, useState } from 'react';
import { Flame, Heart, Plus, Search, Sparkles, Star, Tag, X } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { CATEGORIES, MENU_ITEMS, R7_IMAGES } from '../shared/catalog';
import { FoodImage } from './FoodImage';
import type { MenuItem } from '../types';

function normalizeArabic(text: string): string {
  return text
    .toLowerCase()
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '') // strip tashkeel & tatweel
    .replace(/[أإآٱ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/[^\p{L}\p{N}\s]+/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function stripAl(word: string): string {
  return word.length > 3 && word.startsWith('ال') ? word.slice(2) : word;
}

const KEYWORD_SYNONYMS: Record<string, string[]> = {
  smash: ['برجر', 'برغر', 'همبرجر', 'سماش', 'لحم', 'انجوس', 'شيدر', 'جبن', 'جبنه', 'ساندويش', 'burger', 'beef', 'angus'],
  beef: ['لحم', 'برجر', 'برغر', 'همبرجر', 'سماش', 'بقري', 'انجوس', 'ستيك', 'meat', 'burger', 'beef'],
  chicken: ['دجاج', 'جاج', 'تشيكن', 'شكن', 'كرسبي', 'مقرمش', 'فراخ', 'صدر', 'بترميلك', 'chicken', 'crispy'],
  spicy: ['حار', 'حراق', 'سبايسي', 'فلفل', 'هالبينو', 'تشيلي', 'نار', 'فاير', 'spicy', 'hot', 'fire', 'chili'],
  sides: ['بطاطا', 'بطاطس', 'فرايز', 'مقبلات', 'جانبيه', 'جبن', 'جبنه', 'شيدر', 'fries', 'potato', 'sides'],
  combo: ['كومبو', 'كمبو', 'وجبه', 'وجبات', 'توفير', 'عرض', 'عروض', 'بوكس', 'شخصين', 'عائلي', 'سهره', 'جمعه', 'combo', 'box', 'meal', 'duo'],
  drinks: ['شيك', 'ميلك', 'ميلكشيك', 'مشروب', 'مشروبات', 'عصير', 'بارد', 'كراميل', 'شوكولاته', 'كاكاو', 'فانيلا', 'ايسكريم', 'shake', 'drink', 'milkshake'],
  sweet: ['حلو', 'حلويات', 'حلا', 'تحليه', 'كراميل', 'شوكولاته', 'كاكاو', 'بسكويت', 'سكر', 'sweet', 'dessert', 'caramel'],
  gourmet: ['ترافل', 'فطر', 'مشروم', 'سويسري', 'سويسريه', 'فاخر', 'truffle', 'mushroom', 'swiss'],
};

const ITEM_EXTRA_KEYWORDS: Record<string, string[]> = {
  'item-r7-double-smash': ['دبل', 'اصلي', 'سماش', 'برجر', 'برغر', 'لحم', 'شيدر', 'بصل', 'مخلل', 'بريوش', 'صوص'],
  'item-crispy-fire-chicken': ['كرسبي', 'فاير', 'دجاج', 'جاج', 'تشيكن', 'شكن', 'مقرمش', 'كولسلو', 'بابريكا', 'حار'],
  'item-truffle-mushroom': ['ترافل', 'فطر', 'مشروم', 'سويسري', 'جبنه', 'لحم', 'برجر', 'برغر', 'بصل'],
  'item-loaded-fries': ['فرايز', 'بطاطا', 'بطاطس', 'شيدر', 'جبن', 'محمله', 'ديب', 'هالبينو', 'مقبلات'],
  'item-honey-wings': ['اجنحه', 'جناح', 'وينجز', 'تشيلي', 'عسل', 'دجاج', 'جاج', 'سمسم', 'رانش', 'مقرمشه', 'حار', 'wings'],
  'item-salted-caramel-shake': ['ميلك', 'شيك', 'كراميل', 'مملح', 'كاكاو', 'شوكولاته', 'كريمه', 'بسكويت', 'مشروب', 'حلو', 'ايسكريم'],
  'item-night-combo': ['كومبو', 'كمبو', 'سهره', 'شخصين', 'وجبه', 'توفير', 'عرض', 'دبل', 'سماش', 'كرسبي', 'فرايز', 'شيك'],
  'item-triple-cheese-combo': ['كومبو', 'كمبو', 'ترافل', 'فردي', 'وجبه', 'مشروب', 'بطاطا', 'بطاطس', 'شيدر', 'فطر', 'مشروم'],
  'item-wings-feast-combo': ['بوكس', 'جمعه', 'اجنحه', 'وينجز', 'دجاج', 'كرسبي', 'فرايز', 'بطاطا', 'مقرمش', 'رانش', 'كومبو'],
};

const QUICK_SEARCH_TERMS = ['سماش', 'دجاج', 'بطاطا', 'ترافل', 'أجنحة', 'كومبو', 'شيك', 'حار'];

function levenshtein(a: string, b: string): number {
  if (a === b) return 0;
  if (a.length === 0) return b.length;
  if (b.length === 0) return a.length;
  const prev = Array.from({ length: b.length + 1 }, (_, i) => i);
  const curr = new Array<number>(b.length + 1);
  for (let i = 1; i <= a.length; i++) {
    curr[0] = i;
    for (let j = 1; j <= b.length; j++) {
      const cost = a[i - 1] === b[j - 1] ? 0 : 1;
      curr[j] = Math.min(curr[j - 1] + 1, prev[j] + 1, prev[j - 1] + cost);
    }
    for (let j = 0; j <= b.length; j++) prev[j] = curr[j];
  }
  return prev[b.length];
}

function bigramSimilarity(a: string, b: string): number {
  if (a.length < 2 || b.length < 2) return 0;
  const aPairs = new Map<string, number>();
  for (let i = 0; i < a.length - 1; i++) {
    const bg = a.slice(i, i + 2);
    aPairs.set(bg, (aPairs.get(bg) ?? 0) + 1);
  }
  let matches = 0;
  for (let i = 0; i < b.length - 1; i++) {
    const bg = b.slice(i, i + 2);
    const count = aPairs.get(bg) ?? 0;
    if (count > 0) {
      matches++;
      aPairs.set(bg, count - 1);
    }
  }
  return (2 * matches) / (a.length - 1 + (b.length - 1));
}

interface SearchMatch {
  item: MenuItem;
  score: number;
  kind: 'exact' | 'close';
}

function scoreMenuItem(item: MenuItem, rawQuery: string): SearchMatch | null {
  const normQ = normalizeArabic(rawQuery);
  if (!normQ) return { item, score: 0, kind: 'exact' };

  const qTokens = normQ.split(' ').map(stripAl).filter(Boolean);
  const category = CATEGORIES.find((c) => c.id === item.categoryId);
  const normNameAr = normalizeArabic(item.nameAr);
  const normNameEn = normalizeArabic(item.nameEn);
  const normDesc = normalizeArabic(item.descriptionAr);
  const normCat = normalizeArabic(`${category?.nameAr ?? ''} ${category?.nameEn ?? ''}`);

  const synonymPool: string[] = [...(ITEM_EXTRA_KEYWORDS[item.id] ?? [])];
  for (const tag of item.tags) {
    if (KEYWORD_SYNONYMS[tag]) synonymPool.push(...KEYWORD_SYNONYMS[tag]);
  }
  const catSlug = category?.slug ?? '';
  if (KEYWORD_SYNONYMS[catSlug]) synonymPool.push(...KEYWORD_SYNONYMS[catSlug]);

  const normalizedHaystack = `${normNameAr} ${normNameEn} ${normCat} ${normDesc} ${item.tags.join(' ')} ${synonymPool.map(normalizeArabic).join(' ')}`;
  const nameTokens = `${normNameAr} ${normNameEn}`.split(' ').map(stripAl).filter(Boolean);
  const allTokens = Array.from(new Set(normalizedHaystack.split(' ').map(stripAl).filter(Boolean)));

  let score = 0;
  let exactHits = 0;
  let closeHits = 0;

  // Full phrase bonuses
  if (normNameAr.includes(normQ) || normNameEn.includes(normQ)) {
    score += 100;
    exactHits = qTokens.length;
  } else if (normNameAr.startsWith(normQ) || normNameEn.startsWith(normQ)) {
    score += 110;
    exactHits = qTokens.length;
  } else if (normalizedHaystack.includes(normQ)) {
    score += 65;
    exactHits = qTokens.length;
  }

  for (const qt of qTokens) {
    if (!qt) continue;
    if (nameTokens.some((t) => t === qt)) {
      score += 45;
      exactHits++;
      continue;
    }
    if (nameTokens.some((t) => t.startsWith(qt) || t.includes(qt))) {
      score += 34;
      exactHits++;
      continue;
    }
    if (allTokens.some((t) => t === qt || (qt.length >= 2 && (t.startsWith(qt) || t.includes(qt))))) {
      score += 22;
      exactHits++;
      continue;
    }
    // Fuzzy / typo tolerance against name and keywords
    let bestFuzzy = 0;
    for (const candidate of allTokens) {
      if (candidate.length < 2 || qt.length < 2) continue;
      const dist = levenshtein(qt, candidate);
      const maxDist = Math.max(qt.length, candidate.length) <= 4 ? 1 : 2;
      if (dist <= maxDist) {
        const simScore = 18 - dist * 5;
        if (simScore > bestFuzzy) bestFuzzy = simScore;
      } else {
        const bg = bigramSimilarity(qt, candidate);
        if (bg >= 0.45) {
          const simScore = Math.round(bg * 20);
          if (simScore > bestFuzzy) bestFuzzy = simScore;
        }
      }
    }
    if (bestFuzzy > 0) {
      score += bestFuzzy;
      closeHits++;
    }
  }

  if (score <= 0 || (exactHits === 0 && closeHits === 0)) return null;

  // Prefer matches where most tokens matched
  const coverage = (exactHits + closeHits * 0.7) / Math.max(1, qTokens.length);
  score += Math.round(coverage * 15);

  const kind: 'exact' | 'close' =
    exactHits > 0 && exactHits >= Math.ceil(qTokens.length / 2) ? 'exact' : 'close';

  return { item, score, kind };
}

export function HomeView() {
  const {
    user,
    setView,
    activeCategory,
    setActiveCategory,
    spicyOnly,
    setSpicyOnly,
    searchQuery,
    setSearchQuery,
    openMealBuilder,
    favorites,
    toggleFavorite,
    homeRecommendations,
    orders,
    setActiveOrderId,
    setAiChatOpen,
  } = useApp();

  const [maxPrice, setMaxPrice] = useState<number>(0);
  const [searchFocused, setSearchFocused] = useState(false);
  const resultsRef = useRef<HTMLElement | null>(null);
  const inputRef = useRef<HTMLInputElement | null>(null);

  const activeOrder = orders.find(
    (o) => o.status !== 'delivered' && o.status !== 'cancelled'
  );

  const isSearching = searchQuery.trim().length > 0;

  const searchResults = useMemo<SearchMatch[]>(() => {
    if (!isSearching) return [];
    return MENU_ITEMS.map((item) => scoreMenuItem(item, searchQuery))
      .filter((m): m is SearchMatch => m !== null)
      .sort((a, b) => b.score - a.score || b.item.rating - a.item.rating);
  }, [isSearching, searchQuery]);

  const filteredItems = useMemo(() => {
    if (isSearching) {
      return searchResults
        .map((m) => m.item)
        .filter((item) => {
          if (spicyOnly && !item.tags.includes('spicy')) return false;
          if (maxPrice > 0 && item.price > maxPrice) return false;
          return true;
        });
    }
    return MENU_ITEMS.filter((item) => {
      if (activeCategory !== 'cat-all' && item.categoryId !== activeCategory) return false;
      if (spicyOnly && !item.tags.includes('spicy')) return false;
      if (maxPrice > 0 && item.price > maxPrice) return false;
      return true;
    });
  }, [isSearching, searchResults, activeCategory, spicyOnly, maxPrice]);

  const exactCount = searchResults.filter((m) => m.kind === 'exact').length;

  return (
    <div className="px-4 pt-3 pb-6 space-y-5">
      {/* Greeting + Quick Search */}
      <div className="space-y-3">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-lg font-extrabold leading-tight">
              أهلاً، {user.name}
            </h1>
            <p className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
              شو بتحب تطلب اليوم؟
            </p>
          </div>
          <button
            onClick={() => setView('coupons')}
            className="h-8 px-2.5 rounded-lg bg-[#D62828]/10 text-[#D62828] dark:text-[#FF6347] text-[11px] font-bold flex items-center gap-1 cursor-pointer"
          >
            <Tag className="w-3.5 h-3.5" />
            <span>العروض</span>
          </button>
        </div>

        <div className="relative z-20">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              inputRef.current?.blur();
              setSearchFocused(false);
              resultsRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }}
            className="relative"
          >
            <Search className="w-4 h-4 text-[#0D0D0D]/45 dark:text-[#FAF3E0]/45 absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
            <input
              ref={inputRef}
              type="text"
              inputMode="search"
              enterKeyHint="search"
              value={searchQuery}
              onFocus={() => setSearchFocused(true)}
              onBlur={() => setTimeout(() => setSearchFocused(false), 160)}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="ابحث عن سماش، دجاج، بطاطا، ترافل..."
              className="w-full h-11 pr-10 pl-10 rounded-2xl bg-white dark:bg-[#181818] border border-[#0D0D0D]/10 dark:border-white/10 text-sm focus:outline-none focus:ring-2 focus:ring-[#D62828]"
            />
            {isSearching && (
              <button
                type="button"
                onClick={() => {
                  setSearchQuery('');
                  inputRef.current?.focus();
                }}
                aria-label="مسح البحث"
                className="w-7 h-7 rounded-full bg-[#0D0D0D]/8 dark:bg-white/10 flex items-center justify-center absolute left-2 top-1/2 -translate-y-1/2 cursor-pointer"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            )}
          </form>

          {/* Quick Search Chips when focused and empty */}
          {searchFocused && !isSearching && (
            <div className="absolute top-full right-0 left-0 mt-1.5 p-3 rounded-2xl bg-white dark:bg-[#181818] border border-[#0D0D0D]/10 dark:border-white/10 shadow-xl space-y-2">
              <div className="text-[11px] font-bold text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
                أكثر ما يُبحث عنه
              </div>
              <div className="flex flex-wrap gap-1.5">
                {QUICK_SEARCH_TERMS.map((term) => (
                  <button
                    key={term}
                    type="button"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => {
                      setSearchQuery(term);
                      setActiveCategory('cat-all');
                    }}
                    className="h-7 px-2.5 rounded-lg bg-[#FAF3E0] dark:bg-white/10 text-[11px] font-bold hover:bg-[#D62828] hover:text-white transition-colors cursor-pointer"
                  >
                    {term}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Live Smart Search Suggestions */}
          {isSearching && searchFocused && (
            <div className="absolute top-full right-0 left-0 mt-1.5 rounded-2xl bg-white dark:bg-[#181818] border border-[#0D0D0D]/10 dark:border-white/10 shadow-xl overflow-hidden max-h-72 overflow-y-auto">
              {searchResults.length === 0 ? (
                <div className="p-4 text-center space-y-2">
                  <p className="text-xs font-semibold">ما لقينا منتج مطابق لـ "{searchQuery}"</p>
                  <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
                    جرّب تبحث عن: برجر، دجاج، بطاطا، أجنحة أو شيك
                  </p>
                </div>
              ) : (
                <div className="divide-y divide-[#0D0D0D]/6 dark:divide-white/8">
                  <div className="px-3 py-2 bg-[#FAF3E0]/60 dark:bg-white/5 flex items-center justify-between text-[11px] font-bold">
                    <span>
                      {exactCount > 0
                        ? `نتائج البحث (${searchResults.length})`
                        : `منتجات قريبة من بحثك (${searchResults.length})`}
                    </span>
                    <span className="text-[#D62828] dark:text-[#FF6347]">اضغط للعرض</span>
                  </div>
                  {searchResults.slice(0, 6).map(({ item, kind }) => (
                    <div
                      key={item.id}
                      onMouseDown={(e) => e.preventDefault()}
                      onClick={() => {
                        setSearchFocused(false);
                        openMealBuilder(item);
                      }}
                      className="p-2.5 flex items-center gap-2.5 hover:bg-[#FAF3E0]/50 dark:hover:bg-white/5 cursor-pointer"
                    >
                      <div className="w-11 h-11 rounded-xl overflow-hidden bg-[#18181B] shrink-0">
                        <FoodImage
                          src={item.imageUrl}
                          alt={item.nameAr}
                          className="w-full h-full object-cover"
                        />
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center gap-1.5">
                          <span className="text-xs font-bold truncate">{item.nameAr}</span>
                          {kind === 'close' && (
                            <span className="text-[9px] font-bold px-1.5 py-0.5 rounded bg-[#FFC700]/20 text-[#9A6B00] dark:text-[#FFC700] shrink-0">
                              قريب
                            </span>
                          )}
                        </div>
                        <div className="text-[11px] font-extrabold text-[#D62828] dark:text-[#FF6347] tabular-nums mt-0.5">
                          ₪{item.price}
                        </div>
                      </div>
                      <button
                        type="button"
                        onMouseDown={(e) => e.preventDefault()}
                        onClick={(e) => {
                          e.stopPropagation();
                          openMealBuilder(item);
                        }}
                        aria-label={`أضف ${item.nameAr}`}
                        className="w-8 h-8 rounded-lg bg-[#43A047] text-white flex items-center justify-center shrink-0 cursor-pointer"
                      >
                        <Plus className="w-4 h-4" />
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </div>

      {/* Live Active Order Banner */}
      {activeOrder && (
        <button
          onClick={() => {
            setActiveOrderId(activeOrder.id);
            setView('tracking');
          }}
          className="w-full p-3.5 rounded-2xl bg-[#0D0D0D] dark:bg-[#1B1B1B] text-white flex items-center justify-between gap-3 border border-white/10 text-right cursor-pointer"
        >
          <div className="min-w-0">
            <div className="text-[11px] text-[#00FF37] font-bold">طلبك قيد التنفيذ</div>
            <div className="text-xs font-semibold truncate mt-0.5">
              {activeOrder.orderNumber} · {activeOrder.timeline.find((t) => !t.completed)?.titleAr}
            </div>
          </div>
          <div className="text-left shrink-0 tabular-nums">
            <div className="text-sm font-extrabold text-[#FFC700]">{activeOrder.etaMinutes} د</div>
            <div className="text-[10px] text-white/70">تتبع</div>
          </div>
        </button>
      )}

      {/* Compact Native Promo Hero Card */}
      <div
        onClick={() => openMealBuilder(MENU_ITEMS[0])}
        className="relative h-44 rounded-3xl overflow-hidden bg-[#0D0D0D] cursor-pointer active:scale-[0.99] transition-transform"
      >
        <FoodImage
          src={R7_IMAGES.smash}
          alt="دبل سماش R7"
          className="w-full h-full object-cover opacity-90"
        />
        <div className="absolute inset-0 bg-gradient-to-l from-[#0D0D0D]/90 via-[#0D0D0D]/55 to-transparent" />
        <div className="absolute inset-0 p-4 flex flex-col justify-between text-white">
          <div className="text-[11px] font-bold text-[#FFC700]">عرض المساء · R7WELCOME</div>
          <div className="space-y-1 max-w-[68%]">
            <h2 className="text-xl font-extrabold leading-tight">دبل سماش R7 الأصلي</h2>
            <p className="text-[11px] text-white/80 line-clamp-2">
              شريحتا أنجوس مع شيدر معتّقة وصوص R7 المدخن
            </p>
          </div>
          <div className="flex items-center gap-2">
            <span className="h-8 px-3 rounded-xl bg-[#D62828] text-xs font-bold flex items-center tabular-nums">
              اطلب الآن · ₪42
            </span>
          </div>
        </div>
      </div>

      {/* Horizontal AI Recommendations Carousel */}
      {homeRecommendations.length > 0 && (
        <section className="space-y-2.5">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-extrabold flex items-center gap-1.5">
              <Sparkles className="w-4 h-4 text-[#D62828] dark:text-[#FF6347]" />
              <span>مقترح لك الآن</span>
            </h2>
            <button
              onClick={() => setAiChatOpen(true)}
              className="text-[11px] font-bold text-[#D62828] dark:text-[#FF6347] cursor-pointer"
            >
              اسأل المساعد
            </button>
          </div>

          <div className="flex gap-3 overflow-x-auto no-scrollbar -mx-4 px-4 pb-1">
            {homeRecommendations.map(({ item, reasonAr }) => (
              <div
                key={item.id}
                onClick={() => openMealBuilder(item)}
                className="w-[158px] shrink-0 rounded-2xl overflow-hidden bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 active:scale-[0.98] transition-transform cursor-pointer flex flex-col"
              >
                <div className="relative h-24 bg-[#18181B]">
                  <FoodImage
                    src={item.imageUrl}
                    alt={item.nameAr}
                    className="w-full h-full object-cover"
                  />
                </div>
                <div className="p-2.5 flex-1 flex flex-col justify-between gap-2">
                  <div>
                    <p className="text-[10px] font-medium text-[#D62828] dark:text-[#FF6347] truncate">
                      {reasonAr}
                    </p>
                    <h3 className="text-xs font-bold truncate mt-0.5">{item.nameAr}</h3>
                  </div>
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-extrabold tabular-nums">₪{item.price}</span>
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        openMealBuilder(item);
                      }}
                      aria-label={`أضف ${item.nameAr}`}
                      className="w-7 h-7 rounded-lg bg-[#43A047] text-white flex items-center justify-center cursor-pointer"
                    >
                      <Plus className="w-4 h-4" />
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </section>
      )}

      {/* Categories & Filters */}
      <div className="space-y-2.5">
        <div className="flex items-center gap-2 overflow-x-auto no-scrollbar -mx-4 px-4 pb-0.5">
          {CATEGORIES.map((cat) => {
            const active = activeCategory === cat.id;
            return (
              <button
                key={cat.id}
                onClick={() => setActiveCategory(cat.id)}
                className={`h-9 px-3.5 rounded-xl text-xs font-bold whitespace-nowrap shrink-0 transition-colors cursor-pointer ${
                  active
                    ? 'bg-[#D62828] text-white'
                    : 'bg-white dark:bg-[#171717] text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75 border border-[#0D0D0D]/8 dark:border-white/10'
                }`}
              >
                {cat.nameAr}
              </button>
            );
          })}
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={() => setSpicyOnly(!spicyOnly)}
            className={`h-8 px-3 rounded-lg text-[11px] font-bold flex items-center gap-1 border cursor-pointer ${
              spicyOnly
                ? 'bg-[#D62828] border-[#D62828] text-white'
                : 'bg-white dark:bg-[#171717] border-[#0D0D0D]/10 dark:border-white/10'
            }`}
          >
            <Flame className="w-3 h-3" />
            <span>حار فقط</span>
          </button>
          <button
            onClick={() => setMaxPrice((p) => (p === 40 ? 0 : 40))}
            className={`h-8 px-3 rounded-lg text-[11px] font-bold border cursor-pointer ${
              maxPrice === 40
                ? 'bg-[#0D0D0D] dark:bg-[#FAF3E0] border-transparent text-white dark:text-[#0D0D0D]'
                : 'bg-white dark:bg-[#171717] border-[#0D0D0D]/10 dark:border-white/10'
            }`}
          >
            أقل من ₪40
          </button>
        </div>
      </div>

      {/* Native Mobile Menu Feed (Compact List Cards) */}
      <section ref={resultsRef} className="space-y-3 scroll-mt-4">
        <div className="flex items-center justify-between gap-2">
          <h2 className="text-sm font-extrabold truncate">
            {isSearching
              ? exactCount > 0
                ? `نتائج البحث (${filteredItems.length})`
                : `منتجات قريبة (${filteredItems.length})`
              : `القائمة (${filteredItems.length})`}
          </h2>
          {isSearching && (
            <button
              onClick={() => setSearchQuery('')}
              className="text-[11px] font-bold text-[#D62828] dark:text-[#FF6347] shrink-0 cursor-pointer"
            >
              مسح البحث
            </button>
          )}
        </div>

        {filteredItems.length === 0 ? (
          <div className="py-10 text-center rounded-2xl bg-white dark:bg-[#171717] space-y-2.5">
            <p className="text-xs font-semibold">لا توجد أصناف مطابقة</p>
            <button
              onClick={() => {
                setSearchQuery('');
                setSpicyOnly(false);
                setMaxPrice(0);
                setActiveCategory('cat-all');
              }}
              className="h-9 px-4 rounded-xl bg-[#D62828] text-white text-xs font-bold cursor-pointer"
            >
              إعادة الضبط
            </button>
          </div>
        ) : (
          <div className="space-y-3">
            {filteredItems.map((item) => {
              const isFav = favorites.includes(item.id);
              return (
                <article
                  key={item.id}
                  onClick={() => openMealBuilder(item)}
                  className="p-2.5 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 flex gap-3 active:scale-[0.99] transition-transform cursor-pointer"
                >
                  <div className="relative w-24 h-24 rounded-xl overflow-hidden bg-[#18181B] shrink-0">
                    <FoodImage
                      src={item.imageUrl}
                      alt={item.nameAr}
                      className="w-full h-full object-cover"
                    />
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        toggleFavorite(item.id);
                      }}
                      aria-label="المفضلة"
                      className="absolute top-1.5 left-1.5 w-7 h-7 rounded-full bg-black/55 text-white flex items-center justify-center cursor-pointer"
                    >
                      <Heart
                        className={`w-3.5 h-3.5 ${
                          isFav ? 'fill-[#EF4444] text-[#EF4444]' : 'fill-none text-white'
                        }`}
                      />
                    </button>
                  </div>

                  <div className="flex-1 min-w-0 flex flex-col justify-between py-0.5">
                    <div>
                      <div className="flex items-center gap-1.5 text-[10px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 tabular-nums">
                        <span className="inline-flex items-center gap-0.5 font-bold text-[#0D0D0D] dark:text-[#FAF3E0]">
                          <Star className="w-3 h-3 fill-[#FFC700] text-[#FFC700]" />
                          {item.rating.toFixed(1)}
                        </span>
                        <span>·</span>
                        <span>{item.prepMinutes} د</span>
                        {item.isFlashOffer && (
                          <>
                            <span>·</span>
                            <span className="text-[#D62828] dark:text-[#FF6347] font-bold">عرض</span>
                          </>
                        )}
                      </div>
                      <h3 className="text-sm font-bold truncate mt-0.5">{item.nameAr}</h3>
                      <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 line-clamp-1 mt-0.5">
                        {item.descriptionAr}
                      </p>
                    </div>

                    <div className="flex items-center justify-between pt-1">
                      <div className="flex items-baseline gap-1.5 tabular-nums">
                        <span className="text-base font-extrabold">₪{item.price}</span>
                        {item.originalPrice && (
                          <span className="text-[10px] line-through opacity-45">
                            ₪{item.originalPrice}
                          </span>
                        )}
                      </div>
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          openMealBuilder(item);
                        }}
                        className="h-8 px-3 rounded-xl bg-[#43A047] active:bg-[#388E3C] text-white text-xs font-bold flex items-center gap-1 cursor-pointer"
                      >
                        <Plus className="w-3.5 h-3.5" />
                        <span>أضف</span>
                      </button>
                    </div>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>
    </div>
  );
}
