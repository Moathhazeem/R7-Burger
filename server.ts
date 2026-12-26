import 'dotenv/config';
import express, { type NextFunction, type Request, type Response } from 'express';
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import { GoogleGenAI } from '@google/genai';
import { Prisma, type order_status as OrderStatus } from '@prisma/client';
import { prisma } from './src/db/prisma.ts';
import type { AiActionChip, Coupon, MenuItem, Order, RecommendationItem } from './src/types.ts';

const app = express();
app.use(express.json({ limit: '1mb' }));
const ai = process.env.GEMINI_API_KEY ? new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY }) : null;
const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const baseDeliveryFee = 12;
const freeDeliveryThreshold = 120;

type AsyncHandler = (req: Request, res: Response, next: NextFunction) => Promise<unknown>;
const route = (handler: AsyncHandler) => (req: Request, res: Response, next: NextFunction) => {
  void handler(req, res, next).catch(next);
};
const asRecord = (value: unknown): Record<string, unknown> =>
  value && typeof value === 'object' && !Array.isArray(value) ? value as Record<string, unknown> : {};
const text = (value: unknown, max = 500) => typeof value === 'string' ? value.trim().slice(0, max) : '';
const numeric = (value: unknown) => typeof value === 'number' && Number.isFinite(value) ? value : Number.NaN;
const safeError = (_error: unknown, _req: Request, res: Response, _next: NextFunction) => {
  console.error('Request failed', _error instanceof Error ? _error.message : 'Unknown error');
  if (res.headersSent) return;
  res.status(500).json({ error: 'The request could not be completed. Please try again.' });
};

function mapMenuItem(row: any): MenuItem {
  return {
    id: row.id,
    categoryId: row.category_id,
    slug: row.slug,
    nameAr: row.name_ar,
    nameEn: row.name_en,
    descriptionAr: row.description_ar,
    price: Number(row.price),
    originalPrice: row.original_price == null ? undefined : Number(row.original_price),
    calories: row.calories ?? 0,
    prepMinutes: row.prep_minutes,
    rating: Number(row.rating),
    reviewCount: row.review_count,
    imageUrl: row.image_url ?? '',
    tags: row.tags,
    allergens: row.allergens,
    available: row.available,
    isFeatured: row.is_featured,
    isFlashOffer: row.is_flash_offer,
    comboUpsellIds: row.combo_upsell_ids,
    timeAffinity: row.time_affinity,
    modifiers: row.item_modifiers.map((modifier: any) => ({
      id: modifier.id,
      nameAr: modifier.name_ar,
      nameEn: modifier.name_en,
      price: Number(modifier.price),
      group: modifier.modifier_group,
    })),
  };
}

function mapCoupon(row: any): Coupon {
  return {
    code: row.code,
    titleAr: row.title_ar,
    descriptionAr: row.description_ar,
    discountType: row.discount_type,
    value: Number(row.value),
    minOrder: Number(row.min_order),
    maxDiscount: row.max_discount == null ? undefined : Number(row.max_discount),
    expiresAt: row.expires_at.toISOString(),
    active: row.is_active && row.expires_at > new Date(),
  };
}

const menuInclude = { item_modifiers: { orderBy: { name_en: 'asc' as const } } };

function validateCoupon(coupon: Coupon | undefined, subtotal: number) {
  if (!coupon || !coupon.active) {
    return { valid: false, discount: 0, freeDelivery: false, messageAr: 'رمز الكوبون غير صالح أو منتهي الصلاحية.' };
  }
  if (subtotal < coupon.minOrder) {
    return {
      valid: false, coupon, discount: 0, freeDelivery: false,
      messageAr: `الحد الأدنى لتفعيل ${coupon.code} هو ₪${coupon.minOrder}. أضف ₪${(coupon.minOrder - subtotal).toFixed(0)} أخرى.`,
    };
  }
  if (coupon.discountType === 'free_delivery') {
    return { valid: true, coupon, discount: 0, freeDelivery: true, messageAr: `تم تفعيل التوصيل المجاني (${coupon.code})!` };
  }
  const raw = coupon.discountType === 'percent' ? subtotal * coupon.value / 100 : coupon.value;
  const discount = Math.min(subtotal, Math.round(Math.min(raw, coupon.maxDiscount ?? raw) * 100) / 100);
  return { valid: true, coupon, discount, freeDelivery: false, messageAr: `تم تطبيق خصم ₪${discount.toFixed(0)} بنجاح (${coupon.code}).` };
}

async function loadMenuItems() {
  const rows = await prisma.menu_items.findMany({ where: { available: true }, include: menuInclude, orderBy: [{ is_featured: 'desc' }, { name_en: 'asc' }] });
  return rows.map(mapMenuItem);
}

