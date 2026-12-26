import '../../features/auth/models/user_models.dart';
import '../../features/cart/models/cart_models.dart';
import '../../features/menu/models/menu_models.dart';
import '../../features/orders/models/order_models.dart';

class R7TermsSection {
  const R7TermsSection({required this.title, required this.body});
  final String title;
  final String body;
}

class R7Seed {
  R7Seed._();

  static const String localLogoAsset = 'assets/images/download_89e9b4da.jpg';

  static const Map<String, String> localImageFallbacks = {
    'download_89e9b4da.jpg': localLogoAsset,
    'r7_hero_smash_burger_1798213084513.jpg':
        'assets/images/r7_hero_smash_burger_1798213084513.jpg',
    'r7_crispy_chicken_burger_1798213084014.jpg':
        'assets/images/r7_crispy_chicken_burger_1798213084014.jpg',
    'r7_truffle_mushroom_burger_1798213085638.jpg':
        'assets/images/r7_truffle_mushroom_burger_1798213085638.jpg',
    'r7_loaded_fries_combo_1798213084175.jpg':
        'assets/images/r7_loaded_fries_combo_1798213084175.jpg',
    'r7_spicy_wings_box_1798213085349.jpg':
        'assets/images/r7_spicy_wings_box_1798213085349.jpg',
    'r7_milkshake_dessert_1798213085413.jpg':
        'assets/images/r7_milkshake_dessert_1798213085413.jpg',
  };

