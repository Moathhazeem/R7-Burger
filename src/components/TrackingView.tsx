import { useEffect, useState } from 'react';
import {
  ArrowRight,
  Bike,
  CheckCircle2,
  MapPin,
  MessageCircle,
  Phone,
  Send,
  Star,
  Store,
  XCircle,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { CANCEL_REASONS } from '../shared/catalog';
import type { OrderStatus } from '../types';

function StarRow({
  label,
  value,
  onChange,
}: {
  label: string;
  value: number;
  onChange: (n: number) => void;
}) {
  return (
    <div className="flex items-center justify-between gap-4">
      <span className="text-sm font-medium">{label}</span>
      <div className="flex items-center gap-1" dir="ltr">
        {[1, 2, 3, 4, 5].map((n) => (
          <button
            key={n}
            type="button"
            onClick={() => onChange(n)}
            aria-label={`${label} ${n}`}
            className="p-1 cursor-pointer"
          >
            <Star
              className={`w-6 h-6 transition-colors ${
                n <= value ? 'fill-[#EF4444] text-[#EF4444]' : 'fill-none text-[#0D0D0D]/25 dark:text-white/25'
              }`}
            />
          </button>
        ))}
      </div>
    </div>
  );
}

export function TrackingView() {
  const {
    orders,
    activeOrderId,
    setView,
    cancelOrder,
    advanceOrderStatus,
    submitOrderReview,
    reorderOrder,
  } = useApp();

  const order = orders.find((o) => o.id === activeOrderId) ?? orders[0];
  const [courierProgress, setCourierProgress] = useState(0.25);
  const [showCancelModal, setShowCancelModal] = useState(false);
  const [cancelReason, setCancelReason] = useState(CANCEL_REASONS[0]);
  const [showSupportChat, setShowSupportChat] = useState(false);
  const [supportInput, setSupportInput] = useState('');
  const [supportMessages, setSupportMessages] = useState<
    { id: string; sender: 'user' | 'support'; text: string }[]
  >([
    {
      id: 'sup-1',
      sender: 'support',
      text: 'مرحباً! فريق دعم R7 Burger معك. هل لديك أي ملاحظة حول تجهيز طلبك أو التوصيل؟',
    },
  ]);

  const [showRatingModal, setShowRatingModal] = useState(false);
  const [foodRating, setFoodRating] = useState(5);
  const [deliveryRating, setDeliveryRating] = useState(5);
  const [packagingRating, setPackagingRating] = useState(5);
  const [driverRating, setDriverRating] = useState(5);
  const [comment, setComment] = useState('');

  // Smooth simulated realtime driver movement when out for delivery
  useEffect(() => {
    if (!order || order.status !== 'out_for_delivery') {
      if (order?.status === 'delivered') setCourierProgress(1);
      else if (order?.status === 'preparing') setCourierProgress(0.18);
      else setCourierProgress(0.05);
      return;
    }
    const timer = setInterval(() => {
      setCourierProgress((p) => {
        if (p >= 0.96) return 0.96;
        return Math.min(0.96, p + 0.04);
      });
    }, 1500);
    return () => clearInterval(timer);
  }, [order?.status, order?.id]);

  if (!order) {
    return (
      <div className="max-w-xl mx-auto px-4 py-20 text-center space-y-4">
        <h2 className="text-xl font-bold">لا يوجد طلب للتتبع حالياً</h2>
        <button
          onClick={() => setView('home')}
          className="h-11 px-6 rounded-xl bg-[#D62828] text-white font-semibold cursor-pointer"
        >
          تصفح القائمة
        </button>
      </div>
    );
  }

  const canCancel = order.status === 'confirmed' || order.status === 'preparing';
  const nextStatusMap: Partial<Record<OrderStatus, { next: OrderStatus; label: string }>> = {
    confirmed: { next: 'preparing', label: 'تحديث: بدأ التحضير' },
    preparing: { next: 'out_for_delivery', label: 'تحديث: خرج مع المندوب' },
    out_for_delivery: { next: 'delivered', label: 'تحديث: تم التسليم' },
  };
  const nextAction = nextStatusMap[order.status];

  // SVG courier path math (branch at 340,40 -> customer at 60,150)
  const bikeX = 340 + (60 - 340) * courierProgress;
  const bikeY = 40 + (150 - 40) * courierProgress;

  const handleSendSupport = () => {
    const t = supportInput.trim();
    if (!t) return;
    setSupportMessages((prev) => [
      ...prev,
      { id: `u-${Date.now()}`, sender: 'user', text: t },
      {
        id: `s-${Date.now() + 1}`,
        sender: 'support',
        text: 'تم استلام رسالتك وإبلاغ المشرف والمندوب مباشرة. شكراً لتواصلك مع R7 Burger.',
      },
    ]);
    setSupportInput('');
  };

  return (
    <div className="px-4 pt-3 pb-8 space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <button
            onClick={() => setView('orders')}
            className="w-10 h-10 rounded-xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/10 dark:border-white/10 flex items-center justify-center cursor-pointer"
          >
            <ArrowRight className="w-5 h-5" />
          </button>
          <div>
            <h1 className="text-2xl font-bold tabular-nums">تتبع الطلب {order.orderNumber}</h1>
            <p className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60">
              {order.address.labelAr} · {order.address.street}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={() => setShowSupportChat(!showSupportChat)}
            className="h-10 px-4 rounded-xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/12 dark:border-white/12 text-xs font-semibold flex items-center gap-1.5 cursor-pointer"
          >
            <MessageCircle className="w-4 h-4 text-[#D62828]" />
            <span>دعم الطلب</span>
          </button>
          {canCancel && (
            <button
              onClick={() => setShowCancelModal(true)}
              className="h-10 px-4 rounded-xl border border-[#D62828]/40 text-[#D62828] dark:text-[#FF6347] text-xs font-semibold cursor-pointer"
            >
              إلغاء الطلب
            </button>
          )}
        </div>
      </div>

      {/* Live Map Simulation */}
      <div className="rounded-3xl overflow-hidden bg-white dark:bg-[#161616] border border-[#0D0D0D]/8 dark:border-white/10">
        <div className="relative h-56 sm:h-64 bg-[#EAE3D2] dark:bg-[#1C1C1C]">
          <svg className="absolute inset-0 w-full h-full" viewBox="0 0 400 200" preserveAspectRatio="xMidYMid slice">
            {/* Subtle street grid */}
            <path d="M0 50 L400 62 M0 115 L400 102 M0 165 L400 155 M65 0 L80 200 M160 0 L150 200 M250 0 L265 200 M335 0 L325 200" stroke="currentColor" strokeWidth="8" className="text-white/75 dark:text-[#2A2A2A]" fill="none" />
            {/* Planned route */}
            <line x1="340" y1="40" x2="60" y2="150" stroke="#D62828" strokeOpacity="0.3" strokeWidth="5" strokeDasharray="8 6" />
            {/* Completed route */}
            <line x1="340" y1="40" x2={bikeX} y2={bikeY} stroke="#D62828" strokeWidth="5" strokeLinecap="round" />

            {/* Branch pin */}
            <g transform="translate(340,40)">
              <circle r="14" fill="#0D0D0D" />
              <circle r="6" fill="#FAF3E0" />
            </g>

            {/* Customer pin */}
            <g transform="translate(60,150)">
              <circle r="14" fill="#43A047" />
              <circle r="5" fill="#FFFFFF" />
            </g>

            {/* Moving Courier */}
            <g transform={`translate(${bikeX}, ${bikeY})`} style={{ transition: 'transform 1.2s linear' }}>
              <circle r="16" fill="#D62828" />
              <circle r="7" fill="#FFFFFF" />
            </g>
          </svg>

          <div className="absolute top-4 right-4 px-3.5 py-2 rounded-xl bg-white/95 dark:bg-[#0D0D0D]/90 backdrop-blur-sm border border-[#0D0D0D]/10 dark:border-white/10 text-xs font-semibold flex items-center gap-2">
            <Store className="w-4 h-4 text-[#D62828]" />
            <span>فرع R7 الرئيسي · نابلس</span>
          </div>

          <div className="absolute bottom-4 left-4 px-4 py-2 rounded-xl bg-[#0D0D0D] text-white text-xs font-bold tabular-nums flex items-center gap-2">
            <Bike className="w-4 h-4 text-[#00FF37]" />
            <span>
              {order.status === 'delivered'
                ? 'تم التوصيل'
                : order.status === 'cancelled'
                ? 'تم الإلغاء'
                : `الوصول خلال ${order.etaMinutes} دقيقة`}
            </span>
          </div>
        </div>

        <div className="p-5 flex flex-wrap items-center justify-between gap-4 border-t border-[#0D0D0D]/8 dark:border-white/10">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-full bg-[#D62828]/12 text-[#D62828] font-bold flex items-center justify-center">
              {order.driverName.slice(0, 1)}
            </div>
            <div>
              <div className="text-sm font-bold">المندوب: {order.driverName}</div>
              <div className="text-xs text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 tabular-nums" dir="ltr">
                {order.driverPhone}
              </div>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {nextAction && order.status !== 'cancelled' && (
              <button
                onClick={() => advanceOrderStatus(order.id, nextAction.next)}
                className="h-10 px-4 rounded-xl bg-[#0D0D0D] dark:bg-[#FAF3E0] text-white dark:text-[#0D0D0D] text-xs font-semibold cursor-pointer"
              >
                {nextAction.label}
              </button>
            )}
            <a
              href={`tel:${order.driverPhone}`}
              className="h-10 px-4 rounded-xl bg-[#43A047] text-white text-xs font-semibold flex items-center gap-1.5"
            >
              <Phone className="w-3.5 h-3.5" />
              <span>اتصال</span>
            </a>
          </div>
        </div>
      </div>

      <div className="space-y-4">
        {/* Timeline */}
        <section className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-4">
          <h2 className="text-base font-bold">مراحل الطلب</h2>

          {order.status === 'cancelled' ? (
            <div className="p-4 rounded-xl bg-[#D62828]/10 text-[#D62828] dark:text-[#FF6347] flex items-start gap-3">
              <XCircle className="w-5 h-5 shrink-0 mt-0.5" />
              <div>
                <div className="font-bold text-sm">تم إلغاء هذا الطلب</div>
                <p className="text-xs mt-1">السبب: {order.cancelReason || 'طلب العميل'}</p>
              </div>
            </div>
          ) : (
            <ol className="space-y-4">
              {order.timeline.map((step, i) => (
                <li key={step.status} className="flex items-start gap-3">
                  <div
                    className={`w-7 h-7 rounded-full flex items-center justify-center shrink-0 mt-0.5 text-xs font-bold ${
                      step.completed
                        ? 'bg-[#43A047] text-white'
                        : 'bg-[#0D0D0D]/10 dark:bg-white/10 text-[#0D0D0D]/45 dark:text-white/45'
                    }`}
                  >
                    {step.completed ? <CheckCircle2 className="w-4 h-4" /> : i + 1}
                  </div>
                  <div className="flex-1 flex items-center justify-between gap-2 pb-3 border-b border-[#0D0D0D]/6 dark:border-white/8 last:border-b-0">
                    <span className={`text-sm ${step.completed ? 'font-bold' : 'opacity-60'}`}>
                      {step.titleAr}
                    </span>
                    <span className="text-xs tabular-nums text-[#0D0D0D]/55 dark:text-[#FAF3E0]/55">
                      {step.timestamp}
                    </span>
                  </div>
                </li>
              ))}
            </ol>
          )}

          {order.status === 'delivered' && (
            <div className="pt-3 border-t border-[#0D0D0D]/10 dark:border-white/10 flex flex-wrap gap-3">
              {!order.review ? (
                <button
                  onClick={() => setShowRatingModal(true)}
                  className="flex-1 h-11 rounded-xl bg-[#FFC700] text-[#0D0D0D] font-bold text-sm flex items-center justify-center gap-2 cursor-pointer"
                >
                  <Star className="w-4 h-4 fill-[#0D0D0D]" />
                  <span>قيّم تجربتك (+25 نقطة)</span>
                </button>
              ) : (
                <div className="flex-1 p-3 rounded-xl bg-[#FFC700]/15 text-sm">
                  <span className="font-bold">تم التقييم ({order.review.foodRating}/5)</span>
                  {order.review.comment && <p className="text-xs mt-1 opacity-80">{order.review.comment}</p>}
                </div>
              )}
              <button
                onClick={() => reorderOrder(order)}
                className="h-11 px-5 rounded-xl bg-[#D62828] text-white font-semibold text-sm cursor-pointer"
              >
                إعادة الطلب
              </button>
            </div>
          )}
        </section>

        {/* Order Receipt Summary */}
        <aside className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-3">
          <h2 className="text-base font-bold flex items-center gap-2">
            <MapPin className="w-4 h-4 text-[#D62828]" />
            <span>تفاصيل الفاتورة</span>
          </h2>
          <div className="divide-y divide-[#0D0D0D]/6 dark:divide-white/8 text-sm">
            {order.items.map((line) => (
              <div key={line.uid} className="py-2 flex justify-between gap-2">
                <span className="truncate">
                  {line.quantity}× {line.menuItem.nameAr}
                </span>
                <span className="font-semibold tabular-nums">
                  ₪{(line.unitTotal * line.quantity).toFixed(0)}
                </span>
              </div>
            ))}
          </div>
          <div className="pt-3 border-t border-[#0D0D0D]/10 dark:border-white/10 space-y-1 text-sm tabular-nums">
            <div className="flex justify-between opacity-70">
              <span>الخصم</span>
              <span>-₪{order.discount.toFixed(0)}</span>
            </div>
            <div className="flex justify-between opacity-70">
              <span>التوصيل</span>
              <span>{order.deliveryFee === 0 ? 'مجاني' : `₪${order.deliveryFee}`}</span>
            </div>
            <div className="flex justify-between text-lg font-extrabold pt-2">
              <span>الإجمالي</span>
              <span>₪{order.total.toFixed(0)}</span>
            </div>
          </div>
        </aside>
      </div>

      {/* Conditional Support Chat Box */}
      {showSupportChat && (
        <div className="p-4 rounded-2xl bg-white dark:bg-[#161616] border border-[#0D0D0D]/10 dark:border-white/10 space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="font-bold text-sm">محادثة دعم الطلب {order.orderNumber}</h3>
            <button onClick={() => setShowSupportChat(false)} className="text-xs opacity-60 cursor-pointer">
              إغلاق
            </button>
          </div>
          <div className="max-h-48 overflow-y-auto space-y-2">
            {supportMessages.map((m) => (
              <div
                key={m.id}
                className={`p-3 rounded-xl text-xs max-w-[85%] ${
                  m.sender === 'user'
                    ? 'mr-auto bg-[#D62828] text-white'
                    : 'bg-[#FAF3E0] dark:bg-[#242424]'
                }`}
              >
                {m.text}
              </div>
            ))}
          </div>
          <div className="flex gap-2">
            <input
              value={supportInput}
              onChange={(e) => setSupportInput(e.target.value)}
              onKeyDown={(e) => e.key === 'Enter' && handleSendSupport()}
              placeholder="اكتب رسالتك للدعم أو المندوب..."
              className="flex-1 h-10 px-3 rounded-xl bg-[#FAF3E0]/60 dark:bg-[#242424] border border-[#0D0D0D]/10 dark:border-white/10 text-sm"
            />
            <button
              onClick={handleSendSupport}
              className="h-10 w-10 rounded-xl bg-[#D62828] text-white flex items-center justify-center cursor-pointer"
            >
              <Send className="w-4 h-4" />
            </button>
          </div>
        </div>
      )}

      {/* Cancel Order Modal */}
      {showCancelModal && (
        <div className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm">
          <div className="w-full rounded-t-[28px] bg-white dark:bg-[#161616] p-5 space-y-4 animate-r7-slide-up">
            <h3 className="text-lg font-bold">إلغاء الطلب {order.orderNumber}</h3>
            <p className="text-xs text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65">
              يمكنك الإلغاء قبل خروج الطلب مع المندوب. اختر سبب الإلغاء:
            </p>
            <div className="space-y-2">
              {CANCEL_REASONS.map((r) => (
                <button
                  key={r}
                  onClick={() => setCancelReason(r)}
                  className={`w-full p-3 rounded-xl border text-right text-sm cursor-pointer ${
                    cancelReason === r
                      ? 'border-[#D62828] bg-[#D62828]/8 font-semibold'
                      : 'border-[#0D0D0D]/10 dark:border-white/10'
                  }`}
                >
                  {r}
                </button>
              ))}
            </div>
            <div className="flex gap-2 pt-2">
              <button
                onClick={async () => {
                  const ok = await cancelOrder(order.id, cancelReason);
                  if (ok) setShowCancelModal(false);
                }}
                className="flex-1 h-11 rounded-xl bg-[#D62828] text-white font-semibold text-sm cursor-pointer"
              >
                تأكيد الإلغاء
              </button>
              <button
                onClick={() => setShowCancelModal(false)}
                className="h-11 px-5 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm font-semibold cursor-pointer"
              >
                تراجع
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Multi-Criteria Rating Modal */}
      {showRatingModal && (
        <div className="absolute inset-0 z-50 flex items-end bg-black/60 backdrop-blur-sm">
          <div className="w-full rounded-t-[28px] bg-white dark:bg-[#161616] p-5 space-y-4 animate-r7-slide-up">
            <h3 className="text-lg font-bold">قيّم تجربتك مع R7 Burger</h3>
            <div className="space-y-3">
              <StarRow label="جودة وطعم الطعام" value={foodRating} onChange={setFoodRating} />
              <StarRow label="سرعة التوصيل" value={deliveryRating} onChange={setDeliveryRating} />
              <StarRow label="التغليف وحرارة الوجبة" value={packagingRating} onChange={setPackagingRating} />
              <StarRow label="تعامل المندوب" value={driverRating} onChange={setDriverRating} />
            </div>
            <textarea
              rows={2}
              value={comment}
              onChange={(e) => setComment(e.target.value)}
              placeholder="اكتب رأيك أو ملاحظتك للمطبخ..."
              className="w-full p-3 rounded-xl bg-[#FAF3E0]/50 dark:bg-[#242424] border border-[#0D0D0D]/12 dark:border-white/12 text-sm"
            />
            <div className="flex gap-2">
              <button
                onClick={() => {
                  submitOrderReview(order.id, {
                    foodRating,
                    deliveryRating,
                    packagingRating,
                    driverRating,
                    comment,
                  });
                  setShowRatingModal(false);
                }}
                className="flex-1 h-11 rounded-xl bg-[#43A047] text-white font-bold text-sm cursor-pointer"
              >
                إرسال التقييم
              </button>
              <button
                onClick={() => setShowRatingModal(false)}
                className="h-11 px-4 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm cursor-pointer"
              >
                لاحقاً
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