function serializeOrder(row: any): Order {
  const items = row.order_items.map((line: any) => ({
    uid: line.id,
    menuItem: mapMenuItem({ ...line.menu_items, item_modifiers: line.menu_items?.item_modifiers ?? [] }),
    quantity: line.quantity,
    spiceLevel: line.spice_level,
    selectedModifiers: line.modifiers_snapshot,
    kitchenNote: line.kitchen_note ?? '',
    unitTotal: Number(line.unit_price),
  }));
  const timeline = row.order_status_history.map((step: any) => ({
    status: step.status,
    titleAr: step.note_ar ?? step.status,
    timestamp: step.created_at.toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' }),
    completed: true,
  }));
  return {
    id: row.id,
    orderNumber: row.order_number,
    idempotencyKey: row.idempotency_key ?? undefined,
    status: row.status,
    items,
    address: row.address_snapshot as Order['address'],
    paymentMethod: row.payment_method,
    couponCode: row.coupon_code ?? undefined,
    subtotal: Number(row.subtotal),
    discount: Number(row.discount),
    deliveryFee: Number(row.delivery_fee),
    total: Number(row.total),
    etaMinutes: row.eta_minutes,
    driverName: '',
    driverPhone: '',
    createdAt: row.created_at.toISOString(),
    cancelReason: row.cancel_reason ?? undefined,
    timeline,
    review: row.reviews ? {
      foodRating: row.reviews.food_rating,
      deliveryRating: row.reviews.delivery_rating,
      packagingRating: row.reviews.packaging_rating,
      driverRating: row.reviews.driver_rating,
      comment: row.reviews.comment ?? '',
      createdAt: row.reviews.created_at.toISOString(),
    } : undefined,
  };
}

const orderInclude = {
  order_items: { include: { menu_items: { include: menuInclude } } },
  order_status_history: { orderBy: { created_at: 'asc' as const } },
  reviews: true,
};

app.get('/api/health', route(async (_req, res) => {
  await prisma.$queryRaw`SELECT 1`;
  res.json({ status: 'ok', service: 'r7-burger-api', timestamp: new Date().toISOString() });
}));

app.get('/api/menu', route(async (req, res) => {
  const category = text(req.query.category, 100);
  const q = text(req.query.q, 100).toLocaleLowerCase();
  const maxPrice = req.query.maxPrice === undefined ? undefined : Number(req.query.maxPrice);
  if (maxPrice !== undefined && (!Number.isFinite(maxPrice) || maxPrice < 0)) {
    res.status(400).json({ error: 'maxPrice must be a non-negative number.' }); return;
  }
  const categories = await prisma.categories.findMany({ where: { is_active: true }, orderBy: { sort_order: 'asc' } });
  const rows = await prisma.menu_items.findMany({
    where: {
      available: true,
      ...(category && category !== 'all' ? { categories: uuidPattern.test(category) ? { id: category } : { slug: category } } : {}),
      ...(req.query.spicy === 'true' ? { tags: { has: 'spicy' } } : {}),
      ...(maxPrice === undefined || maxPrice === 0 ? {} : { price: { lte: maxPrice } }),
      ...(q ? { OR: [{ name_ar: { contains: q, mode: 'insensitive' } }, { name_en: { contains: q, mode: 'insensitive' } }, { description_ar: { contains: q, mode: 'insensitive' } }] } : {}),
    }, include: menuInclude, orderBy: [{ is_featured: 'desc' }, { name_en: 'asc' }],
  });
  res.json({ categories: categories.map((row) => ({ id: row.id, slug: row.slug, nameAr: row.name_ar, nameEn: row.name_en, sortOrder: row.sort_order })), items: rows.map(mapMenuItem) });
}));

app.get('/api/coupons', route(async (_req, res) => {
  const rows = await prisma.coupons.findMany({ where: { is_active: true, expires_at: { gt: new Date() } }, orderBy: { expires_at: 'asc' } });
  res.json({ coupons: rows.map(mapCoupon) });
}));

app.post('/api/coupons/validate', route(async (req, res) => {
  const body = asRecord(req.body);
  const code = text(body.code, 64).toUpperCase();
  const subtotal = numeric(body.subtotal);
  if (!code || !Number.isFinite(subtotal) || subtotal < 0) { res.status(400).json({ error: 'Provide a coupon code and non-negative subtotal.' }); return; }
  const row = await prisma.coupons.findUnique({ where: { code } });
  res.json(validateCoupon(row ? mapCoupon(row) : undefined, subtotal));
}));

