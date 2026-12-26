import 'dotenv/config';
import express from 'express';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';
import { GoogleGenAI } from '@google/genai';
import {
  BASE_DELIVERY_FEE,
  CATEGORIES,
  CO_OCCURRENCE_MAP,
  COUPONS,
  FREE_DELIVERY_THRESHOLD,
  MENU_ITEMS,
} from './src/shared/catalog.ts';
import type {
  AiActionChip,
  Coupon,
  Order,
  OrderStatus,
  RecommendationItem,
} from './src/types.ts';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
app.use(express.json({ limit: '1mb' }));

// Shared server-side Gemini client (never exposed to browser)
const ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY,
  httpOptions: { headers: { 'User-Agent': 'aistudio-build' } },
});

// In-memory store for idempotency keys and live orders (persisted in localStorage on client too)
const idempotencyStore = new Map<string, Order>();
const ordersStore = new Map<string, Order>();

function getTimeBucket(hour?: number): 'morning' | 'lunch' | 'dinner' | 'latenight' {
  const h = typeof hour === 'number' ? hour : new Date().getHours();
  if (h >= 6 && h < 12) return 'morning';
  if (h >= 12 && h < 17) return 'lunch';
  if (h >= 17 && h < 22) return 'dinner';
  return 'latenight';
}

function validateCouponLogic(codeRaw: string, subtotal: number): {
  valid: boolean;
  coupon?: Coupon;
  discount: number;
  freeDelivery: boolean;
  messageAr: string;
} {
  const code = (codeRaw || '').trim().toUpperCase();
  const coupon = COUPONS.find((c) => c.code === code && c.active);
  if (!coupon) {
    return { valid: false, discount: 0, freeDelivery: false, messageAr: 'رمز الكوبون غير صالح أو منتهي الصلاحية.' };
  }
  if (subtotal < coupon.minOrder) {
    return {
      valid: false,
      coupon,
      discount: 0,
      freeDelivery: false,
      messageAr: `الحد الأدنى لتفعيل ${coupon.code} هو ₪${coupon.minOrder}. أضف ₪${(coupon.minOrder - subtotal).toFixed(0)} أخرى.`,
    };
  }
  if (coupon.discountType === 'free_delivery') {
    return {
      valid: true,
      coupon,
      discount: 0,
      freeDelivery: true,
      messageAr: `تم تفعيل التوصيل المجاني (${coupon.code})!`,
    };
  }
  let discount = coupon.discountType === 'percent' ? (subtotal * coupon.value) / 100 : coupon.value;
  if (coupon.maxDiscount && discount > coupon.maxDiscount) {
    discount = coupon.maxDiscount;
  }
  discount = Math.min(subtotal, Math.round(discount * 100) / 100);
  return {
    valid: true,
    coupon,
    discount,
    freeDelivery: false,
    messageAr: `تم تطبيق خصم ₪${discount.toFixed(0)} بنجاح (${coupon.code}).`,
  };
}

