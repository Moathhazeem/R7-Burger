import React, { createContext, useContext, useEffect, useMemo, useState, useCallback } from 'react';
import {
  BASE_DELIVERY_FEE,
  COUPONS,
  DEFAULT_ADDRESSES,
  FREE_DELIVERY_THRESHOLD,
  INITIAL_PAST_ORDERS,
  MENU_ITEMS,
} from '../shared/catalog';
import type {
  Address,
  AiActionChip,
  AppNotification,
  AppView,
  CartItem,
  ChatMessage,
  Coupon,
  MenuItem,
  ModifierOption,
  Order,
  OrderReview,
  OrderStatus,
  PaymentMethod,
  RecommendationItem,
  SpiceLevel,
  ThemeMode,
  UserInteraction,
  UserProfile,
} from '../types';

const STORAGE_KEY = 'r7_burger_state_v1';

interface ToastState {
  id: number;
  message: string;
  tone: 'success' | 'error' | 'info';
}

interface PersistedState {
  theme: ThemeMode;
  hasSeenOnboarding: boolean;
  user: UserProfile;
  cart: CartItem[];
  appliedCoupon: Coupon | null;
  favorites: string[];
  addresses: Address[];
  selectedAddressId: string;
  orders: Order[];
  notifications: AppNotification[];
  chatMessages: ChatMessage[];
  interactions: UserInteraction[];
}

const DEFAULT_USER: UserProfile = {
  isAuthenticated: false,
  isGuest: true,
  id: 'guest-user',
  name: 'ضيف R7',
  email: '',
  phone: '',
  loyaltyPoints: 180,
  notificationsEnabled: true,
};

const DEFAULT_NOTIFICATIONS: AppNotification[] = [
  {
    id: 'notif-1',
    titleAr: 'خصم السهرة جاهز لك',
    bodyAr: 'استخدم الكوبون R7WELCOME واحصل على خصم 20% على طلبك القادم.',
    createdAt: 'منذ 12 دقيقة',
    read: false,
    type: 'offer',
  },
  {
    id: 'notif-2',
    titleAr: 'توصية ذكية لهذا المساء',
    bodyAr: 'بناءً على طلباتك السابقة، نقترح عليك كومبو السهرة مع فرايز الشيدر.',
    createdAt: 'منذ ساعة',
    read: false,
    type: 'ai',
  },
  {
    id: 'notif-3',
    titleAr: 'تم توصيل طلبك R7-1041',
    bodyAr: 'شكراً لتقييمك الرائع! كسبت 45 نقطة ولاء جديدة.',
    createdAt: 'الأمس',
    read: true,
    type: 'order',
    orderId: 'ord-r7-1041',
  },
];

const INITIAL_CHAT: ChatMessage[] = [
  {
    id: 'msg-welcome',
    role: 'assistant',
    text: 'أهلاً بك في R7 Burger! أقدر أرشّح لك أفضل وجبة حسب ذوقك، أشرح لك المكونات والحساسية، أو أطبّق لك أقوى كوبون متاح.',
    timestamp: 'الآن',
    actionChips: [
      { id: 'init-1', labelAr: 'أفضل وجبة لشخصين', type: 'ADD_TO_CART', payload: 'item-night-combo' },
      { id: 'init-2', labelAr: 'طبّق خصم R7WELCOME', type: 'APPLY_COUPON', payload: 'R7WELCOME' },
      { id: 'init-3', labelAr: 'اعرض البرجر الحار', type: 'FILTER_MENU', payload: 'spicy' },
    ],
  },
];

