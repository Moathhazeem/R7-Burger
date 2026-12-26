import { useRef, useState } from 'react';
import {
  ArrowRight,
  Banknote,
  CheckCircle2,
  CreditCard,
  MapPin,
  Plus,
  ShieldCheck,
  Wallet,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import type { PaymentMethod } from '../types';

export function CheckoutView() {
  const {
    cart,
    subtotal,
    discount,
    deliveryFee,
    total,
    appliedCoupon,
    addresses,
    selectedAddressId,
    setSelectedAddressId,
    addAddress,
    placeOrder,
    setView,
  } = useApp();

  const [paymentMethod, setPaymentMethod] = useState<PaymentMethod>('cash');
  const [submitting, setSubmitting] = useState(false);
  const [showNewAddress, setShowNewAddress] = useState(false);
  const [pinPos, setPinPos] = useState({ x: 52, y: 46 });
  const [newAddr, setNewAddr] = useState({
    labelAr: '',
    street: '',
    building: '',
    floor: '',
    notes: '',
  });
  // Idempotency key generated once per checkout attempt to prevent double orders
  const idempotencyKeyRef = useRef(`idem-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`);

  if (cart.length === 0) {
    return (
      <div className="max-w-2xl mx-auto px-4 py-20 text-center space-y-4">
        <h2 className="text-2xl font-bold">سلتك فارغة</h2>
        <p className="text-sm text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65">
          أضف وجبتك من القائمة للمتابعة إلى صفحة الدفع.
        </p>
        <button
          onClick={() => setView('home')}
          className="h-11 px-6 rounded-xl bg-[#D62828] text-white font-semibold cursor-pointer"
        >
          العودة للقائمة
        </button>
      </div>
    );
  }

  const handleSaveAddress = () => {
    if (!newAddr.street.trim()) return;
    addAddress({
      labelAr: newAddr.labelAr.trim() || 'موقع جديد',
      city: 'نابلس',
      street: newAddr.street.trim(),
      building: newAddr.building.trim() || 'مبنى 1',
      floor: newAddr.floor.trim() || 'الأرضي',
      notes: newAddr.notes.trim(),
      lat: 32.215 + (pinPos.y / 100) * 0.02,
      lng: 35.235 + (pinPos.x / 100) * 0.03,
    });
    setShowNewAddress(false);
    setNewAddr({ labelAr: '', street: '', building: '', floor: '', notes: '' });
  };

  const handleConfirmOrder = async () => {
    setSubmitting(true);
    await placeOrder(paymentMethod, idempotencyKeyRef.current);
    setSubmitting(false);
  };

  const payments: { key: PaymentMethod; title: string; desc: string; icon: typeof Banknote }[] = [
    { key: 'cash', title: 'الدفع نقداً عند الاستلام', desc: 'ادفع للمندوب عند استلام الوجبة ساخنة', icon: Banknote },
    { key: 'card', title: 'بطاقة بنكية آمنة', desc: 'Visa / Mastercard بدفع إلكتروني مشفّر', icon: CreditCard },
    { key: 'wallet', title: 'محفظة R7 الرقمية', desc: 'استخدام الرصيد أو نقاط الولاء', icon: Wallet },
  ];

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <div className="flex items-center gap-3">
        <button
          onClick={() => setView('home')}
          className="w-9 h-9 rounded-xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/10 dark:border-white/10 flex items-center justify-center cursor-pointer"
        >
          <ArrowRight className="w-4 h-4" />
        </button>
        <div>
          <h1 className="text-lg font-extrabold">إتمام الطلب</h1>
          <p className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
            تأكيد فوري وآمن لطلبك
          </p>
        </div>
      </div>

      <div className="space-y-4">
        <div className="space-y-4">
          {/* Address Selector + Interactive GPS Pin Map */}
          <section className="p-5 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 space-y-4">
            <div className="flex items-center justify-between">
              <h2 className="text-base font-bold flex items-center gap-2">
                <MapPin className="w-4 h-4 text-[#D62828]" />
                <span>عنوان التوصيل</span>
              </h2>
              <button
                onClick={() => setShowNewAddress(!showNewAddress)}
                className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347] flex items-center gap-1 cursor-pointer"
              >
                <Plus className="w-3.5 h-3.5" />
                <span>عنوان جديد</span>
              </button>
            </div>

            <div className="space-y-2.5">
              {addresses.map((addr) => {
                const selected = addr.id === selectedAddressId;
                return (
                  <button
                    key={addr.id}
                    onClick={() => setSelectedAddressId(addr.id)}
                    className={`w-full p-4 rounded-xl border text-right transition-colors cursor-pointer ${
                      selected
                        ? 'border-[#D62828] bg-[#D62828]/5'
                        : 'border-[#0D0D0D]/10 dark:border-white/10 hover:border-[#D62828]/40'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-sm">{addr.labelAr}</span>
                      {selected && <CheckCircle2 className="w-4 h-4 text-[#D62828]" />}
                    </div>
                    <p className="text-xs text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65 mt-1">
                      {addr.street} · {addr.building} · {addr.floor}
                    </p>
                  </button>
                );
              })}
            </div>

            {showNewAddress && (
              <div className="pt-3 border-t border-[#0D0D0D]/10 dark:border-white/10 space-y-3 animate-r7-slide-up">
                {/* Interactive GPS Pin Grid */}
                <div
                  onClick={(e) => {
                    const rect = e.currentTarget.getBoundingClientRect();
                    const x = Math.max(8, Math.min(92, ((e.clientX - rect.left) / rect.width) * 100));
                    const y = Math.max(12, Math.min(88, ((e.clientY - rect.top) / rect.height) * 100));
                    setPinPos({ x, y });
                  }}
                  className="relative h-40 rounded-xl overflow-hidden bg-[#EAE3D2] dark:bg-[#1E1E1E] border border-[#0D0D0D]/12 dark:border-white/12 cursor-crosshair select-none"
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
                  <div className="absolute bottom-2 right-2 px-2.5 py-1 rounded-lg bg-black/65 text-white text-[11px]">
                    اضغط على الخريطة لتثبيت موقعك الدقيق
                  </div>
                </div>

                <div className="grid sm:grid-cols-2 gap-3">
                  <input
                    value={newAddr.labelAr}
                    onChange={(e) => setNewAddr((p) => ({ ...p, labelAr: e.target.value }))}
                    placeholder="التسمية (مثال: المنزل)"
                    className="h-10 px-3 rounded-xl bg-[#FAF3E0]/50 dark:bg-[#242424] border border-[#0D0D0D]/12 dark:border-white/12 text-sm"
                  />
                  <input
                    value={newAddr.street}
                    onChange={(e) => setNewAddr((p) => ({ ...p, street: e.target.value }))}
                    placeholder="الشارع والحي"
                    className="h-10 px-3 rounded-xl bg-[#FAF3E0]/50 dark:bg-[#242424] border border-[#0D0D0D]/12 dark:border-white/12 text-sm"
                  />
                  <input
                    value={newAddr.building}
                    onChange={(e) => setNewAddr((p) => ({ ...p, building: e.target.value }))}
                    placeholder="اسم/رقم البناية"
                    className="h-10 px-3 rounded-xl bg-[#FAF3E0]/50 dark:bg-[#242424] border border-[#0D0D0D]/12 dark:border-white/12 text-sm"
                  />
                  <input
                    value={newAddr.floor}
                    onChange={(e) => setNewAddr((p) => ({ ...p, floor: e.target.value }))}
                    placeholder="الطابق / الشقة"
                    className="h-10 px-3 rounded-xl bg-[#FAF3E0]/50 dark:bg-[#242424] border border-[#0D0D0D]/12 dark:border-white/12 text-sm"
                  />
                </div>
                <button
                  onClick={handleSaveAddress}
                  className="h-10 px-5 rounded-xl bg-[#0D0D0D] dark:bg-[#FAF3E0] text-white dark:text-[#0D0D0D] text-sm font-semibold cursor-pointer"
                >
                  حفظ العنوان
                </button>
              </div>
            )}
          </section>

          {/* Payment Method Selector */}
          <section className="p-5 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10 space-y-4">
            <h2 className="text-base font-bold">طريقة الدفع</h2>
            <div className="space-y-2.5">
              {payments.map((p) => {
                const Icon = p.icon;
                const active = paymentMethod === p.key;
                return (
                  <button
                    key={p.key}
                    onClick={() => setPaymentMethod(p.key)}
                    className={`w-full p-4 rounded-xl border flex items-center justify-between text-right transition-colors cursor-pointer ${
                      active
                        ? 'border-[#D62828] bg-[#D62828]/5'
                        : 'border-[#0D0D0D]/10 dark:border-white/10 hover:border-[#D62828]/40'
                    }`}
                  >
                    <div className="flex items-center gap-3">
                      <Icon className={`w-5 h-5 ${active ? 'text-[#D62828]' : 'opacity-65'}`} />
                      <div>
                        <div className="text-sm font-bold">{p.title}</div>
                        <div className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">{p.desc}</div>
                      </div>
                    </div>
                    {active && <CheckCircle2 className="w-4 h-4 text-[#D62828] shrink-0" />}
                  </button>
                );
              })}
            </div>
          </section>
        </div>

        {/* Order Summary */}
        <aside className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-4">
          <h2 className="text-base font-bold">ملخص الطلب</h2>
          <div className="divide-y divide-[#0D0D0D]/8 dark:divide-white/8 max-h-60 overflow-y-auto">
            {cart.map((line) => (
              <div key={line.uid} className="py-2.5 flex items-center justify-between gap-3 text-sm">
                <span className="truncate">
                  <span className="font-bold tabular-nums">{line.quantity}×</span> {line.menuItem.nameAr}
                </span>
                <span className="font-semibold tabular-nums shrink-0">
                  ₪{(line.unitTotal * line.quantity).toFixed(0)}
                </span>
              </div>
            ))}
          </div>

          <div className="space-y-2 pt-3 border-t border-[#0D0D0D]/10 dark:border-white/10 text-sm tabular-nums">
            <div className="flex justify-between text-[#0D0D0D]/70 dark:text-[#FAF3E0]/70">
              <span>المجموع الفرعي</span>
              <span>₪{subtotal.toFixed(0)}</span>
            </div>
            {appliedCoupon && discount > 0 && (
              <div className="flex justify-between text-[#43A047] font-semibold">
                <span>كوبون {appliedCoupon.code}</span>
                <span>-₪{discount.toFixed(0)}</span>
              </div>
            )}
            <div className="flex justify-between text-[#0D0D0D]/70 dark:text-[#FAF3E0]/70">
              <span>رسوم التوصيل</span>
              <span>{deliveryFee === 0 ? 'مجاني' : `₪${deliveryFee}`}</span>
            </div>
            <div className="flex justify-between text-xl font-extrabold pt-2 border-t border-[#0D0D0D]/10 dark:border-white/10">
              <span>الإجمالي</span>
              <span>₪{total.toFixed(0)}</span>
            </div>
          </div>

          <button
            onClick={handleConfirmOrder}
            disabled={submitting}
            className="w-full h-12 rounded-xl bg-[#D62828] hover:bg-[#F54749] disabled:opacity-60 text-white font-bold text-base transition-colors cursor-pointer"
          >
            {submitting ? 'جاري تأكيد الطلب...' : `تأكيد الطلب · ₪${total.toFixed(0)}`}
          </button>

          <p className="text-[11px] text-[#0D0D0D]/55 dark:text-[#FAF3E0]/55 flex items-center justify-center gap-1.5">
            <ShieldCheck className="w-3.5 h-3.5 text-[#43A047]" />
            <span>معاملة محمية بمفتاح منع التكرار</span>
          </p>
        </aside>
      </div>
    </div>
  );
}