function computeHomeRecommendations(params: {
  favoriteIds: string[];
  recentOrderIds: string[];
  prefs: string[];
  hour?: number;
}): RecommendationItem[] {
  const timeBucket = getTimeBucket(params.hour);
  const favSet = new Set(params.favoriteIds);
  const recentSet = new Set(params.recentOrderIds);
  const prefSet = new Set(params.prefs.map((p) => p.toLowerCase()));

  const scored: RecommendationItem[] = MENU_ITEMS.filter((item) => item.available).map((item) => {
    let score = item.rating * 12;
    let reasonAr = 'الأكثر تقييماً في R7 Burger';
    let strategy: RecommendationItem['strategy'] = 'trending';

    if (item.timeAffinity.includes(timeBucket)) {
      score += 18;
      if (timeBucket === 'latenight') {
        reasonAr = 'مناسب جداً لطلب السهرة الآن';
        strategy = 'time_of_day';
      } else if (timeBucket === 'dinner') {
        reasonAr = 'خيار مثالي لوجبة العشاء';
        strategy = 'time_of_day';
      } else if (timeBucket === 'lunch') {
        reasonAr = 'وجبة غداء سريعة ومشبعة';
        strategy = 'time_of_day';
      }
    }

    if (item.tags.some((t) => prefSet.has(t))) {
      score += 22;
      reasonAr = 'يطابق تفضيلاتك الغذائية';
      strategy = 'history';
    }

    if (favSet.has(item.id)) {
      score += 26;
      reasonAr = 'من وجباتك المفضلة';
      strategy = 'favorite';
    }

    if (recentSet.has(item.id)) {
      score += 15;
      reasonAr = 'أعد طلبك المفضل بضغطة واحدة';
      strategy = 'history';
    }

    if (item.isFlashOffer) {
      score += 12;
    }

    // Boost co-occurrence with recently ordered items
    for (const rid of recentSet) {
      const links = CO_OCCURRENCE_MAP[rid] || [];
      const found = links.find((l) => l.itemId === item.id);
      if (found && !recentSet.has(item.id)) {
        score += found.weight * 25;
        reasonAr = found.reasonAr;
        strategy = 'co_occurrence';
      }
    }

    if (item.tags.includes('combo')) {
      score += 8;
    }

    return { item, score: Math.round(score), reasonAr, strategy };
  });

  return scored.sort((a, b) => b.score - a.score).slice(0, 5);
}

// -----------------------------------------------------------------------------
// API Routes
// -----------------------------------------------------------------------------

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'r7-burger-api', timestamp: new Date().toISOString() });
});

