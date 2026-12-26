import { prisma } from '../src/db/prisma.ts';
import { CATEGORIES, COUPONS, MENU_ITEMS } from '../src/shared/catalog.ts';

try {
  const categories = new Map<string, string>();
  for (const category of CATEGORIES.filter((item) => item.slug !== 'all')) {
    const row = await prisma.categories.upsert({
      where: { slug: category.slug },
      create: { slug: category.slug, name_ar: category.nameAr, name_en: category.nameEn, sort_order: category.sortOrder },
      update: { name_ar: category.nameAr, name_en: category.nameEn, sort_order: category.sortOrder, is_active: true },
    });
    categories.set(category.id, row.id);
  }

  for (const item of MENU_ITEMS) {
    const categoryId = categories.get(item.categoryId);
    if (!categoryId) throw new Error(`Missing category for menu item ${item.slug}`);
    const row = await prisma.menu_items.upsert({
      where: { slug: item.slug },
      create: {
        category_id: categoryId, slug: item.slug, name_ar: item.nameAr, name_en: item.nameEn,
        description_ar: item.descriptionAr, price: item.price, original_price: item.originalPrice,
        calories: item.calories, prep_minutes: item.prepMinutes, rating: item.rating, review_count: item.reviewCount,
        image_url: item.imageUrl, tags: item.tags, allergens: item.allergens, time_affinity: item.timeAffinity,
        combo_upsell_ids: [], is_featured: Boolean(item.isFeatured), is_flash_offer: Boolean(item.isFlashOffer), available: item.available,
      },
      update: {
        category_id: categoryId, name_ar: item.nameAr, name_en: item.nameEn, description_ar: item.descriptionAr,
        price: item.price, original_price: item.originalPrice, calories: item.calories, prep_minutes: item.prepMinutes,
        rating: item.rating, review_count: item.reviewCount, image_url: item.imageUrl, tags: item.tags,
        allergens: item.allergens, time_affinity: item.timeAffinity, is_featured: Boolean(item.isFeatured),
        is_flash_offer: Boolean(item.isFlashOffer), available: item.available,
      },
    });
    await prisma.item_modifiers.deleteMany({ where: { menu_item_id: row.id } });
    if (item.modifiers.length) {
      await prisma.item_modifiers.createMany({ data: item.modifiers.map((modifier) => ({
        menu_item_id: row.id,
        modifier_group: modifier.group,
        name_ar: modifier.nameAr,
        name_en: modifier.nameEn,
        price: modifier.price,
      })) });
    }
  }

  for (const coupon of COUPONS) {
    await prisma.coupons.upsert({
      where: { code: coupon.code },
      create: {
        code: coupon.code, title_ar: coupon.titleAr, description_ar: coupon.descriptionAr,
        discount_type: coupon.discountType, value: coupon.value, min_order: coupon.minOrder,
        max_discount: coupon.maxDiscount, expires_at: new Date(`${coupon.expiresAt}T23:59:59.000Z`), is_active: coupon.active,
      },
      update: {
        title_ar: coupon.titleAr, description_ar: coupon.descriptionAr, discount_type: coupon.discountType,
        value: coupon.value, min_order: coupon.minOrder, max_discount: coupon.maxDiscount,
        expires_at: new Date(`${coupon.expiresAt}T23:59:59.000Z`), is_active: coupon.active,
      },
    });
  }
  console.log(`Seeded ${MENU_ITEMS.length} menu items, ${CATEGORIES.length - 1} categories, and ${COUPONS.length} coupons.`);
} finally {
  await prisma.$disconnect();
}