  /// Returns a guaranteed bundled local asset path matching [rawUrl] if one exists.
  static String? resolveLocalAsset(String rawUrl, {bool isLogo = false}) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return isLogo ? localLogoAsset : null;
    }
    if (trimmed.startsWith('assets/')) {
      return trimmed;
    }
    final cleanPath = trimmed.split('?').first.split('#').first;
    final slashIndex = cleanPath.lastIndexOf('/');
    final fileName = slashIndex >= 0 ? cleanPath.substring(slashIndex + 1) : cleanPath;
    final matched = localImageFallbacks[fileName];
    if (matched != null) return matched;
    return isLogo ? localLogoAsset : null;
  }

  /// Picks a sensible bundled local asset for a menu item when its API image URL is missing.
  static String fallbackAssetForItem(MenuItem item) {
    final direct = resolveLocalAsset(item.imageUrl);
    if (direct != null) return direct;
    if (item.categoryId == 'cat-chicken') {
      return 'assets/images/r7_crispy_chicken_burger_1798213084014.jpg';
    }
    if (item.categoryId == 'cat-drinks') {
      return 'assets/images/r7_milkshake_dessert_1798213085413.jpg';
    }
    if (item.categoryId == 'cat-sides') {
      return 'assets/images/r7_loaded_fries_combo_1798213084175.jpg';
    }
    return 'assets/images/r7_hero_smash_burger_1798213084513.jpg';
  }

  static const List<MenuCategory> categories = [
    MenuCategory(id: 'cat-all', slug: 'all', nameAr: 'الكل', nameEn: 'All', sortOrder: 0),
    MenuCategory(id: 'cat-smash', slug: 'smash', nameAr: 'سماش برجر', nameEn: 'Smash Burgers', sortOrder: 1),
    MenuCategory(id: 'cat-chicken', slug: 'chicken', nameAr: 'دجاج مقرمش', nameEn: 'Crispy Chicken', sortOrder: 2),
    MenuCategory(id: 'cat-combos', slug: 'combos', nameAr: 'وجبات التوفير', nameEn: 'Value Combos', sortOrder: 3),
    MenuCategory(id: 'cat-sides', slug: 'sides', nameAr: 'مقبلات وأجنحة', nameEn: 'Sides & Wings', sortOrder: 4),
    MenuCategory(id: 'cat-drinks', slug: 'drinks', nameAr: 'شيك وحلويات', nameEn: 'Shakes & Sweets', sortOrder: 5),
  ];

  static const List<ModifierOption> _burgerMods = [
    ModifierOption(id: 'mod-patty', nameAr: 'شريحة لحم أنجوس إضافية', nameEn: 'Extra Angus Patty', price: 12, group: 'addon'),
    ModifierOption(id: 'mod-cheddar', nameAr: 'جبنة شيدر معتّقة مزدوجة', nameEn: 'Double Aged Cheddar', price: 5, group: 'addon'),
    ModifierOption(id: 'mod-bacon', nameAr: 'بيكون بقري مدخن', nameEn: 'Smoked Beef Bacon', price: 8, group: 'addon'),
    ModifierOption(id: 'mod-jalapeno', nameAr: 'هالبينو طازج', nameEn: 'Fresh Jalapeños', price: 3, group: 'addon'),
    ModifierOption(id: 'mod-r7-sauce', nameAr: 'صوص R7 المدخن الإضافي', nameEn: 'Extra R7 Smoky Sauce', price: 4, group: 'sauce'),
    ModifierOption(id: 'mod-truffle-sauce', nameAr: 'صوص ترافل كريمي', nameEn: 'Truffle Cream Sauce', price: 6, group: 'sauce'),
    ModifierOption(id: 'mod-no-onion', nameAr: 'بدون بصل', nameEn: 'No Onions', price: 0, group: 'exclusion'),
    ModifierOption(id: 'mod-no-pickle', nameAr: 'بدون مخلل', nameEn: 'No Pickles', price: 0, group: 'exclusion'),
    ModifierOption(id: 'mod-lettuce-wrap', nameAr: 'خبز خس قليل الكارب', nameEn: 'Lettuce Wrap (Low Carb)', price: 0, group: 'size'),
  ];

  static const List<ModifierOption> _chickenMods = [
    ModifierOption(id: 'mod-ch-cheese', nameAr: 'شريحة جبنة شيدر', nameEn: 'Cheddar Slice', price: 4, group: 'addon'),
    ModifierOption(id: 'mod-ch-slaw', nameAr: 'إضافة كولسلو بنفسجي', nameEn: 'Extra Purple Slaw', price: 3, group: 'addon'),
    ModifierOption(id: 'mod-ch-paprika', nameAr: 'صوص بابريكا مدخن', nameEn: 'Smoky Paprika Aioli', price: 4, group: 'sauce'),
    ModifierOption(id: 'mod-ch-ranch', nameAr: 'صوص رانش بالثوم', nameEn: 'Garlic Ranch Dip', price: 4, group: 'sauce'),
    ModifierOption(id: 'mod-ch-no-jal', nameAr: 'بدون هالبينو', nameEn: 'No Jalapeños', price: 0, group: 'exclusion'),
  ];

  static const List<ModifierOption> _sideMods = [
    ModifierOption(id: 'mod-side-cheese', nameAr: 'تغطية جبنة شيدر دافئة', nameEn: 'Hot Cheddar Drizzle', price: 5, group: 'addon'),
    ModifierOption(id: 'mod-side-ranch', nameAr: 'ديب رانش بالثوم', nameEn: 'Garlic Ranch Dip', price: 4, group: 'sauce'),
    ModifierOption(id: 'mod-side-r7', nameAr: 'ديب R7 الحار', nameEn: 'Spicy R7 Dip', price: 4, group: 'sauce'),
    ModifierOption(id: 'mod-side-no-jal', nameAr: 'بدون هالبينو', nameEn: 'No Jalapeños', price: 0, group: 'exclusion'),
  ];

  static const List<MenuItem> menuItems = [
    MenuItem(
      id: 'item-r7-double-smash',
      categoryId: 'cat-smash',
      slug: 'r7-double-smash',
      nameAr: 'دبل سماش R7 الأصلي',
      nameEn: 'Original R7 Double Smash',
      descriptionAr: 'شريحتا لحم أنجوس طازج مشوي بحواف مقرمشة، جبنة شيدر معتّقة ذائبة، بصل مكرمل، مخلل البيت وصوص R7 المدخن في خبز بريوش محمّص بالزبدة.',
      price: 42,
      originalPrice: 48,
      calories: 790,
      prepMinutes: 14,
      rating: 4.9,
      reviewCount: 418,
      imageUrl: 'assets/images/r7_hero_smash_burger_1798213084513.jpg',
      tags: ['beef', 'bestseller', 'halal'],
      allergens: ['قمح', 'حليب', 'بيض', 'خردل'],
      available: true,
      isFeatured: true,
      isFlashOffer: true,
      comboUpsellIds: ['item-loaded-fries', 'item-salted-caramel-shake', 'item-honey-wings'],
      timeAffinity: ['lunch', 'dinner', 'latenight'],
      modifiers: _burgerMods,
    ),
    MenuItem(
      id: 'item-crispy-fire-chicken',
      categoryId: 'cat-chicken',
      slug: 'crispy-fire-chicken',
      nameAr: 'كرسبي فاير تشيكن',
      nameEn: 'Crispy Fire Chicken',
      descriptionAr: 'صدر دجاج متبل بالبترميلك ومقلي بقرمشة ذهبية مضاعفة مع كولسلو بنفسجي، هالبينو طازج وأيولي البابريكا المدخن.',
      price: 36,
      calories: 680,
      prepMinutes: 12,
      rating: 4.8,
      reviewCount: 312,
      imageUrl: 'assets/images/r7_crispy_chicken_burger_1798213084014.jpg',
      tags: ['chicken', 'spicy', 'bestseller', 'halal'],
      allergens: ['قمح', 'حليب', 'بيض'],
      available: true,
      isFeatured: true,
      comboUpsellIds: ['item-loaded-fries', 'item-salted-caramel-shake'],
      timeAffinity: ['lunch', 'dinner'],
      modifiers: _chickenMods,
    ),
    MenuItem(
      id: 'item-truffle-mushroom',
      categoryId: 'cat-smash',
      slug: 'truffle-mushroom-beef',
      nameAr: 'ترافل مشروم سويسري',
      nameEn: 'Truffle Mushroom Swiss',
      descriptionAr: 'قطعة لحم فاخرة مشوية على اللهب مع جبنة سويسرية بيضاء، فطر بري محمّص بصوص الترافل الكريمي وبصل مقرمش.',
      price: 49,
      calories: 820,
      prepMinutes: 16,
      rating: 4.9,
      reviewCount: 204,
      imageUrl: 'assets/images/r7_truffle_mushroom_burger_1798213085638.jpg',
      tags: ['beef', 'gourmet', 'halal'],
      allergens: ['قمح', 'حليب', 'بيض'],
      available: true,
      isFeatured: true,
      comboUpsellIds: ['item-loaded-fries', 'item-salted-caramel-shake'],
      timeAffinity: ['dinner', 'latenight'],
      modifiers: _burgerMods,
    ),
    MenuItem(
      id: 'item-loaded-fries',
      categoryId: 'cat-sides',
      slug: 'r7-loaded-cheddar-fries',
      nameAr: 'فرايز R7 المحمّلة بالشيدر',
      nameEn: 'R7 Loaded Cheddar Fries',
      descriptionAr: 'بطاطس ذهبية بقشرتها مغطاة بصوص الشيدر الدافئ، قطع اللحم المدخن المكرملة، شرائح الهالبينو مع ديب R7 الأحمر.',
      price: 24,
      calories: 540,
      prepMinutes: 8,
      rating: 4.8,
      reviewCount: 289,
      imageUrl: 'assets/images/r7_loaded_fries_combo_1798213084175.jpg',
      tags: ['sides', 'spicy', 'bestseller', 'halal'],
      allergens: ['حليب'],
      available: true,
      comboUpsellIds: ['item-r7-double-smash', 'item-salted-caramel-shake'],
      timeAffinity: ['lunch', 'dinner', 'latenight'],
      modifiers: _sideMods,
    ),
    MenuItem(
      id: 'item-honey-wings',
      categoryId: 'cat-sides',
      slug: 'fiery-honey-wings',
      nameAr: 'أجنحة تشيلي عسل مقرمشة (8 قطع)',
      nameEn: 'Fiery Honey-Chili Wings (8 pcs)',
      descriptionAr: 'أجنحة دجاج مقرمشة مغطاة بصلصة الفلفل الحار والعسل الطبيعي مع سمسم محمّص وبصل أخضر وديب رانش بارد.',
      price: 32,
      originalPrice: 38,
      calories: 610,
      prepMinutes: 13,
      rating: 4.7,
      reviewCount: 176,
      imageUrl: 'assets/images/r7_spicy_wings_box_1798213085349.jpg',
      tags: ['chicken', 'spicy', 'sides', 'halal'],
      allergens: ['سمسم', 'حليب'],
      available: true,
      isFlashOffer: true,
      comboUpsellIds: ['item-loaded-fries', 'item-salted-caramel-shake'],
      timeAffinity: ['dinner', 'latenight'],
      modifiers: _sideMods,
    ),
    MenuItem(
      id: 'item-salted-caramel-shake',
      categoryId: 'cat-drinks',
      slug: 'salted-caramel-cocoa-shake',
      nameAr: 'ميلك شيك كراميل مملح وكاكاو',
      nameEn: 'Salted Caramel & Cocoa Shake',
      descriptionAr: 'شيك كثيف محضّر من آيس كريم الفانيلا الطبيعي، شوكولاتة داكنة، كراميل مملح، كريمة مخفوقة وبسكويت كاكاو مجروش.',
      price: 22,
      calories: 460,
      prepMinutes: 5,
      rating: 4.9,
      reviewCount: 194,
      imageUrl: 'assets/images/r7_milkshake_dessert_1798213085413.jpg',
      tags: ['sweet', 'vegetarian', 'drinks'],
      allergens: ['حليب', 'قمح'],
      available: true,
      comboUpsellIds: ['item-r7-double-smash', 'item-loaded-fries'],
      timeAffinity: ['lunch', 'dinner', 'latenight'],
      modifiers: [
        ModifierOption(id: 'mod-extra-cream', nameAr: 'كريمة مخفوقة إضافية', nameEn: 'Extra Whipped Cream', price: 3, group: 'addon'),
        ModifierOption(id: 'mod-less-sugar', nameAr: 'سكر أقل', nameEn: 'Less Sugar', price: 0, group: 'exclusion'),
      ],
    ),
    MenuItem(
      id: 'item-night-combo',
      categoryId: 'cat-combos',
      slug: 'r7-night-smash-combo',
      nameAr: 'كومبو السهرة لشخصين',
      nameEn: 'R7 Duo Night Combo',
      descriptionAr: 'دبل سماش R7 + كرسبي فاير تشيكن + فرايز محمّلة بالشيدر + 2 ميلك شيك كراميل مملح بسعر توفير خاص.',
      price: 98,
      originalPrice: 124,
      calories: 1920,
      prepMinutes: 18,
      rating: 5.0,
      reviewCount: 163,
      imageUrl: 'assets/images/r7_hero_smash_burger_1798213084513.jpg',
      tags: ['combo', 'bestseller', 'beef', 'chicken', 'halal'],
      allergens: ['قمح', 'حليب', 'بيض', 'خردل'],
      available: true,
      isFeatured: true,
      isFlashOffer: true,
      comboUpsellIds: ['item-honey-wings'],
      timeAffinity: ['dinner', 'latenight'],
      modifiers: [
        ModifierOption(id: 'mod-patty', nameAr: 'شريحة لحم أنجوس إضافية', nameEn: 'Extra Angus Patty', price: 12, group: 'addon'),
        ModifierOption(id: 'mod-cheddar', nameAr: 'جبنة شيدر معتّقة مزدوجة', nameEn: 'Double Aged Cheddar', price: 5, group: 'addon'),
        ModifierOption(id: 'mod-bacon', nameAr: 'بيكون بقري مدخن', nameEn: 'Smoked Beef Bacon', price: 8, group: 'addon'),
        ModifierOption(id: 'mod-jalapeno', nameAr: 'هالبينو طازج', nameEn: 'Fresh Jalapeños', price: 3, group: 'addon'),
        ModifierOption(id: 'mod-r7-sauce', nameAr: 'صوص R7 المدخن الإضافي', nameEn: 'Extra R7 Smoky Sauce', price: 4, group: 'sauce'),
        ModifierOption(id: 'mod-truffle-sauce', nameAr: 'صوص ترافل كريمي', nameEn: 'Truffle Cream Sauce', price: 6, group: 'sauce'),
      ],
    ),
    MenuItem(
      id: 'item-triple-cheese-combo',
      categoryId: 'cat-combos',
      slug: 'triple-cheese-solo-combo',
      nameAr: 'كومبو الترافل الفردي',
      nameEn: 'Truffle Solo Combo',
      descriptionAr: 'ترافل مشروم سويسري + بطاطس محمّلة بالشيدر حجم وسط + مشروب بارد من اختيارك أو شيك صغير.',
      price: 68,
      originalPrice: 79,
      calories: 1280,
      prepMinutes: 15,
      rating: 4.8,
      reviewCount: 129,
      imageUrl: 'assets/images/r7_truffle_mushroom_burger_1798213085638.jpg',
      tags: ['combo', 'beef', 'gourmet', 'halal'],
      allergens: ['قمح', 'حليب', 'بيض'],
      available: true,
      comboUpsellIds: ['item-honey-wings', 'item-salted-caramel-shake'],
      timeAffinity: ['lunch', 'dinner'],
      modifiers: [
        ModifierOption(id: 'mod-patty', nameAr: 'شريحة لحم أنجوس إضافية', nameEn: 'Extra Angus Patty', price: 12, group: 'addon'),
        ModifierOption(id: 'mod-cheddar', nameAr: 'جبنة شيدر معتّقة مزدوجة', nameEn: 'Double Aged Cheddar', price: 5, group: 'addon'),
        ModifierOption(id: 'mod-bacon', nameAr: 'بيكون بقري مدخن', nameEn: 'Smoked Beef Bacon', price: 8, group: 'addon'),
        ModifierOption(id: 'mod-jalapeno', nameAr: 'هالبينو طازج', nameEn: 'Fresh Jalapeños', price: 3, group: 'addon'),
        ModifierOption(id: 'mod-r7-sauce', nameAr: 'صوص R7 المدخن الإضافي', nameEn: 'Extra R7 Smoky Sauce', price: 4, group: 'sauce'),
        ModifierOption(id: 'mod-truffle-sauce', nameAr: 'صوص ترافل كريمي', nameEn: 'Truffle Cream Sauce', price: 6, group: 'sauce'),
      ],
    ),
    MenuItem(
      id: 'item-wings-feast-combo',
      categoryId: 'cat-combos',
      slug: 'crispy-wings-party-box',
      nameAr: 'بوكس الجمعة المقرمش',
      nameEn: 'Crispy Wings & Burger Box',
      descriptionAr: 'برجر كرسبي فاير تشيكن + 8 قطع أجنحة تشيلي عسل + فرايز شيدر كبيرة مع صوصين رانش وR7.',
      price: 78,
      originalPrice: 92,
      calories: 1640,
      prepMinutes: 17,
      rating: 4.9,
      reviewCount: 108,
      imageUrl: 'assets/images/r7_spicy_wings_box_1798213085349.jpg',
      tags: ['combo', 'chicken', 'spicy', 'halal'],
      allergens: ['قمح', 'حليب', 'سمسم', 'بيض'],
      available: true,
      comboUpsellIds: ['item-salted-caramel-shake'],
      timeAffinity: ['lunch', 'dinner', 'latenight'],
      modifiers: _chickenMods,
    ),
  ];

  static const List<Coupon> coupons = [
    Coupon(
      code: 'R7WELCOME',
      titleAr: 'خصم 20% لأول طلب',
      descriptionAr: 'استمتع بخصم 20% (حتى ₪35) على طلبك الأول فوق ₪50.',
      discountType: 'percent',
      value: 20,
      minOrder: 50,
      maxDiscount: 35,
      expiresAt: '2027-06-30',
      active: true,
    ),
    Coupon(
      code: 'FREEDEL',
      titleAr: 'توصيل مجاني',
      descriptionAr: 'توصيل مجاني لجميع الطلبات فوق ₪45 في نابلس.',
      discountType: 'free_delivery',
      value: 12,
      minOrder: 45,
      expiresAt: '2027-06-30',
      active: true,
    ),
    Coupon(
      code: 'R7COMBO15',
      titleAr: 'وفر ₪15 على الكومبو',
      descriptionAr: 'خصم ثابت ₪15 للطلبات التي تتجاوز ₪85.',
      discountType: 'fixed',
      value: 15,
      minOrder: 85,
      expiresAt: '2027-06-30',
      active: true,
    ),
    Coupon(
      code: 'NIGHT20',
      titleAr: 'عرض السهرة',
      descriptionAr: 'خصم 15% على وجبات السهرة فوق ₪60.',
      discountType: 'percent',
      value: 15,
      minOrder: 60,
      maxDiscount: 30,
      expiresAt: '2027-06-30',
      active: true,
    ),
  ];

  static const List<DeliveryAddress> defaultAddresses = [
    DeliveryAddress(
      id: 'addr-home',
      labelAr: 'المنزل — رفيديا',
      city: 'نابلس',
      street: 'شارع رفيديا الرئيسي، قرب دوار الأكاديمية',
      building: 'عمارة النور 14',
      floor: 'الطابق الثالث، شقة 7',
      notes: 'الرجاء الاتصال عند البوابة الرئيسية',
      lat: 32.2228,
      lng: 35.2396,
      isDefault: true,
    ),
    DeliveryAddress(
      id: 'addr-work',
      labelAr: 'المكتب — شارع سفيان',
      city: 'نابلس',
      street: 'شارع سفيان الرئيسي، برج الأعمال',
      building: 'مبنى 22',
      floor: 'الطابق السادس',
      notes: 'التسليم في الاستقبال الأرضي',
      lat: 32.2218,
      lng: 35.2602,
    ),
  ];

  static const List<AppNotification> defaultNotifications = [
    AppNotification(
      id: 'notif-1',
      titleAr: 'خصم السهرة جاهز لك',
      bodyAr: 'استخدم الكوبون R7WELCOME واحصل على خصم 20% على طلبك القادم.',
      createdAt: 'منذ 12 دقيقة',
      read: false,
      type: 'offer',
    ),
    AppNotification(
      id: 'notif-2',
      titleAr: 'توصية ذكية لهذا المساء',
      bodyAr: 'بناءً على طلباتك السابقة، نقترح عليك كومبو السهرة مع فرايز الشيدر.',
      createdAt: 'منذ ساعة',
      read: false,
      type: 'ai',
    ),
    AppNotification(
      id: 'notif-3',
      titleAr: 'تم توصيل طلبك R7-1041',
      bodyAr: 'شكراً لتقييمك الرائع! كسبت 45 نقطة ولاء جديدة.',
      createdAt: 'الأمس',
      read: true,
      type: 'order',
      orderId: 'ord-r7-1041',
    ),
  ];

  static List<OrderModel> initialPastOrders() => [
        OrderModel(
          id: 'ord-r7-1041',
          orderNumber: 'R7-1041',
          status: OrderStatus.delivered,
          items: [
            CartItem(
              uid: 'seed-item-1',
              menuItem: menuItems[0],
              quantity: 1,
              spiceLevel: SpiceLevel.medium,
              selectedModifiers: const [],
              kitchenNote: 'خبز محمّص زيادة',
              unitTotal: menuItems[0].price,
            ),
            CartItem(
              uid: 'seed-item-2',
              menuItem: menuItems[3],
              quantity: 1,
              spiceLevel: SpiceLevel.hot,
              selectedModifiers: const [],
              kitchenNote: '',
              unitTotal: menuItems[3].price,
            ),
          ],
          address: defaultAddresses[0],
          paymentMethod: PaymentMethod.cash,
          subtotal: 66,
          discount: 0,
          deliveryFee: 12,
          total: 78,
          etaMinutes: 0,
          driverName: 'أحمد أبو عيشة',
          driverPhone: '+970 59 712 4408',
          createdAt: '2026-12-20T19:30:00.000Z',
          timeline: const [
            OrderTimelineStep(status: OrderStatus.confirmed, titleAr: 'تم تأكيد الطلب وإرساله للمطبخ', timestamp: '07:30', completed: true),
            OrderTimelineStep(status: OrderStatus.preparing, titleAr: 'قيد التحضير على الشواية', timestamp: '07:33', completed: true),
            OrderTimelineStep(status: OrderStatus.outForDelivery, titleAr: 'خرج مع المندوب', timestamp: '07:45', completed: true),
            OrderTimelineStep(status: OrderStatus.delivered, titleAr: 'تم التوصيل بنجاح', timestamp: '07:58', completed: true),
          ],
        ),
      ];

  static const List<String> cancelReasons = [
    'تأخر وقت التحضير أكثر من المتوقع',
    'أريد تعديل الأصناف أو الإضافات في الطلب',
    'أدخلت عنوان توصيل خاطئ',
    'تم الطلب عن طريق الخطأ',
    'سبب آخر',
  ];

  static const List<R7TermsSection> termsSections = [
    R7TermsSection(
      title: '1. الطلبات والأسعار',
      body: 'جميع أسعار الوجبات والإضافات في مطعم R7 Burger & Maxecani معروضة بعملة الشيكل (₪) وتشمل ضريبة القيمة المضافة. قد تختلف رسوم التوصيل حسب المنطقة وتظهر واضحة قبل تأكيد الطلب.',
    ),
    R7TermsSection(
      title: '2. التوصيل والوقت المتوقع',
      body: 'نلتزم بتحضير الطلبات طازجة وتوصيلها خلال 25 إلى 40 دقيقة في الظروف الاعتيادية داخل مدينة نابلس. في أوقات الذروة أو الأحوال الجوية قد يمتد الوقت قليلاً، ويمكنك متابعة موقع المندوب مباشرة من التطبيق.',
    ),
    R7TermsSection(
      title: '3. سياسة الإلغاء والتعديل',
      body: 'يمكنك إلغاء الطلب مجاناً مع ذكر السبب قبل خروجه مع المندوب. بعد بدء التوصيل لا يمكن إلغاء الطلب لضمان سلامة وجودة الطعام الطازج.',
    ),
    R7TermsSection(
      title: '4. مكونات الطعام والحساسية',
      body: 'تحتوي بعض وجباتنا على القمح (الجلوتين)، الحليب، البيض، السمسم، أو الخردل. يرجى مراجعة قائمة مسببات الحساسية لكل وجبة وكتابة أي ملاحظة خاصة للمطبخ قبل الإضافة للسلة.',
    ),
    R7TermsSection(
      title: '5. الكوبونات ونقاط الولاء',
      body: 'لا يمكن جمع أكثر من كوبون خصم في الطلب الواحد، وتخضع كل قسيمة لحد أدنى وتاريخ صلاحية. تُكتسب نقاط الولاء تلقائياً بعد تأكيد الطلب وتقييمه.',
    ),
    R7TermsSection(
      title: '6. الخصوصية وحماية البيانات',
      body: 'تُستخدم بياناتك (الاسم، البريد الإلكتروني، رقم الجوال، والعناوين) حصراً لتجهيز وتوصيل طلباتك وتحسين تجربة التوصيات داخل التطبيق، ولا يتم مشاركتها مع أي جهة خارجية لأغراض تسويقية.',
    ),
  ];
}