app.get('/api/recommendations/home', route(async (req, res) => {
  const items = await loadMenuItems();
  const favorites = new Set(text(req.query.favorites, 2000).split(',').filter(Boolean));
  const recent = new Set(text(req.query.recentOrders, 2000).split(',').filter(Boolean));
  const prefs = new Set(text(req.query.prefs, 1000).toLowerCase().split(',').filter(Boolean));
  const hour = req.query.hour === undefined ? new Date().getHours() : Number(req.query.hour);
  if (!Number.isInteger(hour) || hour < 0 || hour > 23) { res.status(400).json({ error: 'hour must be between 0 and 23.' }); return; }
  const bucket = hour >= 6 && hour < 12 ? 'morning' : hour < 17 && hour >= 12 ? 'lunch' : hour < 22 && hour >= 17 ? 'dinner' : 'latenight';
  const recommendations: RecommendationItem[] = items.map((item) => {
    let score = item.rating * 12;
    let reasonAr = 'الأكثر تقييماً في R7 Burger';
    let strategy: RecommendationItem['strategy'] = 'trending';
    if (item.timeAffinity.includes(bucket)) { score += 18; reasonAr = 'خيار مناسب لهذا الوقت'; strategy = 'time_of_day'; }
    if (item.tags.some((tag) => prefs.has(tag))) { score += 22; reasonAr = 'يطابق تفضيلاتك الغذائية'; strategy = 'history'; }
    if (favorites.has(item.id) || favorites.has(item.slug)) { score += 26; reasonAr = 'من وجباتك المفضلة'; strategy = 'favorite'; }
    if (recent.has(item.id) || recent.has(item.slug)) { score += 15; reasonAr = 'أعد طلبك المفضل'; strategy = 'history'; }
    if (item.isFlashOffer) score += 12;
    return { item, score: Math.round(score), reasonAr, strategy };
  }).sort((a, b) => b.score - a.score).slice(0, 5);
  res.json({ timeBucket: bucket, generatedAt: new Date().toISOString(), recommendations });
}));

app.post('/api/recommendations/cart', route(async (req, res) => {
  const ids = asRecord(req.body).itemIds;
  if (!Array.isArray(ids) || ids.some((id) => typeof id !== 'string')) { res.status(400).json({ error: 'itemIds must be an array of strings.' }); return; }
  const excludedIds = ids.filter((id): id is string => uuidPattern.test(id));
  const excludedSlugs = ids.filter((id): id is string => !uuidPattern.test(id));
  const rows = await prisma.menu_items.findMany({ where: { available: true, id: { notIn: excludedIds }, slug: { notIn: excludedSlugs } }, include: menuInclude, take: 3, orderBy: [{ is_featured: 'desc' }, { rating: 'desc' }] });
  res.json({ recommendations: rows.map((row) => ({ item: mapMenuItem(row), score: Math.round(Number(row.rating) * 20), reasonAr: 'أكمل وجبتك من قائمة R7', strategy: 'combo_upsell' })) });
}));

