enum SpiceLevel { mild, medium, hot, fire }

extension SpiceLevelX on SpiceLevel {
  String get labelAr => switch (this) {
        SpiceLevel.mild => 'عادي',
        SpiceLevel.medium => 'متوسط',
        SpiceLevel.hot => 'حار',
        SpiceLevel.fire => 'ناري',
      };

  static SpiceLevel fromJson(String? value) => switch (value) {
        'medium' => SpiceLevel.medium,
        'hot' => SpiceLevel.hot,
        'fire' => SpiceLevel.fire,
        _ => SpiceLevel.mild,
      };
}

class ModifierOption {
  const ModifierOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.price,
    required this.group,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final double price;
  final String group; // addon | exclusion | sauce | size

  factory ModifierOption.fromJson(Map<String, dynamic> json) => ModifierOption(
        id: json['id'] as String? ?? '',
        nameAr: json['nameAr'] as String? ?? '',
        nameEn: json['nameEn'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        group: json['group'] as String? ?? 'addon',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'price': price,
        'group': group,
      };
}

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.sortOrder,
  });

  final String id;
  final String slug;
  final String nameAr;
  final String nameEn;
  final int sortOrder;

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        id: json['id'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        nameAr: json['nameAr'] as String? ?? '',
        nameEn: json['nameEn'] as String? ?? '',
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.price,
    this.originalPrice,
    required this.calories,
    required this.prepMinutes,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.tags,
    required this.allergens,
    required this.available,
    this.isFeatured = false,
    this.isFlashOffer = false,
    required this.comboUpsellIds,
    required this.timeAffinity,
    required this.modifiers,
  });

  final String id;
  final String categoryId;
  final String slug;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final double price;
  final double? originalPrice;
  final int calories;
  final int prepMinutes;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<String> tags;
  final List<String> allergens;
  final bool available;
  final bool isFeatured;
  final bool isFlashOffer;
  final List<String> comboUpsellIds;
  final List<String> timeAffinity;
  final List<ModifierOption> modifiers;

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        nameAr: json['nameAr'] as String? ?? '',
        nameEn: json['nameEn'] as String? ?? '',
        descriptionAr: json['descriptionAr'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        originalPrice: (json['originalPrice'] as num?)?.toDouble(),
        calories: (json['calories'] as num?)?.toInt() ?? 0,
        prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 12,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        imageUrl: json['imageUrl'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        allergens: (json['allergens'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        available: json['available'] as bool? ?? true,
        isFeatured: json['isFeatured'] as bool? ?? false,
        isFlashOffer: json['isFlashOffer'] as bool? ?? false,
        comboUpsellIds: (json['comboUpsellIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        timeAffinity: (json['timeAffinity'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        modifiers: (json['modifiers'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ModifierOption.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'slug': slug,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'descriptionAr': descriptionAr,
        'price': price,
        if (originalPrice != null) 'originalPrice': originalPrice,
        'calories': calories,
        'prepMinutes': prepMinutes,
        'rating': rating,
        'reviewCount': reviewCount,
        'imageUrl': imageUrl,
        'tags': tags,
        'allergens': allergens,
        'available': available,
        'isFeatured': isFeatured,
        'isFlashOffer': isFlashOffer,
        'comboUpsellIds': comboUpsellIds,
        'timeAffinity': timeAffinity,
        'modifiers': modifiers.map((m) => m.toJson()).toList(),
      };
}

class RecommendationItem {
  const RecommendationItem({
    required this.item,
    required this.score,
    required this.reasonAr,
    required this.strategy,
  });

  final MenuItem item;
  final double score;
  final String reasonAr;
  final String strategy;

  factory RecommendationItem.fromJson(Map<String, dynamic> json) =>
      RecommendationItem(
        item: MenuItem.fromJson(json['item'] as Map<String, dynamic>),
        score: (json['score'] as num?)?.toDouble() ?? 0,
        reasonAr: json['reasonAr'] as String? ?? 'مقترح لك من R7 Burger',
        strategy: json['strategy'] as String? ?? 'trending',
      );
}
