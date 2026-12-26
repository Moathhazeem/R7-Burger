import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/menu_repository.dart';
import '../models/menu_models.dart';

const _kFavoritesKey = 'r7_favorites_v1';

String _normalizeArabic(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]+', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _stripAl(String w) =>
    w.length > 3 && w.startsWith('ال') ? w.substring(2) : w;

const Map<String, List<String>> _keywordSynonyms = {
  'smash': ['برجر', 'برغر', 'همبرجر', 'سماش', 'لحم', 'انجوس', 'شيدر', 'جبن', 'جبنه', 'burger', 'beef', 'angus'],
  'beef': ['لحم', 'برجر', 'برغر', 'همبرجر', 'سماش', 'بقري', 'انجوس', 'ستيك', 'meat', 'burger', 'beef'],
  'chicken': ['دجاج', 'جاج', 'تشيكن', 'شكن', 'كرسبي', 'مقرمش', 'فراخ', 'صدر', 'بترميلك', 'chicken', 'crispy'],
  'spicy': ['حار', 'حراق', 'سبايسي', 'فلفل', 'هالبينو', 'تشيلي', 'نار', 'فاير', 'spicy', 'hot', 'fire', 'chili'],
  'sides': ['بطاطا', 'بطاطس', 'فرايز', 'مقبلات', 'جانبيه', 'جبن', 'جبنه', 'شيدر', 'fries', 'potato', 'sides'],
  'combo': ['كومبو', 'كمبو', 'وجبه', 'وجبات', 'توفير', 'عرض', 'عروض', 'بوكس', 'شخصين', 'عائلي', 'سهره', 'جمعه', 'combo', 'box', 'meal'],
  'drinks': ['شيك', 'ميلك', 'ميلكشيك', 'مشروب', 'مشروبات', 'عصير', 'بارد', 'كراميل', 'شوكولاته', 'كاكاو', 'فانيلا', 'ايسكريم', 'shake', 'drink'],
  'sweet': ['حلو', 'حلويات', 'حلا', 'تحليه', 'كراميل', 'شوكولاته', 'كاكاو', 'بسكويت', 'سكر', 'sweet', 'dessert'],
  'gourmet': ['ترافل', 'فطر', 'مشروم', 'سويسري', 'سويسريه', 'فاخر', 'truffle', 'mushroom', 'swiss'],
};

const Map<String, List<String>> _itemExtraKeywords = {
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

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  final prev = List<int>.generate(b.length + 1, (i) => i);
  final curr = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    curr[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final del = prev[j] + 1;
      final ins = curr[j - 1] + 1;
      final sub = prev[j - 1] + cost;
      curr[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
    }
    for (var j = 0; j <= b.length; j++) {
      prev[j] = curr[j];
    }
  }
  return prev[b.length];
}

double _bigramSimilarity(String a, String b) {
  if (a.length < 2 || b.length < 2) return 0;
  final aPairs = <String, int>{};
  for (var i = 0; i < a.length - 1; i++) {
    final bg = a.substring(i, i + 2);
    aPairs[bg] = (aPairs[bg] ?? 0) + 1;
  }
  var matches = 0;
  for (var i = 0; i < b.length - 1; i++) {
    final bg = b.substring(i, i + 2);
    final count = aPairs[bg] ?? 0;
    if (count > 0) {
      matches++;
      aPairs[bg] = count - 1;
    }
  }
  return (2 * matches) / ((a.length - 1) + (b.length - 1));
}

class SearchMatch {
  const SearchMatch({
    required this.item,
    required this.score,
    required this.isCloseMatch,
  });

  final MenuItem item;
  final int score;
  final bool isCloseMatch;
}

class MenuState {
  const MenuState({
    required this.categories,
    required this.items,
    required this.recommendations,
    required this.favorites,
    this.activeCategoryId = 'cat-all',
    this.spicyOnly = false,
    this.maxPrice = 0,
    this.searchQuery = '',
    this.loading = false,
  });