app.post('/api/recommendations', route(async (req, res) => {
  const body = asRecord(req.body);
  const currentSlug = text(body.currentProductSlug, 160);
  if (!currentSlug) { res.status(400).json({ error: 'currentProductSlug is required.' }); return; }
  const current = await prisma.menu_items.findUnique({ where: { slug: currentSlug }, include: { categories: true } });
  if (!current || !current.available) { res.status(404).json({ error: 'Product not found.' }); return; }
  const catalog = await prisma.menu_items.findMany({
    where: { available: true, id: { not: current.id } },
    include: { categories: true },
    orderBy: [{ is_featured: 'desc' }, { rating: 'desc' }],
  });
  const cleanStrings = (value: unknown, max = 30) => Array.isArray(value)
    ? value.filter((entry): entry is string => typeof entry === 'string').slice(0, max).map((entry) => entry.slice(0, 160))
    : [];
  const historySlugs = cleanStrings(body.pastItemSlugs);
  const categoryHistory = cleanStrings(body.categoryHistory);
  const favorites = new Set(cleanStrings(body.favoriteSlugs));
  const cart = new Set(cleanStrings(body.cartItemSlugs));
  const interactionRows = Array.isArray(body.interactions) ? body.interactions.slice(-30).map(asRecord) : [];
  const interactionSlugs = new Map<string, number>();
  for (const interaction of interactionRows) {
    const slug = text(interaction.itemSlug, 160);
    const action = text(interaction.action, 40);
    if (slug && ['view', 'favorite', 'add_to_cart', 'order'].includes(action)) {
      interactionSlugs.set(slug, (interactionSlugs.get(slug) ?? 0) + (action === 'order' ? 3 : action === 'favorite' ? 2 : 1));
    }
  }
  const knownHistory = await prisma.menu_items.findMany({ where: { slug: { in: [...historySlugs, ...favorites, ...cart, ...interactionSlugs.keys()] } }, include: { categories: true } });
  const affinity = new Map<string, number>();
  const addAffinity = (slug: string, weight: number) => {
    const item = knownHistory.find((candidate) => candidate.slug === slug);
    if (item) affinity.set(item.categories.slug, (affinity.get(item.categories.slug) ?? 0) + weight);
  };
  historySlugs.forEach((slug) => addAffinity(slug, 4));
  favorites.forEach((slug) => addAffinity(slug, 3));
  cart.forEach((slug) => addAffinity(slug, 2));
  for (const [slug, weight] of interactionSlugs) addAffinity(slug, weight);
  for (const category of categoryHistory) affinity.set(category.replace(/^cat-/, ''), (affinity.get(category.replace(/^cat-/, '')) ?? 0) + 2);

  const fallback = () => catalog.map((item) => {
    const categoryScore = affinity.get(item.categories.slug) ?? 0;
    const sharedTags = item.tags.filter((tag) => current.tags.includes(tag)).length;
    const score = categoryScore * 4 + sharedTags * 3 + Number(item.rating) + (item.is_featured ? 2 : 0);
    const reasonAr = categoryScore ? 'يناسب اختياراتك السابقة' : sharedTags ? 'نكهات قريبة من اختيارك' : 'اختيار محبوب من قائمة R7';
    return { item, score, reasonAr };
  }).sort((a, b) => b.score - a.score).slice(0, 3).map(({ item, reasonAr }) => ({ slug: item.slug, reasonAr }));

  if (!ai || catalog.length === 0) { res.json({ recommendations: fallback(), source: 'fallback' }); return; }
  const compactCatalog = catalog.map((item) => ({
    slug: item.slug, nameAr: item.name_ar, nameEn: item.name_en,
    category: item.categories.slug, priceILS: Number(item.price), tags: item.tags, available: item.available,
  }));
  const prompt = `Recommend up to 3 menu items for a customer viewing ${current.name_en} (${current.categories.slug}). Use customer category affinity: ${JSON.stringify([...affinity])}. The currently viewed product must not be recommended. Only select exact slugs from the available catalog. Give each recommendation a short reason in Arabic. Return JSON { recommendations: [{ slug, reasonAr }] }. Available catalog: ${JSON.stringify(compactCatalog)}`;
  try {
    let timeout: ReturnType<typeof setTimeout> | undefined;
    const response = await Promise.race([
      ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: prompt,
        config: {
          responseMimeType: 'application/json',
          responseSchema: {
            type: 'OBJECT', properties: {
              recommendations: { type: 'ARRAY', maxItems: 3, items: { type: 'OBJECT', properties: { slug: { type: 'STRING' }, reasonAr: { type: 'STRING' } }, required: ['slug', 'reasonAr'] } },
            }, required: ['recommendations'],
          },
        },
      }),
      new Promise<never>((_, reject) => { timeout = setTimeout(() => reject(new Error('RECOMMENDATION_TIMEOUT')), 7000); }),
    ]).finally(() => { if (timeout) clearTimeout(timeout); });
    const parsed = JSON.parse(response.text || '{}') as { recommendations?: unknown };
    const allowed = new Set(catalog.map((item) => item.slug));
    const recommendations = (Array.isArray(parsed.recommendations) ? parsed.recommendations : []).flatMap((entry) => {
      const recommendation = asRecord(entry);
      const slug = text(recommendation.slug, 160);
      if (!allowed.has(slug) || slug === currentSlug) return [];
      return [{ slug, reasonAr: text(recommendation.reasonAr, 180) || 'يناسب اختياراتك' }];
    }).slice(0, 3);
    res.json({ recommendations: recommendations.length ? recommendations : fallback(), source: recommendations.length ? 'gemini' : 'fallback' });
  } catch (error) {
    const status = (error as { status?: number; code?: number })?.status ?? (error as { code?: number })?.code;
    if (status !== 429 && !(error instanceof Error && error.message === 'RECOMMENDATION_TIMEOUT')) {
      console.error('Recommendation request failed', error instanceof Error ? error.message : 'Unknown error');
    }
    res.json({ recommendations: fallback(), source: 'fallback' });
  }
}));