function loadInitialState(): PersistedState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<PersistedState>;
      const migrateDefaultAddress = (addr: Address): Address => {
        if (addr.id === 'addr-home' && addr.city === 'رام الله') {
          return { ...DEFAULT_ADDRESSES[0], isDefault: addr.isDefault };
        }
        if (addr.id === 'addr-work' && addr.city === 'رام الله') {
          return { ...DEFAULT_ADDRESSES[1], isDefault: addr.isDefault };
        }
        return addr;
      };
      const migratedAddresses =
        Array.isArray(parsed.addresses) && parsed.addresses.length > 0
          ? parsed.addresses.map(migrateDefaultAddress)
          : DEFAULT_ADDRESSES;
      const migratedOrders =
        Array.isArray(parsed.orders) && parsed.orders.length > 0
          ? parsed.orders.map((order) => ({
              ...order,
              address: order.address ? migrateDefaultAddress(order.address) : DEFAULT_ADDRESSES[0],
            }))
          : INITIAL_PAST_ORDERS;
      return {
        theme: parsed.theme === 'dark' ? 'dark' : 'light',
        hasSeenOnboarding: Boolean(parsed.hasSeenOnboarding),
        user: parsed.user ?? DEFAULT_USER,
        cart: Array.isArray(parsed.cart) ? parsed.cart : [],
        appliedCoupon: parsed.appliedCoupon ?? null,
        favorites: Array.isArray(parsed.favorites) ? parsed.favorites : ['item-r7-double-smash', 'item-truffle-mushroom'],
        addresses: migratedAddresses,
        selectedAddressId: parsed.selectedAddressId ?? migratedAddresses[0].id,
        orders: migratedOrders,
        notifications: Array.isArray(parsed.notifications) ? parsed.notifications : DEFAULT_NOTIFICATIONS,
        chatMessages: Array.isArray(parsed.chatMessages) && parsed.chatMessages.length > 0 ? parsed.chatMessages : INITIAL_CHAT,
        interactions: Array.isArray(parsed.interactions) ? parsed.interactions : [],
      };
    }
  } catch {
    // Fallback to defaults if localStorage is corrupted
  }
  return {
    theme: 'light',
    hasSeenOnboarding: false,
    user: DEFAULT_USER,
    cart: [],
    appliedCoupon: null,
    favorites: ['item-r7-double-smash', 'item-truffle-mushroom'],
    addresses: DEFAULT_ADDRESSES,
    selectedAddressId: DEFAULT_ADDRESSES[0].id,
    orders: INITIAL_PAST_ORDERS,
    notifications: DEFAULT_NOTIFICATIONS,
    chatMessages: INITIAL_CHAT,
    interactions: [],
  };
}

interface AppContextValue {
  theme: ThemeMode;
  toggleTheme: () => void;
  hasSeenOnboarding: boolean;
  completeOnboarding: (userOverride?: Partial<UserProfile>) => void;
  reopenOnboarding: () => void;
  user: UserProfile;
  signOut: () => void;
  updateProfile: (patch: { name: string; email: string; phone: string }) => void;
  updateAvatar: (avatarUrl: string | undefined) => void;
  toggleNotificationsEnabled: () => void;
  deleteAccount: () => void;

  view: AppView;
  setView: (v: AppView) => void;
  activeCategory: string;
  setActiveCategory: (cat: string) => void;
  spicyOnly: boolean;
  setSpicyOnly: (val: boolean) => void;
  searchQuery: string;
  setSearchQuery: (q: string) => void;

  selectedMeal: MenuItem | null;
  openMealBuilder: (item: MenuItem) => void;
  closeMealBuilder: () => void;
  routePath: string;
  navigate: (path: string) => void;
  goBack: () => void;

  setCartOpen: (open: boolean) => void;
  cart: CartItem[];
  interactions: UserInteraction[];
  cartCount: number;
  subtotal: number;
  discount: number;
  deliveryFee: number;
  total: number;
  appliedCoupon: Coupon | null;
  addToCart: (
    item: MenuItem,
    options?: {
      quantity?: number;
      spiceLevel?: SpiceLevel;
      modifiers?: ModifierOption[];
      kitchenNote?: string;
      silent?: boolean;
    }
  ) => void;
  updateCartQty: (uid: string, delta: number) => void;
  removeFromCart: (uid: string) => void;
  clearCart: () => void;
  applyCoupon: (code: string) => Promise<{ valid: boolean; messageAr: string }>;
  removeCoupon: () => void;

  favorites: string[];
  toggleFavorite: (itemId: string) => void;

  addresses: Address[];
  selectedAddressId: string;
  setSelectedAddressId: (id: string) => void;
  addAddress: (addr: Omit<Address, 'id'>) => Address;
  deleteAddress: (id: string) => void;

  orders: Order[];
  activeOrderId: string | null;
  setActiveOrderId: (id: string | null) => void;
  placeOrder: (paymentMethod: PaymentMethod, idempotencyKey: string) => Promise<Order | null>;
  cancelOrder: (orderId: string, reason: string) => Promise<boolean>;
  advanceOrderStatus: (orderId: string, status: OrderStatus) => Promise<void>;
  submitOrderReview: (orderId: string, review: Omit<OrderReview, 'createdAt'>) => void;
  reorderOrder: (order: Order) => void;

