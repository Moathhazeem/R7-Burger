import { useRef, useState, type ChangeEvent } from 'react';
import {
  Bell,
  Camera,
  CheckCircle2,
  Copy,
  Heart,
  LocateFixed,
  LogOut,
  Mail,
  MapPin,
  Moon,
  PencilLine,
  Phone,
  Plus,
  RotateCcw,
  Star,
  Sun,
  Tag,
  Trash2,
  User,
  X,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { COUPONS, MENU_ITEMS } from '../shared/catalog';
import { FoodImage } from './FoodImage';

const STATUS_AR: Record<string, string> = {
  confirmed: 'تم التأكيد',
  preparing: 'قيد التحضير',
  out_for_delivery: 'خرج للتوصيل',
  delivered: 'مكتمل',
  cancelled: 'ملغي',
};

export function OrdersView() {
  const { orders, setActiveOrderId, setView, reorderOrder } = useApp();
  const [filter, setFilter] = useState<'all' | 'active' | 'delivered' | 'cancelled'>('all');

  const filtered = orders.filter((o) => {
    if (filter === 'all') return true;
    if (filter === 'active') return o.status !== 'delivered' && o.status !== 'cancelled';
    return o.status === filter;
  });

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <div className="flex flex-col gap-3">
        <h1 className="text-lg font-extrabold">سجل الطلبات</h1>
        <div className="flex items-center gap-1 p-1 rounded-xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10">
          {[
            { k: 'all', l: 'الكل' },
            { k: 'active', l: 'النشطة' },
            { k: 'delivered', l: 'المكتملة' },
            { k: 'cancelled', l: 'الملغاة' },
          ].map((tab) => (
            <button
              key={tab.k}
              onClick={() => setFilter(tab.k as any)}
              className={`h-8 px-3 rounded-lg text-xs font-semibold transition-colors cursor-pointer ${
                filter === tab.k
                  ? 'bg-[#D62828] text-white'
                  : 'text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65'
              }`}
            >
              {tab.l}
            </button>
          ))}
        </div>
      </div>

      {filtered.length === 0 ? (
        <div className="p-12 text-center rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3">
          <p className="font-semibold">لا توجد طلبات ضمن هذا التصنيف</p>
          <button
            onClick={() => setView('home')}
            className="h-10 px-5 rounded-xl bg-[#D62828] text-white text-sm font-semibold cursor-pointer"
          >
            اطلب الآن
          </button>
        </div>
      ) : (
        <div className="space-y-4">
          {filtered.map((order) => (
            <article
              key={order.id}
              className="p-5 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 space-y-4"
            >
              <div className="flex flex-wrap items-center justify-between gap-2 pb-3 border-b border-[#0D0D0D]/6 dark:border-white/8">
                <div>
                  <div className="font-bold text-base tabular-nums">{order.orderNumber}</div>
                  <div className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
                    {STATUS_AR[order.status]} · {order.address.labelAr}
                  </div>
                </div>
                <div className="text-lg font-extrabold tabular-nums">₪{order.total.toFixed(0)}</div>
              </div>

              <p className="text-sm text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
                {order.items.map((l) => `${l.quantity}× ${l.menuItem.nameAr}`).join(' · ')}
              </p>

              <div className="flex flex-wrap gap-2">
                <button
                  onClick={() => {
                    setActiveOrderId(order.id);
                    setView('tracking');
                  }}
                  className="h-10 px-4 rounded-xl bg-[#0D0D0D] dark:bg-[#FAF3E0] text-white dark:text-[#0D0D0D] text-xs font-semibold cursor-pointer"
                >
                  {order.status === 'delivered' || order.status === 'cancelled' ? 'عرض التفاصيل' : 'تتبع مباشر'}
                </button>
                <button
                  onClick={() => reorderOrder(order)}
                  className="h-10 px-4 rounded-xl bg-[#43A047] text-white text-xs font-semibold flex items-center gap-1.5 cursor-pointer"
                >
                  <RotateCcw className="w-3.5 h-3.5" />
                  <span>إعادة الطلب</span>
                </button>
              </div>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}

export function FavoritesView() {
  const { favorites, toggleFavorite, openMealBuilder, addToCart } = useApp();
  const items = MENU_ITEMS.filter((m) => favorites.includes(m.id));

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <h1 className="text-lg font-extrabold">وجباتك المفضلة</h1>
      {items.length === 0 ? (
        <div className="p-10 text-center rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10">
          <p className="text-xs opacity-70">اضغط على أيقونة القلب لإضافة وجباتك المفضلة هنا.</p>
        </div>
      ) : (
        <div className="grid grid-cols-2 gap-3">
          {items.map((item) => (
            <div
              key={item.id}
              onClick={() => openMealBuilder(item)}
              className="rounded-2xl overflow-hidden bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 cursor-pointer flex flex-col"
            >
              <div className="relative aspect-[4/3]">
                <FoodImage src={item.imageUrl} alt={item.nameAr} className="w-full h-full object-cover" />
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    toggleFavorite(item.id);
                  }}
                  className="absolute top-3 left-3 w-9 h-9 rounded-full bg-black/60 text-white flex items-center justify-center cursor-pointer"
                >
                  <Heart className="w-4 h-4 fill-[#F54749] text-[#F54749]" />
                </button>
              </div>
              <div className="p-4 flex items-center justify-between">
                <div>
                  <h3 className="font-bold text-sm">{item.nameAr}</h3>
                  <div className="text-xs opacity-60 tabular-nums mt-0.5 flex items-center gap-1">
                    <Star className="w-3 h-3 fill-[#FFC700] text-[#FFC700]" />
                    <span>{item.rating}</span> · <span>₪{item.price}</span>
                  </div>
                </div>
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    addToCart(item);
                  }}
                  className="h-9 w-9 rounded-xl bg-[#43A047] text-white flex items-center justify-center cursor-pointer"
                >
                  <Plus className="w-4 h-4" />
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

export function CouponsView() {
  const { applyCoupon, setCartOpen, showToast } = useApp();

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <h1 className="text-lg font-extrabold flex items-center gap-2">
        <Tag className="w-4 h-4 text-[#D62828]" />
        <span>الكوبونات والعروض</span>
      </h1>
      <div className="space-y-3">
        {COUPONS.map((c) => (
          <div
            key={c.code}
            className="p-5 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3"
          >
            <div className="flex items-center justify-between">
              <span className="font-mono font-extrabold text-lg text-[#D62828] dark:text-[#FF6347]">
                {c.code}
              </span>
              <span className="text-xs opacity-60 tabular-nums">ينتهي {c.expiresAt}</span>
            </div>
            <h3 className="font-bold text-base">{c.titleAr}</h3>
            <p className="text-xs text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65 leading-relaxed">
              {c.descriptionAr}
            </p>
            <div className="flex gap-2 pt-1">
              <button
                onClick={async () => {
                  await applyCoupon(c.code);
                  setCartOpen(true);
                }}
                className="flex-1 h-10 rounded-xl bg-[#D62828] text-white text-xs font-semibold cursor-pointer"
              >
                تطبيق على السلة
              </button>
              <button
                onClick={() => {
                  navigator.clipboard?.writeText(c.code);
                  showToast(`تم نسخ الكوبون ${c.code}`, 'success');
                }}
                className="h-10 px-3 rounded-xl border border-[#0D0D0D]/12 dark:border-white/12 flex items-center justify-center cursor-pointer"
              >
                <Copy className="w-4 h-4" />
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

export function NotificationsView() {
  const { notifications, markAllNotificationsRead, setView, setActiveOrderId } = useApp();

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <div className="flex items-center justify-between">
        <h1 className="text-lg font-extrabold flex items-center gap-2">
          <Bell className="w-4 h-4 text-[#D62828]" />
          <span>الإشعارات</span>
        </h1>
        <button
          onClick={markAllNotificationsRead}
          className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347] hover:underline cursor-pointer"
        >
          تحديد الكل كمقروء
        </button>
      </div>
      <div className="divide-y divide-[#0D0D0D]/8 dark:divide-white/8 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10">
        {notifications.map((n) => (
          <div
            key={n.id}
            onClick={() => {
              if (n.orderId) {
                setActiveOrderId(n.orderId);
                setView('tracking');
              }
            }}
            className={`p-4 space-y-1 ${n.orderId ? 'cursor-pointer hover:bg-[#0D0D0D]/3 dark:hover:bg-white/4' : ''} ${
              !n.read ? 'bg-[#D62828]/4' : ''
            }`}
          >
            <div className="flex items-center justify-between gap-2">
              <span className="font-bold text-sm">{n.titleAr}</span>
              <span className="text-xs opacity-55 tabular-nums">{n.createdAt}</span>
            </div>
            <p className="text-xs text-[#0D0D0D]/70 dark:text-[#FAF3E0]/70">{n.bodyAr}</p>
          </div>
        ))}
      </div>
    </div>
  );
}

export function ProfileView() {
  const {
    user,
    theme,
    toggleTheme,
    setView,
    signOut,
    updateUserPrefs,
    updateProfile,
    updateAvatar,
    addresses,
    selectedAddressId,
    setSelectedAddressId,
    addAddress,
    deleteAddress,
    toggleNotificationsEnabled,
    deleteAccount,
    showToast,
  } = useApp();

  const fileInputRef = useRef<HTMLInputElement>(null);
  const [showEditSheet, setShowEditSheet] = useState(false);
  const [showDeleteSheet, setShowDeleteSheet] = useState(false);
  const [showLocationSheet, setShowLocationSheet] = useState(false);

  const [editName, setEditName] = useState(user.name);
  const [editEmail, setEditEmail] = useState(user.email);
  const [editPhone, setEditPhone] = useState(user.phone);
  const [formError, setFormError] = useState('');

  const [pinPos, setPinPos] = useState({ x: 52, y: 46 });
  const [locForm, setLocForm] = useState({
    labelAr: '',
    city: 'نابلس',
    street: '',
    building: '',
    floor: '',
    notes: '',
  });
  const [locError, setLocError] = useState('');
  const [locatingGps, setLocatingGps] = useState(false);

  const notificationsOn = user.notificationsEnabled !== false;

  const handleAvatarSelected = (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    if (!file.type.startsWith('image/')) {
      showToast('يرجى اختيار ملف صورة صالح', 'error');
      return;
    }
    const reader = new FileReader();
    reader.onload = () => {
      const img = new Image();
      img.onload = () => {
        const maxDim = 256;
        const scale = Math.min(1, maxDim / Math.max(img.width, img.height));
        const canvas = document.createElement('canvas');
        canvas.width = Math.max(1, Math.round(img.width * scale));
        canvas.height = Math.max(1, Math.round(img.height * scale));
        const ctx = canvas.getContext('2d');
        if (ctx) {
          ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
          updateAvatar(canvas.toDataURL('image/jpeg', 0.82));
        } else if (typeof reader.result === 'string') {
          updateAvatar(reader.result);
        }
      };
      if (typeof reader.result === 'string') img.src = reader.result;
    };
    reader.readAsDataURL(file);
    e.target.value = '';
  };

  const openEdit = () => {
    setEditName(user.name);
    setEditEmail(user.email);
    setEditPhone(user.phone);
    setFormError('');
    setShowEditSheet(true);
  };

  const handleSaveProfile = () => {
    const trimmedName = editName.trim();
    const trimmedEmail = editEmail.trim();
    if (!trimmedName) {
      setFormError('يرجى إدخال الاسم الكامل.');
      return;
    }
    if (trimmedEmail && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmedEmail)) {
      setFormError('صيغة البريد الإلكتروني غير صحيحة.');
      return;
    }
    updateProfile({
      name: trimmedName,
      email: trimmedEmail,
      phone: editPhone.trim(),
    });
    setShowEditSheet(false);
  };

  const handleUseGps = () => {
    if (!navigator.geolocation) {
      showToast('جهازك لا يدعم تحديد الموقع التلقائي', 'error');
      return;
    }
    setLocatingGps(true);
    navigator.geolocation.getCurrentPosition(
      () => {
        setPinPos({ x: 48, y: 52 });
        setLocForm((prev) => ({
          ...prev,
          street: prev.street || 'موقعي الحالي (تم التحديد عبر GPS)',
        }));
        setLocatingGps(false);
        showToast('تم تحديد موقعك على الخريطة', 'success');
      },
      () => {
        setLocatingGps(false);
        showToast('تعذّر الوصول إلى GPS — اضغط على الخريطة يدوياً', 'info');
      },
      { timeout: 6000 }
    );
  };

  const handleSaveLocation = () => {
    if (!locForm.street.trim()) {
      setLocError('يرجى إدخال اسم الشارع أو الحي.');
      return;
    }
    addAddress({
      labelAr: locForm.labelAr.trim() || 'موقع جديد',
      city: locForm.city.trim() || 'نابلس',
      street: locForm.street.trim(),
      building: locForm.building.trim() || 'مبنى 1',
      floor: locForm.floor.trim() || 'الأرضي',
      notes: locForm.notes.trim(),
      lat: 32.215 + (pinPos.y / 100) * 0.02,
      lng: 35.235 + (pinPos.x / 100) * 0.03,
    });
    setLocForm({ labelAr: '', city: 'نابلس', street: '', building: '', floor: '', notes: '' });
    setLocError('');
    setShowLocationSheet(false);
  };

  const prefTags = [
    { key: 'beef', label: 'لحم أنجوس' },
    { key: 'chicken', label: 'دجاج مقرمش' },
    { key: 'spicy', label: 'نكهات حارة' },
    { key: 'gourmet', label: 'برجر ترافل فاخر' },
    { key: 'combo', label: 'وجبات توفير' },
  ];

  const togglePref = (key: string) => {
    const exists = user.dietaryPrefs.includes(key);
    const next = exists
      ? user.dietaryPrefs.filter((p) => p !== key)
      : [...user.dietaryPrefs, key];
    updateUserPrefs(next);
  };

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <input
        ref={fileInputRef}
        type="file"
        accept="image/*"
        onChange={handleAvatarSelected}
        className="hidden"
      />

      <section className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3">
        <div className="flex items-center justify-between gap-3">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => fileInputRef.current?.click()}
              aria-label="تغيير صورة الحساب الشخصي"
              className="relative w-14 h-14 rounded-2xl bg-[#D62828] text-white flex items-center justify-center shrink-0 overflow-visible cursor-pointer"
            >
              <div className="w-full h-full rounded-2xl overflow-hidden flex items-center justify-center">
                {user.avatarUrl ? (
                  <img
                    src={user.avatarUrl}
                    alt={user.name}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <User className="w-7 h-7" />
                )}
              </div>
              <span className="absolute -bottom-1 -left-1 w-6 h-6 rounded-full bg-white dark:bg-[#222] text-[#D62828] border border-[#0D0D0D]/10 dark:border-white/15 flex items-center justify-center shadow-sm">
                <Camera className="w-3.5 h-3.5" />
              </span>
            </button>
            <div className="min-w-0">
              <h1 className="text-lg font-bold truncate">{user.name}</h1>
              <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 tabular-nums truncate" dir="ltr">
                {user.phone || user.email || 'حساب ضيف'}
              </p>
              <button
                type="button"
                onClick={() => fileInputRef.current?.click()}
                className="text-[11px] font-bold text-[#D62828] dark:text-[#FF6347] mt-0.5 cursor-pointer"
              >
                {user.avatarUrl ? 'تغيير الصورة' : 'إضافة صورة شخصية'}
              </button>
            </div>
          </div>
          <div className="text-left shrink-0">
            <div className="text-[10px] opacity-60">نقاط ولاء R7</div>
            <div className="text-xl font-extrabold text-[#D62828] dark:text-[#FFC700] tabular-nums">
              {user.loyaltyPoints}
            </div>
          </div>
        </div>

        <button
          onClick={openEdit}
          className="w-full h-10 rounded-xl border border-[#0D0D0D]/12 dark:border-white/12 text-xs font-bold flex items-center justify-center gap-2 hover:border-[#D62828]/50 transition-colors cursor-pointer"
        >
          <PencilLine className="w-4 h-4 text-[#D62828]" />
          <span>تعديل الاسم والإيميل ورقم الجوال</span>
        </button>
      </section>

      {/* Saved Locations / Add Location Section */}
      <section className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <h2 className="text-sm font-bold flex items-center gap-1.5">
            <MapPin className="w-4 h-4 text-[#D62828]" />
            <span>عناويني وموقعي للتوصيل</span>
          </h2>
          <button
            onClick={() => {
              setLocError('');
              setShowLocationSheet(true);
            }}
            className="h-8 px-2.5 rounded-lg bg-[#D62828] text-white text-[11px] font-bold flex items-center gap-1 cursor-pointer"
          >
            <Plus className="w-3.5 h-3.5" />
            <span>إضافة موقع</span>
          </button>
        </div>

        <div className="space-y-2">
          {addresses.map((addr) => {
            const active = addr.id === selectedAddressId;
            return (
              <div
                key={addr.id}
                onClick={() => {
                  setSelectedAddressId(addr.id);
                  showToast(`تم اختيار "${addr.labelAr}" للتوصيل`, 'success');
                }}
                className={`p-3 rounded-xl border flex items-center justify-between gap-2 transition-colors cursor-pointer ${
                  active
                    ? 'border-[#D62828] bg-[#D62828]/5'
                    : 'border-[#0D0D0D]/10 dark:border-white/10 hover:border-[#D62828]/40'
                }`}
              >
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-1.5">
                    <span className="text-xs font-bold truncate">{addr.labelAr}</span>
                    {active && <CheckCircle2 className="w-3.5 h-3.5 text-[#43A047] shrink-0" />}
                  </div>
                  <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 truncate mt-0.5">
                    {addr.city} · {addr.street}
                  </p>
                </div>
                {addresses.length > 1 && (
                  <button
                    type="button"
                    aria-label="حذف العنوان"
                    onClick={(e) => {
                      e.stopPropagation();
                      deleteAddress(addr.id);
                    }}
                    className="w-8 h-8 rounded-lg hover:bg-[#D62828]/10 text-[#0D0D0D]/45 dark:text-[#FAF3E0]/45 hover:text-[#D62828] flex items-center justify-center shrink-0 cursor-pointer"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                )}
              </div>
            );
          })}
        </div>
      </section>

      <section className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3">
        <h2 className="text-sm font-bold">تفضيلات التوصيات الذكية</h2>
        <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
          يعتمد التطبيق على هذه التفضيلات لترتيب قسم "مقترح لك الآن"
        </p>
        <div className="flex flex-wrap gap-2">
          {prefTags.map((t) => {
            const active = user.dietaryPrefs.includes(t.key);
            return (
              <button
                key={t.key}
                onClick={() => togglePref(t.key)}
                className={`h-8 px-3.5 rounded-xl text-xs font-semibold border cursor-pointer transition-colors ${
                  active
                    ? 'bg-[#D62828] border-[#D62828] text-white'
                    : 'border-[#0D0D0D]/12 dark:border-white/12'
                }`}
              >
                {t.label}
              </button>
            );
          })}
        </div>
      </section>

      <section className="divide-y divide-[#0D0D0D]/8 dark:divide-white/8 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10">
        {/* Notifications Switch */}
        <button
          onClick={toggleNotificationsEnabled}
          className="w-full p-4 flex items-center justify-between text-sm font-semibold cursor-pointer"
        >
          <span className="flex items-center gap-3">
            <Bell className={`w-4 h-4 ${notificationsOn ? 'text-[#43A047]' : 'opacity-50'}`} />
            <span>تفعيل الإشعارات</span>
          </span>
          <span
            dir="ltr"
            className={`w-11 h-6 rounded-full p-0.5 flex items-center transition-colors ${
              notificationsOn ? 'bg-[#43A047] justify-end' : 'bg-[#0D0D0D]/20 dark:bg-white/20 justify-start'
            }`}
          >
            <span className="w-5 h-5 rounded-full bg-white shadow-sm block" />
          </span>
        </button>

        <button
          onClick={toggleTheme}
          className="w-full p-4 flex items-center justify-between text-sm font-semibold cursor-pointer"
        >
          <span className="flex items-center gap-3">
            {theme === 'dark' ? <Sun className="w-4 h-4 text-[#FFC700]" /> : <Moon className="w-4 h-4" />}
            <span>المظهر ({theme === 'dark' ? 'الوضع الليلي' : 'الوضع النهاري'})</span>
          </span>
          <span className="text-xs text-[#D62828] dark:text-[#FF6347]">تبديل</span>
        </button>
        <button
          onClick={() => setView('coupons')}
          className="w-full p-4 flex items-center justify-between text-sm font-semibold cursor-pointer"
        >
          <span className="flex items-center gap-3">
            <Tag className="w-4 h-4 text-[#D62828]" />
            <span>الكوبونات والعروض</span>
          </span>
          <span className="text-xs opacity-50">←</span>
        </button>
        <button
          onClick={() => setView('favorites')}
          className="w-full p-4 flex items-center justify-between text-sm font-semibold cursor-pointer"
        >
          <span className="flex items-center gap-3">
            <Heart className="w-4 h-4 text-[#F54749]" />
            <span>المفضلة</span>
          </span>
          <span className="text-xs opacity-50">←</span>
        </button>
        <button
          onClick={signOut}
          className="w-full p-4 flex items-center gap-3 text-sm font-semibold text-[#0D0D0D]/80 dark:text-[#FAF3E0]/80 cursor-pointer"
        >
          <LogOut className="w-4 h-4" />
          <span>تسجيل الخروج</span>
        </button>
        <button
          onClick={() => setShowDeleteSheet(true)}
          className="w-full p-4 flex items-center gap-3 text-sm font-bold text-[#D62828] dark:text-[#F54749] cursor-pointer"
        >
          <Trash2 className="w-4 h-4" />
          <span>حذف الحساب</span>
        </button>
      </section>

      {/* Edit Profile Bottom Sheet */}
      {showEditSheet && (
        <div
          className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm"
          onClick={() => setShowEditSheet(false)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full rounded-t-[28px] bg-[#FAF3E0] dark:bg-[#141414] p-5 space-y-4 animate-r7-slide-up border-t border-white/10"
          >
            <div className="flex justify-center -mt-2">
              <div className="w-10 h-1 rounded-full bg-[#0D0D0D]/20 dark:bg-white/25" />
            </div>
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold">تعديل بيانات الحساب</h3>
              <button
                onClick={() => setShowEditSheet(false)}
                aria-label="إغلاق"
                className="w-8 h-8 rounded-xl bg-white dark:bg-[#222] flex items-center justify-center cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="space-y-3">
              {/* Avatar Upload / Remove */}
              <div className="flex items-center gap-3 p-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/8 dark:border-white/10">
                <div className="w-12 h-12 rounded-2xl bg-[#D62828] text-white overflow-hidden flex items-center justify-center shrink-0">
                  {user.avatarUrl ? (
                    <img src={user.avatarUrl} alt={user.name} className="w-full h-full object-cover" />
                  ) : (
                    <User className="w-6 h-6" />
                  )}
                </div>
                <div className="flex-1 flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => fileInputRef.current?.click()}
                    className="h-8 px-3 rounded-lg bg-[#D62828] text-white text-xs font-bold flex items-center gap-1.5 cursor-pointer"
                  >
                    <Camera className="w-3.5 h-3.5" />
                    <span>{user.avatarUrl ? 'تغيير الصورة' : 'رفع صورة'}</span>
                  </button>
                  {user.avatarUrl && (
                    <button
                      type="button"
                      onClick={() => updateAvatar(undefined)}
                      className="h-8 px-3 rounded-lg border border-[#0D0D0D]/15 dark:border-white/15 text-xs font-semibold cursor-pointer"
                    >
                      إزالة
                    </button>
                  )}
                </div>
              </div>

              <div className="space-y-1">
                <label className="text-xs font-semibold flex items-center gap-1.5">
                  <User className="w-3.5 h-3.5 text-[#D62828]" />
                  <span>الاسم الكامل</span>
                </label>
                <input
                  value={editName}
                  onChange={(e) => setEditName(e.target.value)}
                  placeholder="أدخل اسمك الكامل"
                  className="w-full h-11 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-sm focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                />
              </div>

              <div className="space-y-1">
                <label className="text-xs font-semibold flex items-center gap-1.5">
                  <Mail className="w-3.5 h-3.5 text-[#D62828]" />
                  <span>البريد الإلكتروني</span>
                </label>
                <input
                  type="email"
                  dir="ltr"
                  value={editEmail}
                  onChange={(e) => setEditEmail(e.target.value)}
                  placeholder="name@example.com"
                  className="w-full h-11 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-sm focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                />
              </div>

              <div className="space-y-1">
                <label className="text-xs font-semibold flex items-center gap-1.5">
                  <Phone className="w-3.5 h-3.5 text-[#D62828]" />
                  <span>رقم الجوال</span>
                </label>
                <input
                  type="tel"
                  dir="ltr"
                  value={editPhone}
                  onChange={(e) => setEditPhone(e.target.value)}
                  placeholder="+970 59 000 0000"
                  className="w-full h-11 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-sm tabular-nums focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                />
              </div>

              {formError && (
                <p className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347]">{formError}</p>
              )}
            </div>

            <div className="flex gap-2 pt-1">
              <button
                onClick={handleSaveProfile}
                className="flex-1 h-11 rounded-xl bg-[#43A047] text-white font-bold text-sm cursor-pointer"
              >
                حفظ التعديلات
              </button>
              <button
                onClick={() => setShowEditSheet(false)}
                className="h-11 px-4 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm font-semibold cursor-pointer"
              >
                إلغاء
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Account Confirmation Bottom Sheet */}
      {showDeleteSheet && (
        <div
          className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm"
          onClick={() => setShowDeleteSheet(false)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full rounded-t-[28px] bg-white dark:bg-[#161616] p-5 space-y-4 animate-r7-slide-up"
          >
            <div className="flex justify-center -mt-2">
              <div className="w-10 h-1 rounded-full bg-[#0D0D0D]/20 dark:bg-white/25" />
            </div>
            <div className="w-12 h-12 rounded-2xl bg-[#D62828]/12 text-[#D62828] flex items-center justify-center">
              <Trash2 className="w-6 h-6" />
            </div>
            <div className="space-y-1">
              <h3 className="text-lg font-extrabold">حذف الحساب نهائياً؟</h3>
              <p className="text-xs leading-relaxed text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65">
                سيؤدي هذا الإجراء إلى حذف بيانات حسابك، سجل الطلبات، المفضلة، ونقاط الولاء من التطبيق ولا يمكن التراجع عنه.
              </p>
            </div>
            <div className="flex gap-2 pt-1">
              <button
                onClick={() => {
                  setShowDeleteSheet(false);
                  deleteAccount();
                }}
                className="flex-1 h-11 rounded-xl bg-[#D62828] text-white font-bold text-sm cursor-pointer"
              >
                تأكيد حذف الحساب
              </button>
              <button
                onClick={() => setShowDeleteSheet(false)}
                className="h-11 px-5 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm font-semibold cursor-pointer"
              >
                تراجع
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Add Location Bottom Sheet */}
      {showLocationSheet && (
        <div
          className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm"
          onClick={() => setShowLocationSheet(false)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-h-[88%] overflow-y-auto rounded-t-[28px] bg-[#FAF3E0] dark:bg-[#141414] p-5 space-y-3.5 animate-r7-slide-up border-t border-white/10"
          >
            <div className="flex justify-center -mt-2">
              <div className="w-10 h-1 rounded-full bg-[#0D0D0D]/20 dark:bg-white/25" />
            </div>
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold flex items-center gap-1.5">
                <MapPin className="w-4 h-4 text-[#D62828]" />
                <span>إضافة موقع جديد</span>
              </h3>
              <button
                onClick={() => setShowLocationSheet(false)}
                aria-label="إغلاق"
                className="w-8 h-8 rounded-xl bg-white dark:bg-[#222] flex items-center justify-center cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            {/* Interactive Map Pin Selector */}
            <div
              onClick={(e) => {
                const rect = e.currentTarget.getBoundingClientRect();
                const x = Math.max(8, Math.min(92, ((e.clientX - rect.left) / rect.width) * 100));
                const y = Math.max(12, Math.min(88, ((e.clientY - rect.top) / rect.height) * 100));
                setPinPos({ x, y });
              }}
              className="relative h-36 rounded-2xl overflow-hidden bg-[#EAE3D2] dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 cursor-crosshair select-none"
            >
              <svg className="absolute inset-0 w-full h-full opacity-45" viewBox="0 0 400 180" preserveAspectRatio="none">
                <path d="M0 40 L400 55 M0 110 L400 95 M0 155 L400 140 M70 0 L90 180 M180 0 L165 180 M280 0 L300 180 M350 0 L340 180" stroke="currentColor" strokeWidth="6" className="text-white dark:text-[#333]" fill="none" />
                <path d="M40 0 L390 180" stroke="#D62828" strokeOpacity="0.25" strokeWidth="3" strokeDasharray="6 6" fill="none" />
              </svg>
              <div
                style={{ left: `${pinPos.x}%`, top: `${pinPos.y}%` }}
                className="absolute -translate-x-1/2 -translate-y-full pointer-events-none"
              >
                <MapPin className="w-8 h-8 text-[#D62828] fill-[#D62828]/20 drop-shadow" />
              </div>
              <div className="absolute bottom-2 right-2 px-2 py-0.5 rounded-lg bg-black/65 text-white text-[10px]">
                اضغط لتحديد الموقع
              </div>
              <button
                type="button"
                onClick={(e) => {
                  e.stopPropagation();
                  handleUseGps();
                }}
                className="absolute top-2 left-2 h-8 px-2.5 rounded-lg bg-white/95 dark:bg-[#0D0D0D]/90 text-[11px] font-bold flex items-center gap-1 shadow-sm cursor-pointer"
              >
                <LocateFixed className="w-3.5 h-3.5 text-[#D62828]" />
                <span>{locatingGps ? 'جاري...' : 'موقعي GPS'}</span>
              </button>
            </div>

            <div className="grid grid-cols-2 gap-2.5">
              <input
                value={locForm.labelAr}
                onChange={(e) => setLocForm((p) => ({ ...p, labelAr: e.target.value }))}
                placeholder="التسمية (المنزل / العمل)"
                className="h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
              />
              <input
                value={locForm.city}
                onChange={(e) => setLocForm((p) => ({ ...p, city: e.target.value }))}
                placeholder="المدينة"
                className="h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
              />
            </div>

            <input
              value={locForm.street}
              onChange={(e) => setLocForm((p) => ({ ...p, street: e.target.value }))}
              placeholder="الشارع والحي"
              className="w-full h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
            />

            <div className="grid grid-cols-2 gap-2.5">
              <input
                value={locForm.building}
                onChange={(e) => setLocForm((p) => ({ ...p, building: e.target.value }))}
                placeholder="رقم/اسم البناية"
                className="h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
              />
              <input
                value={locForm.floor}
                onChange={(e) => setLocForm((p) => ({ ...p, floor: e.target.value }))}
                placeholder="الطابق / الشقة"
                className="h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
              />
            </div>

            <input
              value={locForm.notes}
              onChange={(e) => setLocForm((p) => ({ ...p, notes: e.target.value }))}
              placeholder="ملاحظة للمندوب (اختياري)"
              className="w-full h-10 px-3 rounded-xl bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 text-xs"
            />

            {locError && (
              <p className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347]">{locError}</p>
            )}

            <div className="flex gap-2 pt-1">
              <button
                onClick={handleSaveLocation}
                className="flex-1 h-11 rounded-xl bg-[#43A047] text-white font-bold text-sm cursor-pointer"
              >
                حفظ الموقع
              </button>
              <button
                onClick={() => setShowLocationSheet(false)}
                className="h-11 px-4 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm font-semibold cursor-pointer"
              >
                إلغاء
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