app.post('/api/orders', route(async (req, res) => {
  const body = asRecord(req.body);
  const incomingItems = body.items;
  const address = asRecord(body.address);
  const paymentMethod = text(body.paymentMethod, 20) || 'cash';
  const idempotencyKey = text(req.get('idempotency-key') || body.idempotencyKey, 200) || null;
  if (!Array.isArray(incomingItems) || incomingItems.length < 1 || incomingItems.length > 30) { res.status(400).json({ error: 'items must contain between 1 and 30 entries.' }); return; }
  if (!text(address.street, 250) || !text(address.labelAr, 250)) { res.status(400).json({ error: 'A delivery address is required.' }); return; }
  if (!['cash', 'card', 'wallet'].includes(paymentMethod)) { res.status(400).json({ error: 'Unsupported payment method.' }); return; }
  if (idempotencyKey) {
    const prior = await prisma.orders.findUnique({ where: { idempotency_key: idempotencyKey }, include: orderInclude });
    if (prior) { res.status(200).json({ order: serializeOrder(prior), idempotentReplay: true }); return; }
  }
  const parsedLines = incomingItems.map((value) => asRecord(value));
  const lookups = parsedLines.map((line) => {
    const menuItem = asRecord(line.menuItem);
    const slug = text(menuItem.slug, 160);
    const id = text(menuItem.id, 80);
    return { line, slug, id: uuidPattern.test(id) ? id : '' };
  });
  if (lookups.some((row) => !row.slug && !row.id)) { res.status(400).json({ error: 'Each order line must include a valid menu item id or slug.' }); return; }
  const dbItems = await prisma.menu_items.findMany({ where: { available: true, OR: lookups.flatMap((row) => [ ...(row.slug ? [{ slug: row.slug }] : []), ...(row.id ? [{ id: row.id }] : []) ]) }, include: menuInclude });
  const lines = lookups.map(({ line, slug, id }) => {
    const item = dbItems.find((row) => (slug && row.slug === slug) || (id && row.id === id));
    const quantity = Number(line.quantity);
    if (!item || !Number.isInteger(quantity) || quantity < 1 || quantity > 25) return null;
    const selected = Array.isArray(line.selectedModifiers) ? line.selectedModifiers.map(asRecord) : [];
    const modifiers = selected.map((choice) => item.item_modifiers.find((modifier) => modifier.id === text(choice.id, 80) || modifier.name_en === text(choice.nameEn, 120) || modifier.name_ar === text(choice.nameAr, 120)));
    if (modifiers.some((modifier) => !modifier)) return null;
    const unitPrice = Number(item.price) + modifiers.reduce((sum, modifier) => sum + Number(modifier?.price ?? 0), 0);
    return { line, item, quantity, modifiers: modifiers.filter(Boolean), unitPrice };
  });
  if (lines.some((line) => !line)) { res.status(400).json({ error: 'One or more items, quantities, or modifiers are invalid.' }); return; }
  const validLines = lines as NonNullable<(typeof lines)[number]>[];
  const subtotal = validLines.reduce((sum, line) => sum + line.unitPrice * line.quantity, 0);
  const couponCode = text(body.couponCode, 64).toUpperCase();
  const couponRow = couponCode ? await prisma.coupons.findUnique({ where: { code: couponCode } }) : null;
  const couponCheck = couponCode ? validateCoupon(couponRow ? mapCoupon(couponRow) : undefined, subtotal) : null;
  const discount = couponCheck?.valid ? couponCheck.discount : 0;
  const freeDelivery = subtotal >= freeDeliveryThreshold || Boolean(couponCheck?.valid && couponCheck.freeDelivery);
  const deliveryFee = freeDelivery ? 0 : baseDeliveryFee;
  const total = Math.max(0, subtotal - discount + deliveryFee);
  const profileInput = asRecord(body.user);
  const now = new Date();
  try {
    const created = await prisma.$transaction(async (tx) => {
      const phone = text(profileInput.phone, 40) || null;
      const profile = phone
        ? await tx.profiles.upsert({ where: { phone }, create: {
            full_name: text(profileInput.name, 120) || 'R7 Guest', email: text(profileInput.email, 254) || null, phone,
          }, update: { full_name: text(profileInput.name, 120) || 'R7 Guest', email: text(profileInput.email, 254) || null } })
        : await tx.profiles.create({ data: {
            full_name: text(profileInput.name, 120) || 'R7 Guest', email: text(profileInput.email, 254) || null,
          } });
      const order = await tx.orders.create({ data: {
        order_number: `R7-${now.getTime().toString().slice(-8)}${Math.floor(Math.random() * 90 + 10)}`,
        user_id: profile.id,
        address_snapshot: JSON.parse(JSON.stringify(address)) as Prisma.InputJsonValue,
        idempotency_key: idempotencyKey,
        status: 'confirmed',
        payment_method: paymentMethod as any,
        coupon_code: couponCheck?.valid ? couponCode : null,
        subtotal, discount, delivery_fee: deliveryFee, total,
        order_items: { create: validLines.map((line) => ({
          menu_item_id: line.item.id,
          item_name_ar: line.item.name_ar,
          quantity: line.quantity,
          spice_level: ['mild', 'medium', 'hot', 'fire'].includes(text(line.line.spiceLevel, 20)) ? text(line.line.spiceLevel, 20) : 'mild',
          modifiers_snapshot: line.modifiers.map((modifier) => ({ id: modifier!.id, nameAr: modifier!.name_ar, nameEn: modifier!.name_en, price: Number(modifier!.price), group: modifier!.modifier_group })) as Prisma.InputJsonValue,
          kitchen_note: text(line.line.kitchenNote, 500) || null,
          unit_price: line.unitPrice,
          line_total: line.unitPrice * line.quantity,
        })) },
        order_status_history: { create: { status: 'confirmed', note_ar: 'تم تأكيد الطلب وإرساله للمطبخ', changed_by: profile.id } },
      }, include: orderInclude });
      return order;
    });
    res.status(201).json({ order: serializeOrder(created), idempotentReplay: false });
  } catch (error) {
    if (idempotencyKey && error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      const prior = await prisma.orders.findUnique({ where: { idempotency_key: idempotencyKey }, include: orderInclude });
      if (prior) { res.status(200).json({ order: serializeOrder(prior), idempotentReplay: true }); return; }
    }
    throw error;
  }
}));

