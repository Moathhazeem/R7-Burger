import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/storage/secure_storage_service.dart';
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

List<String> _searchForms(String token) {
  if (const {'برجر', 'برغر', 'همبرجر', 'burger', 'burgers'}.contains(token)) {
    return const ['برجر', 'برغر', 'همبرجر', 'burger', 'burgers'];
  }
  return [token];
}

int _wordMatchQuality(String word, String query) {
  if (word == query) return 3;
  if (query.length >= 3 && word.startsWith(query)) return 2;
  if (query.length >= 4 && word.contains(query)) return 1;
  return 0;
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
    final qTokens = normQ.split(' ').where((e) => e.isNotEmpty).toList();
    final results = <SearchMatch>[];

    for (final item in items) {
      final cat = categories.where((c) => c.id == item.categoryId);
      final catAr = cat.isNotEmpty ? cat.first.nameAr : '';
      final catEn = cat.isNotEmpty ? cat.first.nameEn : '';
      final title = _normalizeArabic('${item.nameAr} ${item.nameEn}');
      final category = _normalizeArabic('$catAr $catEn');
      final tags = _normalizeArabic(item.tags.join(' '));
      final description = _normalizeArabic(item.descriptionAr);
      final modifiers = _normalizeArabic(
        item.modifiers.map((m) => '${m.nameAr} ${m.nameEn}').join(' '),
      );
      final fields = [title, category, tags, description, modifiers];

      var score = 0;
      var matchesAllTokens = true;
      for (final token in qTokens) {
        final forms = _searchForms(token);
        var matchingField = -1;
        var bestQuality = 0;
        for (var fieldIndex = 0; fieldIndex < fields.length; fieldIndex++) {
          final quality = forms
              .expand((form) => fields[fieldIndex]
                  .split(' ')
                  .map((word) => _wordMatchQuality(word, form)))
              .fold<int>(
                  0, (best, candidate) => candidate > best ? candidate : best);
          if (quality > 0) {
            matchingField = fieldIndex;
            bestQuality = quality;
            break;
          }
        }
        if (matchingField < 0) {
          matchesAllTokens = false;
          break;
        }
        score += switch (matchingField) {
          0 => 100,
          1 => 70,
          2 => 60,
          3 => 35,
          _ => 30,
        };
        score += bestQuality * 5;
      }
      if (!matchesAllTokens) continue;

      if (title.startsWith(normQ)) {
        score += 40;
      } else if (title.contains(normQ)) {
        score += 30;
      }
      results.add(SearchMatch(item: item, score: score, isCloseMatch: false));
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
  MenuNotifier(this._repo, this._storage)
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
  Future<void> _init() async {
    final savedFavs = await _storage.readJsonList(_kFavoritesKey);
    if (savedFavs != null) {
      state = state.copyWith(
          favorites: savedFavs.map((e) => e.toString()).toList());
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

  Future<void> refreshRecommendations(
      {List<String> recentOrderIds = const []}) async {
    final recs = await _repo.fetchHomeRecommendations(
      favorites: state.favorites,
      recentOrders: recentOrderIds,
      prefs: const [],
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
  ),
);