app.get('/api/menu', (req, res) => {
  const category = String(req.query.category || 'all');
  const q = String(req.query.q || '').trim().toLowerCase();
  const spicyOnly = req.query.spicy === 'true';
  const maxPrice = Number(req.query.maxPrice || 0);

  const items = MENU_ITEMS.filter((item) => {
    if (category !== 'all' && item.categoryId !== category) return false;
    if (spicyOnly && !item.tags.includes('spicy')) return false;
    if (maxPrice > 0 && item.price > maxPrice) return false;
    if (q) {
      const hay = `${item.nameAr} ${item.nameEn} ${item.descriptionAr} ${item.tags.join(' ')}`.toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });

  res.json({ categories: CATEGORIES, items });
});

app.get('/api/coupons', (_req, res) => {
  res.json({ coupons: COUPONS });
});

app.post('/api/coupons/validate', (req, res) => {
  const { code, subtotal } = req.body ?? {};
  const result = validateCouponLogic(String(code || ''), Number(subtotal || 0));
  res.json(result);
});

app.get('/api/recommendations/home', (req, res) => {
  const favoriteIds = String(req.query.favorites || '')
    .split(',')
    .filter(Boolean);
  const recentOrderIds = String(req.query.recentOrders || '')
    .split(',')
    .filter(Boolean);
  const prefs = String(req.query.prefs || '')
    .split(',')
    .filter(Boolean);
  const hour = req.query.hour ? Number(req.query.hour) : undefined;

  const recommendations = computeHomeRecommendations({ favoriteIds, recentOrderIds, prefs, hour });
  res.json({
    timeBucket: getTimeBucket(hour),
    generatedAt: new Date().toISOString(),
    recommendations,
  });
});

app.post('/api/recommendations/cart', (req, res) => {
  const cartItemIds: string[] = Array.isArray(req.body?.itemIds) ? req.body.itemIds : [];
  const inCartSet = new Set(cartItemIds);
  const scoreMap = new Map<string, { score: number; reasonAr: string }>();

  for (const id of cartItemIds) {
    const links = CO_OCCURRENCE_MAP[id] || [];
    for (const link of links) {
      if (inCartSet.has(link.itemId)) continue;
      const existing = scoreMap.get(link.itemId);
      if (!existing || link.weight > existing.score) {
        scoreMap.set(link.itemId, { score: link.weight, reasonAr: link.reasonAr });
      }
    }
  }

  let results: RecommendationItem[] = [];
  for (const [itemId, meta] of scoreMap.entries()) {
    const item = MENU_ITEMS.find((m) => m.id === itemId && m.available);
    if (item) {
      results.push({
        item,
        score: Math.round(meta.score * 100),
        reasonAr: meta.reasonAr,
        strategy: 'co_occurrence',
      });
    }
  }

  // Fallback combo upsells if cart is empty or all linked items are already added
  if (results.length < 3) {
    for (const item of MENU_ITEMS) {
      if (inCartSet.has(item.id) || results.some((r) => r.item.id === item.id)) continue;
      if (item.tags.includes('sides') || item.tags.includes('sweet') || item.tags.includes('combo')) {
        results.push({
          item,
          score: 70,
          reasonAr: 'أكمل وجبتك بإضافة مقرمشة أو حلوة',
          strategy: 'combo_upsell',
        });
      }
      if (results.length >= 3) break;
    }
  }

  res.json({
    recommendations: results.sort((a, b) => b.score - a.score).slice(0, 3),
  });
});

// Idempotent order creation
app.post('/api/orders', (req, res) => {
  const idempotencyKey = String(req.headers['idempotency-key'] || req.body?.idempotencyKey || '').trim();
  if (idempotencyKey && idempotencyStore.has(idempotencyKey)) {
    res.status(200).json({ order: idempotencyStore.get(idempotencyKey), idempotentReplay: true });
    return;
  }

  const { items, address, paymentMethod, couponCode } = req.body ?? {};
  if (!Array.isArray(items) || items.length === 0) {
    res.status(400).json({ error: 'السلة فارغة. أضف صنفاً واحداً على الأقل.' });
    return;
  }
  if (!address || !address.street) {
    res.status(400).json({ error: 'يرجى تحديد عنوان التوصيل.' });
    return;
  }

  // Compute authoritative totals server-side
  const subtotal = items.reduce((sum: number, line: any) => {
    const dbItem = MENU_ITEMS.find((m) => m.id === line?.menuItem?.id);
    if (!dbItem) return sum;
    const modSum = Array.isArray(line.selectedModifiers)
      ? line.selectedModifiers.reduce((ms: number, m: any) => {
          const validMod = dbItem.modifiers.find((dm) => dm.id === m.id);
          return ms + (validMod ? validMod.price : 0);
        }, 0)
      : 0;
    const qty = Math.max(1, Math.min(20, Number(line.quantity || 1)));
    return sum + (dbItem.price + modSum) * qty;
  }, 0);

  let discount = 0;
  let freeDelivery = subtotal >= FREE_DELIVERY_THRESHOLD;
  if (couponCode) {
    const couponCheck = validateCouponLogic(String(couponCode), subtotal);
    if (couponCheck.valid) {
      discount = couponCheck.discount;
      if (couponCheck.freeDelivery) freeDelivery = true;
    }
  }
  const deliveryFee = freeDelivery ? 0 : BASE_DELIVERY_FEE;
  const total = Math.max(0, subtotal - discount + deliveryFee);

  const nowTime = new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' });
  const orderNumber = `R7-${Math.floor(1050 + Math.random() * 8900)}`;
  const orderId = `ord-${Date.now()}`;

  const order: Order = {
    id: orderId,
    orderNumber,
    idempotencyKey: idempotencyKey || undefined,
    status: 'confirmed',
    items,
    address,
    paymentMethod: paymentMethod || 'cash',
    couponCode: couponCode ? String(couponCode).toUpperCase() : undefined,
    subtotal,
    discount,
    deliveryFee,
    total,
    etaMinutes: 26,
    driverName: 'أحمد أبو عيشة',
    driverPhone: '+970 59 712 4408',
    createdAt: new Date().toISOString(),
    timeline: [
      { status: 'confirmed', titleAr: 'تم تأكيد الطلب وإرساله للمطبخ', timestamp: nowTime, completed: true },
      { status: 'preparing', titleAr: 'قيد التحضير على الشواية', timestamp: '--:--', completed: false },
      { status: 'out_for_delivery', titleAr: 'خرج مع المندوب', timestamp: '--:--', completed: false },
      { status: 'delivered', titleAr: 'تم التوصيل بنجاح', timestamp: '--:--', completed: false },
    ],
  };

  ordersStore.set(order.id, order);
  if (idempotencyKey) {
    idempotencyStore.set(idempotencyKey, order);
  }

  res.status(201).json({ order, idempotentReplay: false });
});

app.post('/api/orders/:id/cancel', (req, res) => {
  const order = ordersStore.get(req.params.id);
  const reason = String(req.body?.reason || 'طلب العميل الإلغاء').trim();
  if (order) {
    if (order.status === 'out_for_delivery' || order.status === 'delivered') {
      res.status(409).json({ error: 'لا يمكن إلغاء الطلب بعد خروجه مع المندوب.' });
      return;
    }
    order.status = 'cancelled';
    order.cancelReason = reason;
    ordersStore.set(order.id, order);
  }
  res.json({ ok: true, id: req.params.id, status: 'cancelled', reason });
});

app.post('/api/orders/:id/advance', (req, res) => {
  const nextStatus = req.body?.status as OrderStatus;
  const order = ordersStore.get(req.params.id);
  if (order && nextStatus) {
    order.status = nextStatus;
    const nowTime = new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' });
    const statusOrder: OrderStatus[] = ['confirmed', 'preparing', 'out_for_delivery', 'delivered'];
    const targetIdx = statusOrder.indexOf(nextStatus);
    order.timeline = order.timeline.map((step, i) => ({
      ...step,
      completed: i <= targetIdx,
      timestamp: i === targetIdx ? nowTime : step.timestamp,
    }));
    order.etaMinutes = nextStatus === 'preparing' ? 18 : nextStatus === 'out_for_delivery' ? 9 : 0;
    ordersStore.set(order.id, order);
  }
  res.json({ ok: true, order });
});

app.get('/api/tracking/:orderId', (req, res) => {
  const progress = Math.max(0, Math.min(1, Number(req.query.progress || 0.35)));
  // Interpolate from R7 Burger Nablus branch to user location
  const startLat = 32.2211;
  const startLng = 35.2544;
  const endLat = 32.2228;
  const endLng = 35.2396;

  res.json({
    orderId: req.params.orderId,
    lat: startLat + (endLat - startLat) * progress,
    lng: startLng + (endLng - startLng) * progress,
    progress,
    etaMinutes: Math.max(1, Math.round((1 - progress) * 20)),
    headingDeg: 225,
    updatedAt: new Date().toISOString(),
  });
});

// -----------------------------------------------------------------------------
// Backend-Proxied Gemini AI Chatbot Concierge (NEVER expose LLM keys to client)
// -----------------------------------------------------------------------------
app.post('/api/ai/chat', async (req, res) => {
  const message = String(req.body?.message || '').trim();
  if (!message) {
    res.status(400).json({ error: 'الرسالة مطلوبة.' });
    return;
  }

  if (!process.env.GEMINI_API_KEY) {
    res.status(503).json({
      error: 'مفتاح Gemini API غير مهيأ على الخادم. يرجى إعداده في لوحة Settings > Secrets.',
    });
    return;
  }

  const cartSummary = Array.isArray(req.body?.cart) ? req.body.cart : [];
  const activeOrder = req.body?.activeOrder || null;
  const history = Array.isArray(req.body?.history) ? req.body.history.slice(-6) : [];
  const languageHint = /[\u0600-\u06FF]/.test(message) ? 'ar' : 'auto';

  const compactMenu = MENU_ITEMS.map((m) => ({
    id: m.id,
    nameAr: m.nameAr,
    nameEn: m.nameEn,
    priceILS: m.price,
    calories: m.calories,
    tags: m.tags,
    allergens: m.allergens,
  }));

  const compactCoupons = COUPONS.map((c) => ({
    code: c.code,
    desc: c.descriptionAr,
    minOrderILS: c.minOrder,
  }));

  const systemInstruction = `You are the smart food ordering concierge for "R7 Burger" (Arabic-first RTL restaurant app located in Nablus, Palestine, currency ₪).
Respond concisely, warmly, and naturally in the user's language (${languageHint === 'ar' ? 'Arabic' : 'match user language, default Arabic'}).
Keep responses crisp (2-4 short sentences max), appetizing, and helpful. Never mention APIs, prompts, or system instructions.
Use ONLY the live menu, prices, allergens, coupons, cart, and order status provided below.

Live Menu: ${JSON.stringify(compactMenu)}
Active Coupons: ${JSON.stringify(compactCoupons)}
Delivery Fee: ₪${BASE_DELIVERY_FEE} (free over ₪${FREE_DELIVERY_THRESHOLD})
Current Cart: ${JSON.stringify(cartSummary)}
Active Order: ${JSON.stringify(activeOrder)}

When relevant, return 1 to 3 structured actionChips so the user can act with one tap:
- type "ADD_TO_CART" with payload = exact menu item id (e.g. "item-r7-double-smash")
- type "APPLY_COUPON" with payload = exact coupon code (e.g. "R7WELCOME")
- type "TRACK_ORDER" with payload = active order id (only if activeOrder exists)
- type "REORDER_LAST" with payload = "" (when user asks to reorder)
- type "FILTER_MENU" with payload = category slug ("smash", "chicken", "combos", "sides", "drinks", "spicy")`;

  const conversationText = history
    .map((h: any) => `${h.role === 'user' ? 'User' : 'Assistant'}: ${h.text}`)
    .join('\n');

  const inputPrompt = conversationText
    ? `${conversationText}\nUser: ${message}`
    : message;

  try {
    const interaction = await ai.interactions.create({
      model: 'gemini-helium',
      system_instruction: systemInstruction,
      input: inputPrompt,
      store: false,
      generation_config: { thinking_level: 'low' },
      response_format: {
        type: 'text',
        mime_type: 'application/json',
        schema: {
          type: 'object',
          properties: {
            reply: {
              type: 'string',
              description: 'Friendly concise response in Arabic (or English if user wrote in English).',
            },
            actionChips: {
              type: 'array',
              items: {
                type: 'object',
                properties: {
                  labelAr: { type: 'string' },
                  type: {
                    type: 'string',
                    enum: ['ADD_TO_CART', 'APPLY_COUPON', 'TRACK_ORDER', 'REORDER_LAST', 'FILTER_MENU'],
                  },
                  payload: { type: 'string' },
                },
                required: ['labelAr', 'type', 'payload'],
              },
            },
          },
          required: ['reply', 'actionChips'],
        },
      },
    });

    const raw = (interaction.output_text || '').trim();
    const parsed = JSON.parse(raw || '{}');
    const chips: AiActionChip[] = Array.isArray(parsed.actionChips)
      ? parsed.actionChips.slice(0, 3).map((chip: any, idx: number) => ({
          id: `chip-${Date.now()}-${idx}`,
          labelAr: String(chip.labelAr || ''),
          type: chip.type,
          payload: String(chip.payload || ''),
        }))
      : [];

    res.json({
      reply: String(parsed.reply || 'أهلاً بك في R7 Burger! كيف أساعدك في اختيار وجبتك اليوم؟'),
      actionChips: chips,
    });
  } catch (err: any) {
    console.error('Gemini AI Chat Error:', err?.message || err);
    res.status(502).json({
      error: 'تعذّر الاتصال بالمساعد الذكي حالياً. يرجى المحاولة بعد قليل.',
      details: err?.message,
    });
  }
});

// -----------------------------------------------------------------------------
// Vite Dev Middleware / Production Static Serving
// -----------------------------------------------------------------------------
const port = Number(process.env.PORT || 3000);
const isProd = process.env.NODE_ENV === 'production';

async function startServer() {
  if (!isProd) {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.resolve(__dirname, 'dist');
    if (fs.existsSync(distPath)) {
      app.use(express.static(distPath));
      app.get('*', (_req, res) => {
        res.sendFile(path.join(distPath, 'index.html'));
      });
    }
  }

  app.listen(port, '0.0.0.0', () => {
    console.log(`R7 Burger server listening on http://localhost:${port}`);
  });
}

startServer();