app.post('/api/orders/:id/cancel', route(async (req, res) => {
  if (!uuidPattern.test(req.params.id)) { res.status(400).json({ error: 'Invalid order id.' }); return; }
  const order = await prisma.orders.findUnique({ where: { id: req.params.id } });
  if (!order) { res.status(404).json({ error: 'Order not found.' }); return; }
  if (['out_for_delivery', 'delivered', 'cancelled'].includes(order.status)) { res.status(409).json({ error: 'This order can no longer be cancelled.' }); return; }
  const reason = text(asRecord(req.body).reason, 300) || 'Customer cancellation';
  const updated = await prisma.orders.update({ where: { id: order.id }, data: { status: 'cancelled', cancel_reason: reason, order_status_history: { create: { status: 'cancelled', note_ar: reason } } }, include: orderInclude });
  res.json({ ok: true, order: serializeOrder(updated) });
}));

app.post('/api/orders/:id/advance', route(async (req, res) => {
  const status = text(asRecord(req.body).status, 32) as OrderStatus;
  const allowed: OrderStatus[] = ['confirmed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled'];
  if (!uuidPattern.test(req.params.id) || !allowed.includes(status)) { res.status(400).json({ error: 'Invalid order id or status.' }); return; }
  const existing = await prisma.orders.findUnique({ where: { id: req.params.id } });
  if (!existing) { res.status(404).json({ error: 'Order not found.' }); return; }
  const updated = await prisma.orders.update({ where: { id: existing.id }, data: {
    status, eta_minutes: status === 'preparing' ? 18 : status === 'out_for_delivery' ? 9 : 0,
    order_status_history: { create: { status, note_ar: `Order status: ${status}` } },
  }, include: orderInclude });
  res.json({ ok: true, order: serializeOrder(updated) });
}));

app.post('/api/orders/:id/review', route(async (req, res) => {
  const body = asRecord(req.body);
  if (!uuidPattern.test(req.params.id)) { res.status(400).json({ error: 'Invalid order id.' }); return; }
  const ratings = ['foodRating', 'deliveryRating', 'packagingRating', 'driverRating'].map((key) => Number(body[key]));
  if (ratings.some((rating) => !Number.isInteger(rating) || rating < 1 || rating > 5)) { res.status(400).json({ error: 'Each rating must be an integer from 1 to 5.' }); return; }
  const order = await prisma.orders.findUnique({ where: { id: req.params.id } });
  if (!order) { res.status(404).json({ error: 'Order not found.' }); return; }
  if (order.status !== 'delivered') { res.status(409).json({ error: 'Only delivered orders can be reviewed.' }); return; }
  const review = await prisma.reviews.upsert({ where: { order_id: order.id }, create: {
    order_id: order.id, user_id: order.user_id,
    food_rating: ratings[0], delivery_rating: ratings[1], packaging_rating: ratings[2], driver_rating: ratings[3], comment: text(body.comment, 2000) || null,
  }, update: { food_rating: ratings[0], delivery_rating: ratings[1], packaging_rating: ratings[2], driver_rating: ratings[3], comment: text(body.comment, 2000) || null } });
  res.status(200).json({ review });
}));

app.get('/api/tracking/:orderId', route(async (req, res) => {
  if (!uuidPattern.test(req.params.orderId)) { res.status(400).json({ error: 'Invalid order id.' }); return; }
  const order = await prisma.orders.findUnique({ where: { id: req.params.orderId } });
  if (!order) { res.status(404).json({ error: 'Order not found.' }); return; }
  const location = await prisma.driver_locations.findFirst({ where: { order_id: order.id }, orderBy: { recorded_at: 'desc' } });
  if (!location) { res.status(404).json({ error: 'Driver location is not available yet.' }); return; }
  res.json({ orderId: order.id, lat: location.lat, lng: location.lng, progress: order.status === 'delivered' ? 1 : 0.5, etaMinutes: order.eta_minutes, headingDeg: Number(location.heading_deg ?? 0), updatedAt: location.recorded_at.toISOString() });
}));