  homeRecommendations: RecommendationItem[];
  cartRecommendations: RecommendationItem[];
  refreshRecommendations: () => void;

  notifications: AppNotification[];
  unreadCount: number;
  markAllNotificationsRead: () => void;

  isAiChatOpen: boolean;
  setAiChatOpen: (open: boolean) => void;
  chatMessages: ChatMessage[];
  aiLoading: boolean;
  sendAiMessage: (text: string) => Promise<void>;
  executeActionChip: (chip: AiActionChip) => void;
  clearChat: () => void;

  toast: ToastState | null;
  showToast: (message: string, tone?: ToastState['tone']) => void;
}

const AppContext = createContext<AppContextValue | null>(null);

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<PersistedState>(loadInitialState);
  const [view, setView] = useState<AppView>('home');
  const [activeCategory, setActiveCategory] = useState<string>('cat-all');
  const [spicyOnly, setSpicyOnly] = useState<boolean>(false);
  const [searchQuery, setSearchQuery] = useState<string>('');
  const [routePath, setRoutePath] = useState(() => window.location.pathname);
  const [selectedMeal, setSelectedMeal] = useState<MenuItem | null>(() => {
    const slug = window.location.pathname.match(/^\/menu\/([^/]+)$/)?.[1];
    if (!slug) return null;
    const decoded = decodeURIComponent(slug);
    return MENU_ITEMS.find((item) => item.slug === decoded || item.id === decoded) ?? null;
  });
  const [isAiChatOpen, setAiChatOpen] = useState<boolean>(false);
  const [activeOrderId, setActiveOrderId] = useState<string | null>(() => {
    const init = loadInitialState();
    const ongoing = init.orders.find((o) => o.status !== 'delivered' && o.status !== 'cancelled');
    return ongoing ? ongoing.id : init.orders[0]?.id ?? null;
  });
  const [homeRecommendations, setHomeRecommendations] = useState<RecommendationItem[]>([]);
  const [cartRecommendations, setCartRecommendations] = useState<RecommendationItem[]>([]);
  const [aiLoading, setAiLoading] = useState<boolean>(false);
  const [toast, setToast] = useState<ToastState | null>(null);

  const showToast = useCallback((message: string, tone: ToastState['tone'] = 'info') => {
    const id = Date.now();
    setToast({ id, message, tone });
    setTimeout(() => {
      setToast((curr) => (curr?.id === id ? null : curr));
    }, 3000);
  }, []);

  const syncRoute = useCallback((path: string) => {
    setRoutePath(path);
    const slug = path.match(/^\/menu\/([^/]+)$/)?.[1];
    const decoded = slug ? decodeURIComponent(slug) : '';
    setSelectedMeal(decoded ? MENU_ITEMS.find((item) => item.slug === decoded || item.id === decoded) ?? null : null);
    window.scrollTo({ top: 0, behavior: 'auto' });
  }, []);

  const navigate = useCallback((path: string) => {
    if (window.location.pathname !== path) window.history.pushState({ r7App: true }, '', path);
    syncRoute(path);
  }, [syncRoute]);

  const goBack = useCallback(() => {
    if (window.history.state?.r7App) window.history.back();
    else navigate('/');
  }, [navigate]);

  const setCartOpen = useCallback((open: boolean) => {
    if (open) navigate('/cart');
    else goBack();
  }, [goBack, navigate]);

  useEffect(() => {
    const handlePopState = () => syncRoute(window.location.pathname);
    window.addEventListener('popstate', handlePopState);
    return () => window.removeEventListener('popstate', handlePopState);
  }, [syncRoute]);

  // Sync Tailwind v4 dark class on <html>
  useEffect(() => {
    const root = document.documentElement;
    if (state.theme === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [state.theme]);

  // Persist to localStorage
  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Ignore quota errors
    }
  }, [state]);

  const recordInteraction = useCallback((itemId: string, action: UserInteraction['action']) => {
    setState((prev) => ({
      ...prev,
      interactions: [...prev.interactions.slice(-49), { itemId, action, timestamp: Date.now() }],
    }));
  }, []);

  // Fetch hybrid AI recommendations from server
  const refreshRecommendations = useCallback(async () => {
    const recentOrderIds = state.orders
      .flatMap((o) => o.items.map((l) => l.menuItem.id))
      .slice(0, 8);
    const params = new URLSearchParams({
      favorites: state.favorites.join(','),
      recentOrders: recentOrderIds.join(','),
      hour: String(new Date().getHours()),
    });
    try {
      const res = await fetch(`/api/recommendations/home?${params.toString()}`);
      if (res.ok) {
        const data = await res.json();
        setHomeRecommendations(data.recommendations || []);
      }
    } catch {
      // Keep previous recommendations
    }
  }, [state.favorites, state.orders]);

  useEffect(() => {
    refreshRecommendations();
  }, [refreshRecommendations]);

  useEffect(() => {
    const itemIds = state.cart.map((c) => c.menuItem.slug);
    fetch('/api/recommendations/cart', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ itemIds }),
    })
      .then((r) => (r.ok ? r.json() : null))
      .then((data) => {
        if (data?.recommendations) setCartRecommendations(data.recommendations);
      })
      .catch(() => {});
  }, [state.cart]);

  // Calculations
  const subtotal = useMemo(
    () => state.cart.reduce((sum, item) => sum + item.unitTotal * item.quantity, 0),
    [state.cart]
  );

  const cartCount = useMemo(
    () => state.cart.reduce((sum, item) => sum + item.quantity, 0),
    [state.cart]
  );

  const { discount, deliveryFee } = useMemo(() => {
    let disc = 0;
    let freeDel = subtotal >= FREE_DELIVERY_THRESHOLD;
    const c = state.appliedCoupon;
    if (c && subtotal >= c.minOrder) {
      if (c.discountType === 'free_delivery') {
        freeDel = true;
      } else if (c.discountType === 'percent') {
        disc = Math.round(((subtotal * c.value) / 100) * 100) / 100;
        if (c.maxDiscount) disc = Math.min(disc, c.maxDiscount);
      } else {
        disc = c.value;
      }
    }
    disc = Math.min(subtotal, disc);
    return {
      discount: disc,
      deliveryFee: state.cart.length === 0 ? 0 : freeDel ? 0 : BASE_DELIVERY_FEE,
    };
  }, [subtotal, state.appliedCoupon, state.cart.length]);

  const total = Math.max(0, subtotal - discount + deliveryFee);

  const unreadCount = useMemo(
    () =>
      state.user.notificationsEnabled === false
        ? 0
        : state.notifications.filter((n) => !n.read).length,
    [state.notifications, state.user.notificationsEnabled]
  );

  const toggleTheme = useCallback(() => {
    setState((prev) => ({ ...prev, theme: prev.theme === 'dark' ? 'light' : 'dark' }));
  }, []);

  const completeOnboarding = useCallback((userOverride?: Partial<UserProfile>) => {
    setState((prev) => ({
      ...prev,
      hasSeenOnboarding: true,
      user: userOverride ? { ...prev.user, ...userOverride } : prev.user,
    }));
  }, []);

  const reopenOnboarding = useCallback(() => {
    setState((prev) => ({ ...prev, hasSeenOnboarding: false }));
  }, []);

  const signOut = useCallback(() => {
    setState((prev) => ({ ...prev, user: DEFAULT_USER, hasSeenOnboarding: false }));
    setView('home');
  }, []);

  const updateProfile = useCallback(
    (patch: { name: string; email: string; phone: string }) => {
      setState((prev) => ({
        ...prev,
        user: {
          ...prev.user,
          name: patch.name.trim() || prev.user.name,
          email: patch.email.trim(),
          phone: patch.phone.trim(),
          isGuest: false,
          isAuthenticated: true,
        },
      }));
      showToast('تم حفظ بيانات حسابك بنجاح', 'success');
    },
    [showToast]
  );

  const updateAvatar = useCallback(
    (avatarUrl: string | undefined) => {
      setState((prev) => ({
        ...prev,
        user: { ...prev.user, avatarUrl },
      }));
      showToast(avatarUrl ? 'تم تحديث صورة حسابك بنجاح' : 'تمت إزالة صورة الحساب', 'success');
    },
    [showToast]
  );

  const toggleNotificationsEnabled = useCallback(() => {
    setState((prev) => {
      const next = prev.user.notificationsEnabled === false ? true : false;
      showToast(next ? 'تم تفعيل الإشعارات' : 'تم إيقاف الإشعارات', 'info');
      return {
        ...prev,
        user: { ...prev.user, notificationsEnabled: next },
      };
    });
  }, [showToast]);

  const deleteAccount = useCallback(() => {
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignore storage errors
    }
    setState({
      theme: state.theme,
      hasSeenOnboarding: false,
      user: DEFAULT_USER,
      cart: [],
      appliedCoupon: null,
      favorites: [],
      addresses: DEFAULT_ADDRESSES,
      selectedAddressId: DEFAULT_ADDRESSES[0].id,
      orders: [],
      notifications: [],
      chatMessages: INITIAL_CHAT,
      interactions: [],
    });
    setActiveOrderId(null);
    setView('home');
    showToast('تم حذف الحساب وجميع بياناته', 'info');
  }, [state.theme, showToast]);

  const openMealBuilder = useCallback(
    (item: MenuItem) => {
      setSelectedMeal(item);
      navigate(`/menu/${encodeURIComponent(item.slug)}`);
      recordInteraction(item.id, 'view');
    },
    [navigate, recordInteraction]
  );

  const closeMealBuilder = useCallback(() => goBack(), [goBack]);

  const addToCart = useCallback(
    (
      item: MenuItem,
      options?: {
        quantity?: number;
        spiceLevel?: SpiceLevel;
        modifiers?: ModifierOption[];
        kitchenNote?: string;
        silent?: boolean;
      }
    ) => {
      const qty = options?.quantity ?? 1;
      const spice = options?.spiceLevel ?? 'mild';
      const mods = options?.modifiers ?? [];
      const note = options?.kitchenNote ?? '';
      const modTotal = mods.reduce((s, m) => s + m.price, 0);
      const unitTotal = item.price + modTotal;
      const modKey = mods
        .map((m) => m.id)
        .sort()
        .join(',');
      const uid = `${item.id}::${spice}::${modKey}::${note.trim()}`;

      setState((prev) => {
        const idx = prev.cart.findIndex((c) => c.uid === uid);
        const nextCart =
          idx >= 0
            ? prev.cart.map((c, i) => (i === idx ? { ...c, quantity: c.quantity + qty } : c))
            : [
                ...prev.cart,
                { uid, menuItem: item, quantity: qty, spiceLevel: spice, selectedModifiers: mods, kitchenNote: note, unitTotal },
              ];
        return { ...prev, cart: nextCart };
      });
      recordInteraction(item.id, 'add_to_cart');
      if (!options?.silent) {
        showToast(`أُضيف "${item.nameAr}" إلى السلة`, 'success');
      }
    },
    [recordInteraction, showToast]
  );

  const updateCartQty = useCallback((uid: string, delta: number) => {
    setState((prev) => ({
      ...prev,
      cart: prev.cart
        .map((c) => (c.uid === uid ? { ...c, quantity: c.quantity + delta } : c))
        .filter((c) => c.quantity > 0),
    }));
  }, []);

  const removeFromCart = useCallback((uid: string) => {
    setState((prev) => ({
      ...prev,
      cart: prev.cart.filter((c) => c.uid !== uid),
    }));
  }, []);

  const clearCart = useCallback(() => {
    setState((prev) => ({ ...prev, cart: [], appliedCoupon: null }));
  }, []);

  const applyCoupon = useCallback(
    async (code: string): Promise<{ valid: boolean; messageAr: string }> => {
      try {
        const res = await fetch('/api/coupons/validate', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ code, subtotal }),
        });
        const data = await res.json();
        if (data.valid && data.coupon) {
          setState((prev) => ({ ...prev, appliedCoupon: data.coupon }));
          showToast(data.messageAr, 'success');
          return { valid: true, messageAr: data.messageAr };
        }
        showToast(data.messageAr || 'كوبون غير صالح', 'error');
        return { valid: false, messageAr: data.messageAr || 'كوبون غير صالح' };
      } catch {
        // Offline fallback check
        const match = COUPONS.find((c) => c.code === code.trim().toUpperCase());
        if (match && subtotal >= match.minOrder) {
          setState((prev) => ({ ...prev, appliedCoupon: match }));
          return { valid: true, messageAr: `تم تطبيق ${match.code}` };
        }
        return { valid: false, messageAr: 'تعذر التحقق من الكوبون حالياً' };
      }
    },
    [subtotal, showToast]
  );

  const removeCoupon = useCallback(() => {
    setState((prev) => ({ ...prev, appliedCoupon: null }));
  }, []);

  const toggleFavorite = useCallback(
    (itemId: string) => {
      setState((prev) => {
        const exists = prev.favorites.includes(itemId);
        return {
          ...prev,
          favorites: exists ? prev.favorites.filter((id) => id !== itemId) : [...prev.favorites, itemId],
        };
      });
      recordInteraction(itemId, 'favorite');
    },
    [recordInteraction]
  );

  const addAddress = useCallback((addr: Omit<Address, 'id'>): Address => {
    const newAddr: Address = { ...addr, id: `addr-${Date.now()}` };
    setState((prev) => ({
      ...prev,
      addresses: [newAddr, ...prev.addresses],
      selectedAddressId: newAddr.id,
    }));
    showToast('تم حفظ العنوان الجديد', 'success');
    return newAddr;
  }, [showToast]);

  const deleteAddress = useCallback(
    (id: string) => {
      setState((prev) => {
        if (prev.addresses.length <= 1) {
          showToast('يجب الإبقاء على عنوان واحد على الأقل', 'error');
          return prev;
        }
        const nextAddresses = prev.addresses.filter((a) => a.id !== id);
        const nextSelected =
          prev.selectedAddressId === id ? nextAddresses[0].id : prev.selectedAddressId;
        showToast('تم حذف العنوان', 'info');
        return {
          ...prev,
          addresses: nextAddresses,
          selectedAddressId: nextSelected,
        };
      });
    },
    [showToast]
  );

  const placeOrder = useCallback(
    async (paymentMethod: PaymentMethod, idempotencyKey: string): Promise<Order | null> => {
      const address =
        state.addresses.find((a) => a.id === state.selectedAddressId) ?? state.addresses[0];
      if (!address || state.cart.length === 0) return null;

      try {
        const res = await fetch('/api/orders', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Idempotency-Key': idempotencyKey,
          },
          body: JSON.stringify({
            items: state.cart,
            address,
            paymentMethod,
            couponCode: state.appliedCoupon?.code,
            idempotencyKey,
            user: { name: state.user.name, email: state.user.email, phone: state.user.phone },
          }),
        });
        const data = await res.json();
        if (!res.ok || !data.order) {
          showToast(data.error || 'تعذر إرسال الطلب', 'error');
          return null;
        }
        const createdOrder: Order = data.order;
        setState((prev) => ({
          ...prev,
          orders: [createdOrder, ...prev.orders.filter((o) => o.id !== createdOrder.id)],
          cart: [],
          appliedCoupon: null,
          user: {
            ...prev.user,
            loyaltyPoints: prev.user.loyaltyPoints + Math.round(createdOrder.total),
          },
          notifications:
            prev.user.notificationsEnabled === false
              ? prev.notifications
              : [
                  {
                    id: `notif-${Date.now()}`,
                    titleAr: `تم تأكيد طلبك ${createdOrder.orderNumber}`,
                    bodyAr: `بدأ المطبخ بتجهيز وجبتك. الوقت المتوقع للتوصيل ${createdOrder.etaMinutes} دقيقة.`,
                    createdAt: 'الآن',
                    read: false,
                    type: 'order',
                    orderId: createdOrder.id,
                  },
                  ...prev.notifications,
                ],
        }));
        setActiveOrderId(createdOrder.id);
        setView('tracking');
        showToast(`تم تأكيد الطلب ${createdOrder.orderNumber}!`, 'success');
        return createdOrder;
      } catch {
        showToast('حدث خطأ في الاتصال بالخادم', 'error');
        return null;
      }
    },
    [state.addresses, state.appliedCoupon, state.cart, state.selectedAddressId, showToast]
  );

  const cancelOrder = useCallback(
    async (orderId: string, reason: string): Promise<boolean> => {
      try {
        const res = await fetch(`/api/orders/${orderId}/cancel`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ reason }),
        });
        if (!res.ok) {
          const data = await res.json();
          showToast(data.error || 'لا يمكن إلغاء هذا الطلب', 'error');
          return false;
        }
        setState((prev) => ({
          ...prev,
          orders: prev.orders.map((o) =>
            o.id === orderId ? { ...o, status: 'cancelled', cancelReason: reason } : o
          ),
        }));
        showToast('تم إلغاء الطلب بنجاح', 'info');
        return true;
      } catch {
        showToast('تعذر إلغاء الطلب حالياً', 'error');
        return false;
      }
    },
    [showToast]
  );

  const advanceOrderStatus = useCallback(async (orderId: string, status: OrderStatus) => {
    const statusOrder: OrderStatus[] = ['confirmed', 'preparing', 'out_for_delivery', 'delivered'];
    const targetIdx = statusOrder.indexOf(status);
    const nowTime = new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' });

    fetch(`/api/orders/${orderId}/advance`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status }),
    }).catch(() => {});

    setState((prev) => ({
      ...prev,
      orders: prev.orders.map((o) => {
        if (o.id !== orderId) return o;
        return {
          ...o,
          status,
          etaMinutes: status === 'preparing' ? 18 : status === 'out_for_delivery' ? 9 : 0,
          timeline: o.timeline.map((step, i) => ({
            ...step,
            completed: i <= targetIdx,
            timestamp: i === targetIdx ? nowTime : step.timestamp,
          })),
        };
      }),
    }));
  }, []);

  const submitOrderReview = useCallback(
    (orderId: string, review: Omit<OrderReview, 'createdAt'>) => {
      const fullReview: OrderReview = { ...review, createdAt: new Date().toISOString() };
      void fetch(`/api/orders/${orderId}/review`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(review),
      }).catch(() => {});
      setState((prev) => ({
        ...prev,
        orders: prev.orders.map((o) => (o.id === orderId ? { ...o, review: fullReview } : o)),
        user: { ...prev.user, loyaltyPoints: prev.user.loyaltyPoints + 25 },
      }));
      showToast('شكراً لتقييمك! تمت إضافة 25 نقطة ولاء.', 'success');
    },
    [showToast]
  );

  const reorderOrder = useCallback(
    (order: Order) => {
      order.items.forEach((line) => {
        addToCart(line.menuItem, {
          quantity: line.quantity,
          spiceLevel: line.spiceLevel,
          modifiers: line.selectedModifiers,
          kitchenNote: line.kitchenNote,
          silent: true,
        });
      });
      setCartOpen(true);
      showToast(`تمت إعادة إضافة أصناف الطلب ${order.orderNumber} للسلة`, 'success');
    },
    [addToCart, showToast]
  );

  const markAllNotificationsRead = useCallback(() => {
    setState((prev) => ({
      ...prev,
      notifications: prev.notifications.map((n) => ({ ...n, read: true })),
    }));
  }, []);

  const executeActionChip = useCallback(
    (chip: AiActionChip) => {
      if (chip.type === 'ADD_TO_CART' && chip.payload) {
        const found = MENU_ITEMS.find((m) => m.id === chip.payload || m.slug === chip.payload);
        if (found) {
          addToCart(found);
          setCartOpen(true);
        }
      } else if (chip.type === 'APPLY_COUPON' && chip.payload) {
        applyCoupon(chip.payload);
        setCartOpen(true);
      } else if (chip.type === 'TRACK_ORDER') {
        if (chip.payload) setActiveOrderId(chip.payload);
        setAiChatOpen(false);
        setView('tracking');
      } else if (chip.type === 'REORDER_LAST') {
        const last = state.orders[0];
        if (last) {
          reorderOrder(last);
          setAiChatOpen(false);
        }
      } else if (chip.type === 'FILTER_MENU' && chip.payload) {
        setAiChatOpen(false);
        setView('home');
        if (chip.payload === 'spicy') {
          setSpicyOnly(true);
          setActiveCategory('cat-all');
        } else {
          setSpicyOnly(false);
          setActiveCategory(`cat-${chip.payload}`);
        }
      }
    },
    [addToCart, applyCoupon, reorderOrder, state.orders]
  );

  const sendAiMessage = useCallback(
    async (text: string) => {
      const trimmed = text.trim();
      if (!trimmed) return;
      const nowTime = new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' });
      const userMsg: ChatMessage = {
        id: `u-${Date.now()}`,
        role: 'user',
        text: trimmed,
        timestamp: nowTime,
      };
      setState((prev) => ({ ...prev, chatMessages: [...prev.chatMessages, userMsg] }));
      setAiLoading(true);

      const activeOrder = state.orders.find((o) => o.status !== 'delivered' && o.status !== 'cancelled') ?? null;

      try {
        const sessionId = localStorage.getItem('r7_chat_session_id');
        const res = await fetch('/api/chat', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            message: trimmed,
            sessionId,
            cart: state.cart.map((c) => ({
              menuItem: { id: c.menuItem.id, slug: c.menuItem.slug },
              quantity: c.quantity,
              selectedModifiers: c.selectedModifiers.map((modifier) => ({ id: modifier.id, nameEn: modifier.nameEn, nameAr: modifier.nameAr })),
            })),
            activeOrder: activeOrder
              ? { id: activeOrder.id, number: activeOrder.orderNumber, status: activeOrder.status, eta: activeOrder.etaMinutes }
              : null,
            history: state.chatMessages.slice(-6).map((m) => ({ role: m.role, text: m.text })),
          }),
        });
        const data = await res.json();
        if (!res.ok) {
          throw new Error(data.error || 'تعذر الرد حالياً');
        }
        if (typeof data.sessionId === 'string') localStorage.setItem('r7_chat_session_id', data.sessionId);
        const assistantMsg: ChatMessage = {
          id: `a-${Date.now()}`,
          role: 'assistant',
          text: data.reply,
          timestamp: new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' }),
          actionChips: data.actionChips || [],
        };
        setState((prev) => ({ ...prev, chatMessages: [...prev.chatMessages, assistantMsg] }));
      } catch (err: any) {
        const errMsg: ChatMessage = {
          id: `e-${Date.now()}`,
          role: 'assistant',
          text: err?.message || 'تعذّر الاتصال بالمساعد الذكي حالياً. يرجى المحاولة لاحقاً.',
          timestamp: new Date().toLocaleTimeString('ar-PS', { hour: '2-digit', minute: '2-digit' }),
          isError: true,
        };
        setState((prev) => ({ ...prev, chatMessages: [...prev.chatMessages, errMsg] }));
      } finally {
        setAiLoading(false);
      }
    },
    [state.cart, state.chatMessages, state.orders]
  );

  const clearChat = useCallback(() => {
    localStorage.removeItem('r7_chat_session_id');
    setState((prev) => ({ ...prev, chatMessages: INITIAL_CHAT }));
  }, []);

  const value: AppContextValue = {
    theme: state.theme,
    toggleTheme,
    hasSeenOnboarding: state.hasSeenOnboarding,
    completeOnboarding,
    reopenOnboarding,
    user: state.user,
    signOut,
    updateProfile,
    updateAvatar,
    toggleNotificationsEnabled,
    deleteAccount,
    view,
    setView,
    activeCategory,
    setActiveCategory,
    spicyOnly,
    setSpicyOnly,
    searchQuery,
    setSearchQuery,
    selectedMeal,
    openMealBuilder,
    closeMealBuilder,
    routePath,
    navigate,
    goBack,
    setCartOpen,
    cart: state.cart,
    interactions: state.interactions,
    cartCount,
    subtotal,
    discount,
    deliveryFee,
    total,
    appliedCoupon: state.appliedCoupon,
    addToCart,
    updateCartQty,
    removeFromCart,
    clearCart,
    applyCoupon,
    removeCoupon,
    favorites: state.favorites,
    toggleFavorite,
    addresses: state.addresses,
    selectedAddressId: state.selectedAddressId,
    setSelectedAddressId: (id) => setState((prev) => ({ ...prev, selectedAddressId: id })),
    addAddress,
    deleteAddress,
    orders: state.orders,
    activeOrderId,
    setActiveOrderId,
    placeOrder,
    cancelOrder,
    advanceOrderStatus,
    submitOrderReview,
    reorderOrder,
    homeRecommendations,
    cartRecommendations,
    refreshRecommendations,
    notifications: state.notifications,
    unreadCount,
    markAllNotificationsRead,
    isAiChatOpen,
    setAiChatOpen,
    chatMessages: state.chatMessages,
    aiLoading,
    sendAiMessage,
    executeActionChip,
    clearChat,
    toast,
    showToast,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
}

export function useApp() {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used within AppProvider');
  return ctx;
}
