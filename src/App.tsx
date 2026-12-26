/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import { Moon, Sun, Wifi, BatteryCharging, Signal } from 'lucide-react';
import { AppProvider, useApp } from './context/AppContext';
import { OnboardingSplash } from './components/OnboardingSplash';
import { MobileAppBar } from './components/MobileAppBar';
import { HomeView } from './components/HomeView';
import { MealBuilderSheet } from './components/MealBuilderSheet';
import { CartDrawer } from './components/CartDrawer';
import { CheckoutView } from './components/CheckoutView';
import { TrackingView } from './components/TrackingView';
import { AiChatbotPanel } from './components/AiChatbotPanel';
import { MobileBottomNav } from './components/MobileBottomNav';
import {
  CouponsView,
  FavoritesView,
  NotificationsView,
  OrdersView,
  ProfileView,
} from './components/OrdersAndRetentionViews';

function R7MobileFrameApp() {
  const { hasSeenOnboarding, view, theme, toggleTheme, toast, routePath, selectedMeal, goBack } = useApp();
  const fullPageRoute = routePath === '/cart' || routePath.startsWith('/menu/');

  return (
    <div className="min-h-[100dvh] w-full bg-[#EFE7D5] dark:bg-[#050505] sm:flex sm:items-center sm:justify-center sm:p-4 transition-colors duration-200 relative overflow-hidden">
      {/* Subtle Desktop Studio Background Glow */}
      <div className="hidden sm:block pointer-events-none absolute -top-24 -right-24 w-96 h-96 rounded-full bg-[#D62828]/10 blur-3xl" />
      <div className="hidden sm:block pointer-events-none absolute -bottom-24 -left-24 w-96 h-96 rounded-full bg-[#FF6347]/10 blur-3xl" />

      {/* Minimal Theme Toggle Beside Device on Desktop */}
      <div className="hidden lg:flex flex-col gap-2.5 fixed left-6 top-1/2 -translate-y-1/2 z-30">
        <button
          onClick={toggleTheme}
          title="تبديل الوضع الليلي والنهاري"
          className="h-11 px-4 rounded-2xl bg-white/90 dark:bg-[#161616]/90 backdrop-blur-md border border-[#0D0D0D]/10 dark:border-white/12 text-xs font-bold text-[#0D0D0D] dark:text-[#FAF3E0] shadow-md flex items-center gap-2 hover:border-[#D62828]/50 transition-colors cursor-pointer whitespace-nowrap"
        >
          {theme === 'dark' ? (
            <Sun className="w-4 h-4 text-[#FFC700]" />
          ) : (
            <Moon className="w-4 h-4 text-[#0D0D0D]" />
          )}
          <span>{theme === 'dark' ? 'الوضع النهاري' : 'الوضع الليلي'}</span>
        </button>
      </div>

      {/* True Native Mobile App Chassis (Edge-to-edge on phones, framed flagship device on desktop) */}
      <div
        className="relative w-full h-[100dvh] sm:w-[404px] sm:h-[min(856px,calc(100dvh-2rem))] sm:rounded-[44px] bg-[#FAF3E0] dark:bg-[#0D0D0D] text-[#0D0D0D] dark:text-[#FAF3E0] sm:border-[10px] sm:border-[#1A1A1A] sm:dark:border-[#242424] sm:shadow-[0_32px_90px_-20px_rgba(0,0,0,0.45)] flex flex-col overflow-hidden"
      >
        {/* Native Mobile Status Bar (Shown in desktop device frame) */}
        <div
          dir="ltr"
          className="hidden sm:flex shrink-0 h-9 px-6 items-center justify-between text-[11px] font-bold bg-[#FAF3E0] dark:bg-[#0D0D0D] text-[#0D0D0D] dark:text-[#FAF3E0] relative select-none"
        >
          <span className="tabular-nums">09:41</span>
          {/* Dynamic Island */}
          <div className="w-24 h-5 rounded-full bg-[#0D0D0D] dark:bg-black" />
          <div className="flex items-center gap-1.5">
            <Signal className="w-3.5 h-3.5" />
            <Wifi className="w-3.5 h-3.5" />
            <BatteryCharging className="w-4 h-4" />
          </div>
        </div>

        {/* App Entry Splash / Onboarding / OTP Auth (contained inside phone screen!) */}
        {!hasSeenOnboarding && <OnboardingSplash />}

        {/* Compact Mobile App Bar */}
        {!fullPageRoute && <MobileAppBar />}

        {/* Scrollable Native Screen Content */}
        <main className="flex-1 overflow-y-auto overflow-x-hidden scroll-smooth">
          {routePath === '/cart' ? (
            <CartDrawer />
          ) : routePath.startsWith('/menu/') ? (
            selectedMeal ? <MealBuilderSheet /> : (
              <section className="p-6 text-center space-y-4">
                <p className="font-semibold">المنتج غير موجود</p>
                <button onClick={goBack} className="h-10 px-5 rounded-xl bg-[#D62828] text-white text-sm font-bold">العودة</button>
              </section>
            )
          ) : (
            <>
              {view === 'home' && <HomeView />}
              {view === 'checkout' && <CheckoutView />}
              {view === 'tracking' && <TrackingView />}
              {view === 'orders' && <OrdersView />}
              {view === 'favorites' && <FavoritesView />}
              {view === 'coupons' && <CouponsView />}
              {view === 'notifications' && <NotificationsView />}
              {view === 'profile' && <ProfileView />}
            </>
          )}
        </main>

        {/* Native Bottom Navigation Bar (Always visible inside phone!) */}
        {!fullPageRoute && <MobileBottomNav />}

        {/* In-Phone Native Bottom Sheets */}
        <AiChatbotPanel />

        {/* In-Phone Toast Notification */}
        {toast && (
          <div className="absolute bottom-20 left-4 right-4 z-50 animate-r7-slide-up pointer-events-none">
            <div
              className={`px-4 py-2.5 rounded-2xl text-xs font-bold text-center shadow-lg text-white ${
                toast.tone === 'success'
                  ? 'bg-[#43A047]'
                  : toast.tone === 'error'
                  ? 'bg-[#D62828]'
                  : 'bg-[#0D0D0D] dark:bg-[#222222]'
              }`}
            >
              {toast.message}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default function App() {
  return (
    <AppProvider>
      <R7MobileFrameApp />
    </AppProvider>
  );
}