async function getOrCreateChatSession(sessionId: string) {
  if (sessionId) {
    if (!uuidPattern.test(sessionId)) return null;
    return prisma.ai_chat_sessions.findUnique({ where: { id: sessionId } });
  }
  return prisma.$transaction(async (tx) => {
    const profile = await tx.profiles.create({ data: { full_name: 'R7 Chat Guest' } });
    return tx.ai_chat_sessions.create({ data: { user_id: profile.id } });
  });
}

app.get('/api/chat/history', route(async (req, res) => {
  const sessionId = text(req.query.sessionId, 80);
  if (!uuidPattern.test(sessionId)) { res.status(400).json({ error: 'A valid sessionId is required.' }); return; }
  const session = await prisma.ai_chat_sessions.findUnique({ where: { id: sessionId }, include: { ai_chat_messages: { orderBy: { created_at: 'asc' }, take: 50 } } });
  if (!session) { res.status(404).json({ error: 'Chat session not found.' }); return; }
  res.json({ sessionId: session.id, messages: session.ai_chat_messages.map((message) => ({ id: message.id, role: message.role, text: message.content, timestamp: message.created_at.toISOString(), actionChips: message.action_chips })) });
}));

const chatHandler: AsyncHandler = async (req, res) => {
  const body = asRecord(req.body);
  const message = text(body.message, 4000);
  if (!message) { res.status(400).json({ error: 'A message is required.' }); return; }
  if (!ai) { res.status(503).json({ error: 'Chat is temporarily unavailable.' }); return; }
  const session = await getOrCreateChatSession(text(body.sessionId, 80));
  if (!session) { res.status(400).json({ error: 'Invalid chat session.' }); return; }
  const [history, menu, couponRows] = await Promise.all([
    prisma.ai_chat_messages.findMany({ where: { session_id: session.id }, orderBy: { created_at: 'desc' }, take: 12 }),
    prisma.menu_items.findMany({ where: { available: true }, include: menuInclude, orderBy: { name_en: 'asc' } }),
    prisma.coupons.findMany({ where: { is_active: true, expires_at: { gt: new Date() } }, orderBy: { expires_at: 'asc' } }),
  ]);
  const menuData = menu.map((item) => ({ id: item.id, slug: item.slug, nameAr: item.name_ar, nameEn: item.name_en, priceILS: Number(item.price), allergens: item.allergens, availableModifiers: item.item_modifiers.map((modifier) => ({ id: modifier.id, nameAr: modifier.name_ar, nameEn: modifier.name_en, priceILS: Number(modifier.price) })) }));
  const couponData = couponRows.map((coupon) => ({ code: coupon.code, description: coupon.description_ar, minimumOrderILS: Number(coupon.min_order), discountType: coupon.discount_type, value: Number(coupon.value) }));
  const cartInput = Array.isArray(body.cart) ? body.cart.map(asRecord) : [];
  const cartContext = cartInput.flatMap((line) => {
    const menuItem = asRecord(line.menuItem);
    const row = menu.find((item) => item.slug === text(menuItem.slug, 160) || (uuidPattern.test(text(menuItem.id, 80)) && item.id === text(menuItem.id, 80)));
    if (!row) return [];
    const modifierChoices = Array.isArray(line.selectedModifiers) ? line.selectedModifiers.map((modifier) => asRecord(modifier)) : [];
    const modifierNames = modifierChoices.flatMap((choice) => {
      const modifier = row.item_modifiers.find((candidate) => candidate.id === text(choice.id, 80) || candidate.name_en === text(choice.nameEn, 120) || candidate.name_ar === text(choice.nameAr, 120));
      return modifier ? [modifier.name_en] : [];
    });
    const quantity = Number(line.quantity);
    return [{ item: row.name_en, quantity: Number.isInteger(quantity) && quantity > 0 && quantity <= 25 ? quantity : 1, priceEachILS: Number(row.price), selectedModifiers: modifierNames }];
  });
  const activeOrderInput = asRecord(body.activeOrder);
  const activeOrderId = text(activeOrderInput.id, 80);
  const activeOrder = uuidPattern.test(activeOrderId)
    ? await prisma.orders.findUnique({ where: { id: activeOrderId }, select: { order_number: true, status: true, eta_minutes: true } })
    : null;
  const activeOrderContext = activeOrder ? { number: activeOrder.order_number, status: activeOrder.status, etaMinutes: activeOrder.eta_minutes } : null;
  const systemInstruction = `You are R7 Burger's restaurant concierge in Nablus, Palestine. Reply in the user's language (Arabic or English), concisely and warmly. Use only the current menu and coupon data below. Never invent menu items, prices, allergens, modifiers, or coupon terms. If the data does not answer a question, say so. Use ₪ for prices. Return JSON with reply and actionChips (0-3). Only emit ADD_TO_CART payloads matching a live menu slug, APPLY_COUPON payloads matching a live code, or FILTER_MENU payloads using a menu category slug. Live menu: ${JSON.stringify(menuData)}. Live coupons: ${JSON.stringify(couponData)}. Validated cart: ${JSON.stringify(cartContext)}. Validated active order: ${JSON.stringify(activeOrderContext)}.`;
  const contents = [...history.reverse().map((row) => ({ role: row.role === 'assistant' ? 'model' : 'user', parts: [{ text: row.content }] })), { role: 'user', parts: [{ text: message }] }];
  try {
    const generation = ai.models.generateContent({
      model: 'gemini-2.5-flash', contents,
      config: {
        systemInstruction,
        responseMimeType: 'application/json',
        responseSchema: {
          type: 'OBJECT', properties: {
            reply: { type: 'STRING' },
            actionChips: { type: 'ARRAY', maxItems: 3, items: { type: 'OBJECT', properties: { labelAr: { type: 'STRING' }, type: { type: 'STRING', enum: ['ADD_TO_CART', 'APPLY_COUPON', 'FILTER_MENU'] }, payload: { type: 'STRING' } }, required: ['labelAr', 'type', 'payload'] } },
          }, required: ['reply', 'actionChips'],
        },
      },
    });
    let timeout: ReturnType<typeof setTimeout> | undefined;
    const response = await Promise.race([
      generation,
      new Promise<never>((_, reject) => { timeout = setTimeout(() => reject(new Error('GEMINI_TIMEOUT')), 20000); }),
    ]).finally(() => { if (timeout) clearTimeout(timeout); });
    const parsed = JSON.parse(response.text || '{}') as { reply?: unknown; actionChips?: unknown };
    const allowedMenu = new Set(menuData.map((item) => item.slug));
    const allowedCoupons = new Set(couponData.map((coupon) => coupon.code));
    const chips: AiActionChip[] = (Array.isArray(parsed.actionChips) ? parsed.actionChips : []).flatMap((value, index) => {
      const chip = asRecord(value);
      const type = text(chip.type, 30) as AiActionChip['type'];
      const payload = text(chip.payload, 100);
  const valid = (type === 'ADD_TO_CART' && allowedMenu.has(payload)) || (type === 'APPLY_COUPON' && allowedCoupons.has(payload)) || (type === 'FILTER_MENU' && /^[a-z0-9-]+$/i.test(payload));
      return valid ? [{ id: `chip-${index}`, labelAr: text(chip.labelAr, 100), type, payload }] : [];
    }).slice(0, 3);
    const reply = text(parsed.reply, 3000) || 'أهلاً بك في R7 Burger! كيف أساعدك؟';
    await prisma.$transaction([
      prisma.ai_chat_messages.create({ data: { session_id: session.id, role: 'user', content: message } }),
      prisma.ai_chat_messages.create({ data: { session_id: session.id, role: 'assistant', content: reply, action_chips: chips as unknown as Prisma.InputJsonValue } }),
      prisma.ai_chat_sessions.update({ where: { id: session.id }, data: { updated_at: new Date() } }),
    ]);
    res.json({ sessionId: session.id, reply, actionChips: chips });
  } catch (error) {
    const status = (error as { status?: number; code?: number })?.status ?? (error as { code?: number })?.code;
    if (error instanceof Error && error.message === 'GEMINI_TIMEOUT') { res.status(504).json({ error: 'The assistant took too long to respond. Please try again.' }); return; }
    if (status === 429) { res.status(429).json({ error: 'Chat is busy. Please try again shortly.' }); return; }
    console.error('Gemini request failed', error instanceof Error ? error.message : 'Unknown error');
    res.status(502).json({ error: 'The assistant is temporarily unavailable. Please try again.' });
  }
};
app.post('/api/chat', route(chatHandler));
app.post('/api/ai/chat', route(chatHandler));

app.use((error: unknown, req: Request, res: Response, next: NextFunction) => {
  if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2025') { res.status(404).json({ error: 'Requested record was not found.' }); return; }
  safeError(error, req, res, next);
});

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT || 3000);
const startServer = async () => {
  if (process.env.NODE_ENV !== 'production') {
    const { createServer } = await import('vite');
    const vite = await createServer({ server: { middlewareMode: true }, appType: 'spa' });
    app.use(vite.middlewares);
  } else {
    const distPath = path.basename(__dirname) === 'dist' ? __dirname : path.resolve(__dirname, 'dist');
    if (fs.existsSync(distPath)) {
      app.use(express.static(distPath));
      app.get('*', (_req, res) => res.sendFile(path.join(distPath, 'index.html')));
    }
  }
  app.listen(port, '0.0.0.0', () => console.log(`R7 Burger server listening on port ${port}`));
};
void startServer().catch((error) => { console.error('Server startup failed', error instanceof Error ? error.message : 'Unknown error'); process.exitCode = 1; });
