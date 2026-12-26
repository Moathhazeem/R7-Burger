import { useState } from 'react';
import { Minus, Plus, ShoppingBag, Sparkles, Tag, Trash2, X } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { FREE_DELIVERY_THRESHOLD } from '../shared/catalog';
import { FoodImage } from './FoodImage';

export function CartDrawer() {
  const {
    isCartOpen,
    setCartOpen,
    cart,
    subtotal,
    discount,
    deliveryFee,
    total,
    appliedCoupon,
    updateCartQty,
    removeFromCart,
    applyCoupon,
    removeCoupon,
    cartRecommendations,
    addToCart,
    setView,
  } = useApp();

  const [couponInput, setCouponInput] = useState('');
  const [couponMsg, setCouponMsg] = useState<{ text: string; valid: boolean } | null>(null);
  const [checking, setChecking] = useState(false);

  if (!isCartOpen) return null;

  const freeDelRemaining = Math.max(0, FREE_DELIVERY_THRESHOLD - subtotal);
  const freeDelProgress = Math.min(100, (subtotal / FREE_DELIVERY_THRESHOLD) * 100);

  const handleApplyCoupon = async () => {
    if (!couponInput.trim()) return;
    setChecking(true);
    const res = await applyCoupon(couponInput);
    setCouponMsg({ text: res.messageAr, valid: res.valid });
    setChecking(false);
  };

  return (
    <div
      className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm"
      onClick={() => setCartOpen(false)}
    >
      <aside
        onClick={(e) => e.stopPropagation()}
        className="w-full max-h-[90%] rounded-t-[28px] bg-[#FAF3E0] dark:bg-[#121212] text-[#0D0D0D] dark:text-[#FAF3E0] flex flex-col border-t border-[#0D0D0D]/10 dark:border-white/10 animate-r7-slide-up overflow-hidden"
      >
        <div className="flex justify-center pt-2 bg-white dark:bg-[#161616]">
          <div className="w-10 h-1 rounded-full bg-[#0D0D0D]/20 dark:bg-white/25" />
        </div>
        {/* Header */}
        <div className="px-4 py-3 flex items-center justify-between border-b border-[#0D0D0D]/10 dark:border-white/10 bg-white dark:bg-[#161616]">
          <div className="flex items-center gap-2.5">
            <ShoppingBag className="w-5 h-5 text-[#D62828]" />
            <h2 className="text-lg font-bold">سلة الطلب</h2>
          </div>
          <button
            onClick={() => setCartOpen(false)}
            aria-label="إغلاق السلة"
            className="w-10 h-10 rounded-xl hover:bg-[#0D0D0D]/5 dark:hover:bg-white/8 flex items-center justify-center cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Body */}
        <div className="flex-1 overflow-y-auto p-5 space-y-5">
          {cart.length === 0 ? (
            <div className="py-16 text-center space-y-3">
              <div className="w-14 h-14 mx-auto rounded-2xl bg-[#D62828]/10 text-[#D62828] flex items-center justify-center">
                <ShoppingBag className="w-7 h-7" />
              </div>
              <h3 className="font-bold text-lg">سلتك فارغة حالياً</h3>
              <p className="text-sm text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65">
                اختر وجبتك المفضلة من القائمة أو اطلب من المساعد الذكي.
              </p>
              <button
                onClick={() => setCartOpen(false)}
                className="h-11 px-6 rounded-xl bg-[#D62828] text-white text-sm font-semibold cursor-pointer"
              >
                تصفح القائمة
              </button>
            </div>
          ) : (
            <>
              {/* Free Delivery Progress */}
              <div className="p-3.5 rounded-2xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 space-y-2">
                <p className="text-xs font-semibold tabular-nums">
                  {freeDelRemaining > 0
                    ? `أضف ₪${freeDelRemaining.toFixed(0)} للحصول على توصيل مجاني`
                    : 'مبروك! حصلت على توصيل مجاني'}
                </p>
                <div className="h-2 rounded-full bg-[#0D0D0D]/10 dark:bg-white/10 overflow-hidden">
                  <div
                    className="h-full bg-[#43A047] rounded-full transition-all duration-300"
                    style={{ width: `${freeDelProgress}%` }}
                  />
                </div>
              </div>

              {/* Cart Items */}
              <div className="space-y-3">
                {cart.map((line) => (
                  <div
                    key={line.uid}
                    className="p-3.5 rounded-2xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex gap-3"
                  >
                    <FoodImage
                      src={line.menuItem.imageUrl}
                      alt={line.menuItem.nameAr}
                      className="w-16 h-16 rounded-xl object-cover shrink-0"
                    />
                    <div className="flex-1 min-w-0 space-y-1">
                      <div className="flex items-start justify-between gap-2">
                        <h3 className="text-sm font-bold leading-snug truncate">
                          {line.menuItem.nameAr}
                        </h3>
                        <button
                          onClick={() => removeFromCart(line.uid)}
                          aria-label="حذف"
                          className="text-[#0D0D0D]/40 dark:text-[#FAF3E0]/40 hover:text-[#D62828] cursor-pointer"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </div>

                      {(line.selectedModifiers.length > 0 || line.spiceLevel !== 'mild') && (
                        <p className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 line-clamp-1">
                          {line.spiceLevel !== 'mild' ? `حرارة: ${line.spiceLevel} · ` : ''}
                          {line.selectedModifiers.map((m) => m.nameAr).join('، ')}
                        </p>
                      )}
                      {line.kitchenNote && (
                        <p className="text-xs text-[#D62828] dark:text-[#FF6347]">
                          ملاحظة: {line.kitchenNote}
                        </p>
                      )}

                      <div className="flex items-center justify-between pt-1">
                        <span className="text-sm font-extrabold tabular-nums">
                          ₪{(line.unitTotal * line.quantity).toFixed(0)}
                        </span>
                        <div className="flex items-center gap-2">
                          <button
                            onClick={() => updateCartQty(line.uid, -1)}
                            className="w-7 h-7 rounded-lg border border-[#0D0D0D]/15 dark:border-white/15 flex items-center justify-center cursor-pointer"
                          >
                            <Minus className="w-3.5 h-3.5" />
                          </button>
                          <span className="text-xs font-bold tabular-nums w-4 text-center">
                            {line.quantity}
                          </span>
                          <button
                            onClick={() => updateCartQty(line.uid, 1)}
                            className="w-7 h-7 rounded-lg bg-[#43A047] text-white flex items-center justify-center cursor-pointer"
                          >
                            <Plus className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              {/* Coupon Validation */}
              <div className="space-y-2">
                <label className="text-xs font-bold flex items-center gap-1.5">
                  <Tag className="w-3.5 h-3.5 text-[#D62828]" />
                  <span>كوبون الخصم (جرّب R7WELCOME أو FREEDEL)</span>
                </label>
                {appliedCoupon ? (
                  <div className="p-3 rounded-xl bg-[#43A047]/12 border border-[#43A047]/30 flex items-center justify-between text-sm">
                    <span className="font-bold text-[#2E7D32] dark:text-[#00FF37]">
                      {appliedCoupon.code} — {appliedCoupon.titleAr}
                    </span>
                    <button
                      onClick={() => {
                        removeCoupon();
                        setCouponMsg(null);
                      }}
                      className="text-xs font-semibold text-[#D62828] hover:underline cursor-pointer"
                    >
                      إزالة
                    </button>
                  </div>
                ) : (
                  <div className="flex gap-2">
                    <input
                      type="text"
                      value={couponInput}
                      onChange={(e) => setCouponInput(e.target.value)}
                      placeholder="أدخل رمز الكوبون"
                      dir="ltr"
                      className="flex-1 h-10 px-3 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/12 dark:border-white/12 text-sm uppercase focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                    />
                    <button
                      onClick={handleApplyCoupon}
                      disabled={checking}
                      className="h-10 px-4 rounded-xl bg-[#0D0D0D] dark:bg-[#FAF3E0] text-white dark:text-[#0D0D0D] text-xs font-semibold cursor-pointer"
                    >
                      {checking ? '...' : 'تطبيق'}
                    </button>
                  </div>
                )}
                {couponMsg && !appliedCoupon && (
                  <p className={`text-xs ${couponMsg.valid ? 'text-[#43A047]' : 'text-[#D62828]'}`}>
                    {couponMsg.text}
                  </p>
                )}
              </div>

              {/* AI Co-occurrence Upsell */}
              {cartRecommendations.length > 0 && (
                <div className="space-y-2.5 pt-2">
                  <h3 className="text-xs font-bold flex items-center gap-1.5 text-[#D62828] dark:text-[#FF6347]">
                    <Sparkles className="w-3.5 h-3.5" />
                    <span>يكمل طلبك بذكاء</span>
                  </h3>
                  <div className="space-y-2">
                    {cartRecommendations.slice(0, 2).map(({ item, reasonAr }) => (
                      <div
                        key={item.id}
                        className="p-2.5 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex items-center gap-3"
                      >
                        <FoodImage
                          src={item.imageUrl}
                          alt={item.nameAr}
                          className="w-12 h-12 rounded-lg object-cover shrink-0"
                        />
                        <div className="flex-1 min-w-0">
                          <div className="text-xs font-bold truncate">{item.nameAr}</div>
                          <div className="text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 truncate">
                            {reasonAr}
                          </div>
                        </div>
                        <button
                          onClick={() => addToCart(item)}
                          className="h-8 px-3 rounded-lg bg-[#43A047] text-white text-xs font-semibold tabular-nums shrink-0 cursor-pointer"
                        >
                          + ₪{item.price}
                        </button>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </>
          )}
        </div>

        {/* Sticky Footer Totals + Direct Checkout */}
        {cart.length > 0 && (
          <div className="p-5 bg-white dark:bg-[#161616] border-t border-[#0D0D0D]/10 dark:border-white/10 space-y-4">
            <div className="space-y-1.5 text-sm tabular-nums">
              <div className="flex justify-between text-[#0D0D0D]/70 dark:text-[#FAF3E0]/70">
                <span>المجموع الفرعي</span>
                <span>₪{subtotal.toFixed(0)}</span>
              </div>
              {discount > 0 && (
                <div className="flex justify-between text-[#43A047] font-semibold">
                  <span>الخصم</span>
                  <span>-₪{discount.toFixed(0)}</span>
                </div>
              )}
              <div className="flex justify-between text-[#0D0D0D]/70 dark:text-[#FAF3E0]/70">
                <span>رسوم التوصيل</span>
                <span>{deliveryFee === 0 ? 'مجاني' : `₪${deliveryFee}`}</span>
              </div>
              <div className="flex justify-between text-lg font-extrabold pt-2 border-t border-[#0D0D0D]/10 dark:border-white/10">
                <span>الإجمالي النهائي</span>
                <span>₪{total.toFixed(0)}</span>
              </div>
            </div>

            <button
              onClick={() => {
                setCartOpen(false);
                setView('checkout');
              }}
              className="w-full h-12 rounded-xl bg-[#D62828] hover:bg-[#F54749] text-white font-bold text-base flex items-center justify-between px-5 transition-colors cursor-pointer"
            >
              <span>إتمام الطلب مباشرة</span>
              <span className="tabular-nums">₪{total.toFixed(0)}</span>
            </button>
          </div>
        )}
      </aside>
    </div>
  );
}