  final List<MenuCategory> categories;
  final List<MenuItem> items;
  final List<RecommendationItem> recommendations;
  final List<String> favorites;
  final String activeCategoryId;
  final bool spicyOnly;
  final double maxPrice;
  final String searchQuery;
  final bool loading;

  bool get isSearching => searchQuery.trim().isNotEmpty;

  List<SearchMatch> get searchMatches {
    final normQ = _normalizeArabic(searchQuery);
    if (normQ.isEmpty) return const [];
    final qTokens = normQ.split(' ').map(_stripAl).where((e) => e.isNotEmpty).toList();
    final results = <SearchMatch>[];

    for (final item in items) {
      final cat = categories.where((c) => c.id == item.categoryId);
      final catAr = cat.isNotEmpty ? cat.first.nameAr : '';
      final catEn = cat.isNotEmpty ? cat.first.nameEn : '';
      final catSlug = cat.isNotEmpty ? cat.first.slug : '';

      final normNameAr = _normalizeArabic(item.nameAr);
      final normNameEn = _normalizeArabic(item.nameEn);
      final normDesc = _normalizeArabic(item.descriptionAr);
      final normCat = _normalizeArabic('$catAr $catEn');

      final synonyms = <String>[
        ...?_itemExtraKeywords[item.id],
        for (final t in item.tags) ...?_keywordSynonyms[t],
        ...?_keywordSynonyms[catSlug],
      ];
      final haystack =
          '$normNameAr $normNameEn $normCat $normDesc ${item.tags.join(' ')} ${synonyms.map(_normalizeArabic).join(' ')}';
      final nameTokens = '$normNameAr $normNameEn'
          .split(' ')
          .map(_stripAl)
          .where((e) => e.isNotEmpty)
          .toList();
      final allTokens = haystack
          .split(' ')
          .map(_stripAl)
          .where((e) => e.isNotEmpty)
          .toSet();

      var score = 0;
      var exactHits = 0;
      var closeHits = 0;

      if (normNameAr.startsWith(normQ) || normNameEn.startsWith(normQ)) {
        score += 110;
        exactHits = qTokens.length;
      } else if (normNameAr.contains(normQ) || normNameEn.contains(normQ)) {
        score += 100;
        exactHits = qTokens.length;
      } else if (haystack.contains(normQ)) {
        score += 65;
        exactHits = qTokens.length;
      }

      for (final qt in qTokens) {
        if (nameTokens.any((t) => t == qt)) {
          score += 45;
          exactHits++;
          continue;
        }
        if (nameTokens.any((t) => t.startsWith(qt) || t.contains(qt))) {
          score += 34;
          exactHits++;
          continue;
        }
        if (allTokens.any((t) =>
            t == qt || (qt.length >= 2 && (t.startsWith(qt) || t.contains(qt))))) {
          score += 22;
          exactHits++;
          continue;
        }
        var bestFuzzy = 0;
        for (final candidate in allTokens) {
          if (candidate.length < 2 || qt.length < 2) continue;
          final dist = _levenshtein(qt, candidate);
          final maxDist = (qt.length > candidate.length ? qt.length : candidate.length) <= 4 ? 1 : 2;
          if (dist <= maxDist) {
            final sim = 18 - dist * 5;
            if (sim > bestFuzzy) bestFuzzy = sim;
          } else {
            final bg = _bigramSimilarity(qt, candidate);
            if (bg >= 0.45) {
              final sim = (bg * 20).round();
              if (sim > bestFuzzy) bestFuzzy = sim;
            }
          }
        }
        if (bestFuzzy > 0) {
          score += bestFuzzy;
          closeHits++;
        }
      }

      if (score <= 0 || (exactHits == 0 && closeHits == 0)) continue;
      final coverage = (exactHits + closeHits * 0.7) / qTokens.length;
      score += (coverage * 15).round();
      final isClose = !(exactHits > 0 && exactHits >= (qTokens.length / 2).ceil());
      results.add(SearchMatch(item: item, score: score, isCloseMatch: isClose));
    }

    results.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.item.rating.compareTo(a.item.rating);
    });
    return results;
  }

  List<MenuItem> get filteredItems {
    final base = isSearching
        ? searchMatches.map((m) => m.item).toList()
        : items.where((item) {
            if (activeCategoryId != 'cat-all' &&
                item.categoryId != activeCategoryId) {
              return false;
            }
            return true;
          }).toList();
    return base.where((item) {
      if (spicyOnly && !item.tags.contains('spicy')) return false;
      if (maxPrice > 0 && item.price > maxPrice) return false;
      return true;
    }).toList();
  }

  List<MenuItem> get favoriteItems =>
      items.where((m) => favorites.contains(m.id)).toList();

  MenuState copyWith({
    List<MenuCategory>? categories,
    List<MenuItem>? items,
    List<RecommendationItem>? recommendations,
    List<String>? favorites,
    String? activeCategoryId,
    bool? spicyOnly,
    double? maxPrice,
    String? searchQuery,
    bool? loading,
  }) =>
      MenuState(
        categories: categories ?? this.categories,
        items: items ?? this.items,
        recommendations: recommendations ?? this.recommendations,
        favorites: favorites ?? this.favorites,
        activeCategoryId: activeCategoryId ?? this.activeCategoryId,
        spicyOnly: spicyOnly ?? this.spicyOnly,
        maxPrice: maxPrice ?? this.maxPrice,
        searchQuery: searchQuery ?? this.searchQuery,
        loading: loading ?? this.loading,
      );
}

