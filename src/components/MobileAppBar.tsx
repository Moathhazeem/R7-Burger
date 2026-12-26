import { Bell, ChevronDown, MapPin, Moon, ShoppingBag, Sun } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { R7_IMAGES } from '../shared/catalog';

export function MobileAppBar() {
  const {
    theme,
    toggleTheme,
    addresses,
    selectedAddressId,
    setView,
    unreadCount,
    cartCount,
    setCartOpen,
  } = useApp();

  const selectedAddress =
    addresses.find((a) => a.id === selectedAddressId) ?? addresses[0];

  return (
    <header className="shrink-0 z-20 px-4 pt-2 pb-2.5 bg-[#FAF3E0]/95 dark:bg-[#0D0D0D]/95 backdrop-blur-md border-b border-[#0D0D0D]/8 dark:border-white/10">
      <div className="flex items-center justify-between gap-2">
        {/* Right: Brand (Home) + Delivery Location (Profile/Addresses) */}
        <div className="flex items-center gap-2 min-w-0">
          <button
            onClick={() => setView('home')}
            aria-label="الصفحة الرئيسية"
            title="الصفحة الرئيسية"
            className="w-10 h-10 rounded-xl overflow-hidden shrink-0 border border-[#D62828]/20 shadow-sm bg-[#B83C14] active:scale-95 transition-transform cursor-pointer"
          >
            <img
              src={R7_IMAGES.logo}
              alt="R7 Burger"
              className="w-full h-full object-cover"
            />
          </button>
          <button
            onClick={() => setView('profile')}
            className="min-w-0 text-right cursor-pointer"
          >
            <div className="flex items-center gap-1 text-[11px] text-[#0D0D0D]/60 dark:text-[#FAF3E0]/60 leading-none">
              <MapPin className="w-3 h-3 text-[#D62828] dark:text-[#FF6347] shrink-0" />
              <span>التوصيل إلى</span>
              <ChevronDown className="w-3 h-3 shrink-0" />
            </div>
            <div className="text-xs font-bold truncate max-w-[140px] mt-0.5">
              {selectedAddress?.labelAr || 'نابلس'}
            </div>
          </button>
        </div>

        {/* Left: Theme, Notifications, Cart */}
        <div className="flex items-center gap-1.5 shrink-0">
          <button
            onClick={toggleTheme}
            aria-label="تبديل المظهر"
            className="w-9 h-9 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex items-center justify-center cursor-pointer"
          >
            {theme === 'dark' ? (
              <Sun className="w-4 h-4 text-[#FFC700]" />
            ) : (
              <Moon className="w-4 h-4 text-[#0D0D0D]" />
            )}
          </button>

          <button
            onClick={() => setView('notifications')}
            aria-label="الإشعارات"
            className="relative w-9 h-9 rounded-xl bg-white dark:bg-[#1A1A1A] border border-[#0D0D0D]/8 dark:border-white/10 flex items-center justify-center cursor-pointer"
          >
            <Bell className="w-4 h-4" />
            {unreadCount > 0 && (
              <span className="absolute -top-1 -left-1 min-w-[16px] h-4 px-1 rounded-full bg-[#D62828] text-white text-[9px] font-bold flex items-center justify-center tabular-nums">
                {unreadCount}
              </span>
            )}
          </button>

          <button
            onClick={() => setCartOpen(true)}
            aria-label="السلة"
            className="relative h-9 px-2.5 rounded-xl bg-[#D62828] text-white flex items-center gap-1 cursor-pointer"
          >
            <ShoppingBag className="w-4 h-4" />
            {cartCount > 0 && (
              <span className="text-xs font-extrabold tabular-nums">{cartCount}</span>
            )}
          </button>
        </div>
      </div>
    </header>
  );
}
