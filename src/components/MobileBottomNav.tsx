import { Heart, Home, ReceiptText, Sparkles, User } from 'lucide-react';
import { useApp } from '../context/AppContext';

export function MobileBottomNav() {
  const { view, setView, setAiChatOpen, isAiChatOpen } = useApp();

  const items = [
    {
      key: 'home',
      label: 'الرئيسية',
      icon: Home,
      active: view === 'home' && !isAiChatOpen,
      onClick: () => {
        setAiChatOpen(false);
        setView('home');
      },
    },
    {
      key: 'orders',
      label: 'طلباتي',
      icon: ReceiptText,
      active: (view === 'orders' || view === 'tracking') && !isAiChatOpen,
      onClick: () => {
        setAiChatOpen(false);
        setView('orders');
      },
    },
    {
      key: 'ai',
      label: 'المساعد',
      icon: Sparkles,
      isCenter: true,
      active: isAiChatOpen,
      onClick: () => setAiChatOpen(!isAiChatOpen),
    },
    {
      key: 'favorites',
      label: 'المفضلة',
      icon: Heart,
      active: view === 'favorites' && !isAiChatOpen,
      onClick: () => {
        setAiChatOpen(false);
        setView('favorites');
      },
    },
    {
      key: 'profile',
      label: 'حسابي',
      icon: User,
      active:
        (view === 'profile' ||
          view === 'coupons' ||
          view === 'notifications') &&
        !isAiChatOpen,
      onClick: () => {
        setAiChatOpen(false);
        setView('profile');
      },
    },
  ];

  return (
    <nav className="shrink-0 z-30 bg-white/95 dark:bg-[#111111]/95 backdrop-blur-md border-t border-[#0D0D0D]/8 dark:border-white/10 px-2 pt-1.5 pb-2">
      <div className="grid grid-cols-5 items-end">
        {items.map((item) => {
          const Icon = item.icon;
          if (item.isCenter) {
            return (
              <button
                key={item.key}
                onClick={item.onClick}
                className="flex flex-col items-center justify-center -mt-5 cursor-pointer"
              >
                <div
                  className={`w-12 h-12 rounded-2xl flex items-center justify-center shadow-lg shadow-[#D62828]/30 bg-[#D62828] text-white transition-transform active:scale-95 ${
                    item.active ? 'ring-2 ring-[#D62828]/35 scale-105' : ''
                  }`}
                >
                  <Icon className="w-5 h-5" />
                </div>
                <span className="text-[10px] font-bold mt-1 text-[#D62828] dark:text-[#F54749] whitespace-nowrap">
                  {item.label}
                </span>
              </button>
            );
          }

          return (
            <button
              key={item.key}
              onClick={item.onClick}
              className={`flex flex-col items-center justify-center min-h-[44px] transition-colors cursor-pointer ${
                item.active
                  ? 'text-[#D62828] dark:text-[#FF6347]'
                  : 'text-[#0D0D0D]/55 dark:text-[#FAF3E0]/55'
              }`}
            >
              <Icon className="w-5 h-5" />
              <span className="text-[10px] font-semibold mt-1 whitespace-nowrap">{item.label}</span>
            </button>
          );
        })}
      </div>
      {/* Mobile Home Gesture Bar (shown inside frame on desktop) */}
      <div className="hidden sm:flex justify-center pt-2">
        <div className="w-28 h-1 rounded-full bg-[#0D0D0D]/20 dark:bg-white/25" />
      </div>
    </nav>
  );
}