class MenuNotifier extends StateNotifier<MenuState> {
  MenuNotifier(this._repo, this._storage, this._ref)
      : super(
          const MenuState(
            categories: R7Seed.categories,
            items: R7Seed.menuItems,
            recommendations: [],
            favorites: ['item-r7-double-smash', 'item-truffle-mushroom'],
          ),
        ) {
    _init();
  }

  final MenuRepository _repo;
  final SecureStorageService _storage;
  final Ref _ref;

  Future<void> _init() async {
    final savedFavs = await _storage.readJsonList(_kFavoritesKey);
    if (savedFavs != null) {
      state = state.copyWith(favorites: savedFavs.map((e) => e.toString()).toList());
    }
    await loadMenu();
    await refreshRecommendations();
  }

  Future<void> loadMenu() async {
    state = state.copyWith(loading: true);
    final res = await _repo.fetchMenu();
    state = state.copyWith(
      categories: res.categories,
      items: res.items,
      loading: false,
    );
  }

  Future<void> refreshRecommendations({List<String> recentOrderIds = const []}) async {
    final prefs = _ref.read(authProvider).user.dietaryPrefs;
    final recs = await _repo.fetchHomeRecommendations(
      favorites: state.favorites,
      recentOrders: recentOrderIds,
      prefs: prefs,
    );
    state = state.copyWith(recommendations: recs);
  }

  void setCategory(String categoryId) {
    state = state.copyWith(activeCategoryId: categoryId);
  }

  void toggleSpicyOnly() {
    state = state.copyWith(spicyOnly: !state.spicyOnly);
  }

  void setSpicyOnly(bool val) {
    state = state.copyWith(spicyOnly: val);
  }

  void toggleUnder40() {
    state = state.copyWith(maxPrice: state.maxPrice == 40 ? 0 : 40);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void resetFilters() {
    state = state.copyWith(
      activeCategoryId: 'cat-all',
      spicyOnly: false,
      maxPrice: 0,
      searchQuery: '',
    );
  }

  void toggleFavorite(String itemId) {
    final exists = state.favorites.contains(itemId);
    final next = exists
        ? state.favorites.where((id) => id != itemId).toList()
        : [...state.favorites, itemId];
    state = state.copyWith(favorites: next);
    _storage.writeJson(_kFavoritesKey, next);
    refreshRecommendations();
  }

  void clearFavorites() {
    state = state.copyWith(favorites: const []);
    _storage.writeJson(_kFavoritesKey, const []);
  }
}

final menuProvider = StateNotifierProvider<MenuNotifier, MenuState>(
  (ref) => MenuNotifier(
    ref.watch(menuRepositoryProvider),
    ref.watch(secureStorageProvider),
    ref,
  ),
);
