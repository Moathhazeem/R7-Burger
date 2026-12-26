import { useEffect, useState } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  Eye,
  EyeOff,
  FileText,
  Flame,
  Lock,
  Mail,
  MapPin,
  Phone,
  Sparkles,
  Timer,
  User,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { R7_IMAGES } from '../shared/catalog';
import { FoodImage } from './FoodImage';

const ACCOUNTS_STORAGE_KEY = 'r7_burger_accounts_v1';

interface LocalAccount {
  name: string;
  email: string;
  phone: string;
  password: string;
}

function loadAccounts(): LocalAccount[] {
  try {
    const raw = localStorage.getItem(ACCOUNTS_STORAGE_KEY);
    return raw ? (JSON.parse(raw) as LocalAccount[]) : [];
  } catch {
    return [];
  }
}

function saveAccounts(list: LocalAccount[]) {
  try {
    localStorage.setItem(ACCOUNTS_STORAGE_KEY, JSON.stringify(list));
  } catch {
    // Ignore storage errors
  }
}

const SLIDES = [
  {
    icon: Flame,
    title: 'سماش برجر طازج على اللهب',
    desc: 'لحم أنجوس طازج يومياً يُضغط مباشرة على الصاج الساخن لحواف مقرمشة وعصارة لا تُقاوم.',
  },
  {
    icon: Sparkles,
    title: 'توصيات ذكاء اصطناعي تفهم ذوقك',
    desc: 'مساعد عربي ذكي يرشّح لك الوجبة المناسبة لوقتك ويطبّق أفضل كوبون خصم بضغطة واحدة.',
  },
  {
    icon: Timer,
    title: 'تتبع لحظي حتى باب منزلك',
    desc: 'راقب حالة التحضير وحركة المندوب مباشرة على الخريطة مع إمكانية الإلغاء قبل الانطلاق.',
  },
];

const TERMS_SECTIONS = [
  {
    title: '1. الطلبات والأسعار',
    body: 'جميع أسعار الوجبات والإضافات في مطعم R7 Burger & Maxecani معروضة بعملة الشيكل (₪) وتشمل ضريبة القيمة المضافة. قد تختلف رسوم التوصيل حسب المنطقة وتظهر واضحة قبل تأكيد الطلب.',
  },
  {
    title: '2. التوصيل والوقت المتوقع',
    body: 'نلتزم بتحضير الطلبات طازجة وتوصيلها خلال 25 إلى 40 دقيقة في الظروف الاعتيادية. في أوقات الذروة أو الأحوال الجوية قد يمتد الوقت قليلاً، ويمكنك متابعة موقع المندوب مباشرة من التطبيق.',
  },
  {
    title: '3. سياسة الإلغاء والتعديل',
    body: 'يمكنك إلغاء الطلب مجاناً مع ذكر السبب قبل خروجه مع المندوب. بعد بدء التوصيل لا يمكن إلغاء الطلب لضمان سلامة وجودة الطعام الطازج.',
  },
  {
    title: '4. مكونات الطعام والحساسية',
    body: 'تحتوي بعض وجباتنا على القمح (الجلوتين)، الحليب، البيض، السمسم، أو الخردل. يرجى مراجعة قائمة مسببات الحساسية لكل وجبة وكتابة أي ملاحظة خاصة للمطبخ قبل الإضافة للسلة.',
  },
  {
    title: '5. الكوبونات ونقاط الولاء',
    body: 'لا يمكن جمع أكثر من كوبون خصم في الطلب الواحد، وتخضع كل قسيمة لحد أدنى وتاريخ صلاحية. تُكتسب نقاط الولاء تلقائياً بعد تأكيد الطلب وتقييمه.',
  },
  {
    title: '6. الخصوصية وحماية البيانات',
    body: 'تُستخدم بياناتك (الاسم، البريد الإلكتروني، رقم الجوال، والعناوين) حصراً لتجهيز وتوصيل طلباتك وتحسين تجربة التوصيات داخل التطبيق، ولا يتم مشاركتها مع أي جهة خارجية لأغراض تسويقية.',
  },
];

export function OnboardingSplash() {
  const { completeOnboarding, showToast } = useApp();
  const [stage, setStage] = useState<'splash' | 'onboarding' | 'auth' | 'terms'>('splash');
  const [slideIdx, setSlideIdx] = useState(0);
  const [authTab, setAuthTab] = useState<'login' | 'signup'>('login');

  // Login form state (ONLY email + password)
  const [loginEmail, setLoginEmail] = useState('');
  const [loginPassword, setLoginPassword] = useState('');
  const [showLoginPwd, setShowLoginPwd] = useState(false);

  // Signup form state (Full name, email, phone, password, confirm password, terms)
  const [fullName, setFullName] = useState('');
  const [signupEmail, setSignupEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [signupPassword, setSignupPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showSignupPwd, setShowSignupPwd] = useState(false);
  const [showConfirmPwd, setShowConfirmPwd] = useState(false);
  const [acceptedTerms, setAcceptedTerms] = useState(false);

  const [errorMsg, setErrorMsg] = useState('');

  useEffect(() => {
    const t = setTimeout(() => setStage('onboarding'), 950);
    return () => clearTimeout(t);
  }, []);

  // Dedicated Splash Screen with real brand logo
  if (stage === 'splash') {
    return (
      <div className="absolute inset-0 z-50 flex flex-col items-center justify-center bg-[#0D0D0D] text-[#FAF3E0]">
        <div className="flex flex-col items-center animate-r7-splash">
          <div className="w-28 h-28 rounded-3xl overflow-hidden shadow-2xl shadow-[#D62828]/40 border border-white/10 mb-5 bg-[#B83C14]">
            <img
              src={R7_IMAGES.logo}
              alt="R7 Burger & Maxecani"
              className="w-full h-full object-cover"
            />
          </div>
          <h1 className="text-3xl font-bold tracking-tight text-white">R7 Burger</h1>
          <p className="text-xs text-[#FAF3E0]/70 mt-2">برجر مشوي على أصوله · توصيل ذكي</p>
        </div>
      </div>
    );
  }

  // Dedicated Terms & Conditions Page
  if (stage === 'terms') {
    return (
      <div className="absolute inset-0 z-50 flex flex-col bg-[#FAF3E0] dark:bg-[#0D0D0D] text-[#0D0D0D] dark:text-[#FAF3E0] animate-r7-slide-up">
        <div className="shrink-0 px-4 py-3 bg-[#D62828] text-white flex items-center gap-3">
          <button
            type="button"
            onClick={() => setStage('auth')}
            aria-label="العودة"
            className="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 flex items-center justify-center cursor-pointer"
          >
            <ArrowRight className="w-5 h-5" />
          </button>
          <div className="min-w-0">
            <h2 className="text-sm font-bold flex items-center gap-1.5">
              <FileText className="w-4 h-4" />
              <span>الشروط والأحكام</span>
            </h2>
            <p className="text-[10px] text-white/80">R7 Burger & Maxecani</p>
          </div>
        </div>

        <div className="flex-1 overflow-y-auto p-4 space-y-3">
          <div className="p-3.5 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 flex items-center gap-3">
            <img
              src={R7_IMAGES.logo}
              alt="R7 Burger"
              className="w-11 h-11 rounded-xl object-cover shrink-0"
            />
            <div className="text-xs leading-relaxed text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
              باستخدامك لتطبيق <strong className="text-[#0D0D0D] dark:text-white">R7 Burger & Maxecani</strong> أو إنشاء حساب جديد، فإنك توافق على الشروط والأحكام التالية الخاصة بالطلبات والتوصيل.
            </div>
          </div>

          {TERMS_SECTIONS.map((sec) => (
            <section
              key={sec.title}
              className="p-4 rounded-2xl bg-white dark:bg-[#171717] border border-[#0D0D0D]/8 dark:border-white/10 space-y-1.5"
            >
              <h3 className="text-sm font-bold text-[#D62828] dark:text-[#FF6347]">{sec.title}</h3>
              <p className="text-xs leading-relaxed text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
                {sec.body}
              </p>
            </section>
          ))}

          <p className="text-[11px] text-center opacity-55 pt-1 pb-2">
            آخر تحديث: ديسمبر 2026 · مطعم R7 Burger & Maxecani
          </p>
        </div>

        <div className="shrink-0 p-4 bg-white dark:bg-[#141414] border-t border-[#0D0D0D]/10 dark:border-white/10 flex gap-2">
          <button
            type="button"
            onClick={() => {
              setAcceptedTerms(true);
              setErrorMsg('');
              setAuthTab('signup');
              setStage('auth');
            }}
            className="flex-1 h-11 rounded-xl bg-[#43A047] text-white font-bold text-sm flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <CheckCircle2 className="w-4 h-4" />
            <span>أوافق على الشروط</span>
          </button>
          <button
            type="button"
            onClick={() => setStage('auth')}
            className="h-11 px-4 rounded-xl border border-[#0D0D0D]/15 dark:border-white/15 text-sm font-semibold cursor-pointer"
          >
            رجوع
          </button>
        </div>
      </div>
    );
  }

  const handleLoginSubmit = () => {
    setErrorMsg('');
    const email = loginEmail.trim().toLowerCase();
    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      setErrorMsg('يرجى إدخال بريد إلكتروني صحيح.');
      return;
    }
    if (!loginPassword) {
      setErrorMsg('يرجى إدخال كلمة المرور.');
      return;
    }

    const accounts = loadAccounts();
    const matched = accounts.find((a) => a.email.toLowerCase() === email);
    if (matched && matched.password !== loginPassword) {
      setErrorMsg('كلمة المرور غير صحيحة لهذا الحساب.');
      return;
    }

    completeOnboarding({
      isAuthenticated: true,
      isGuest: false,
      id: `usr-${Date.now()}`,
      name: matched?.name || email.split('@')[0],
      email,
      phone: matched?.phone || '',
    });
    showToast('تم تسجيل الدخول بنجاح', 'success');
  };

  const handleSignupSubmit = () => {
    setErrorMsg('');
    const name = fullName.trim();
    const email = signupEmail.trim().toLowerCase();
    const cleanPhone = phone.trim();

    if (!name) {
      setErrorMsg('يرجى إدخال الاسم الكامل.');
      return;
    }
    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      setErrorMsg('يرجى إدخال بريد إلكتروني صحيح.');
      return;
    }
    if (!cleanPhone || cleanPhone.replace(/\D/g, '').length < 7) {
      setErrorMsg('يرجى إدخال رقم جوال صحيح.');
      return;
    }
    if (signupPassword.length < 6) {
      setErrorMsg('كلمة المرور يجب أن تكون 6 أحرف أو أرقام على الأقل.');
      return;
    }
    if (signupPassword !== confirmPassword) {
      setErrorMsg('كلمتا المرور غير متطابقتين.');
      return;
    }
    if (!acceptedTerms) {
      setErrorMsg('يرجى الموافقة على الشروط والأحكام لإتمام إنشاء الحساب.');
      return;
    }

    const formattedPhone = cleanPhone.startsWith('+') ? cleanPhone : `+970 ${cleanPhone}`;
    const accounts = loadAccounts().filter((a) => a.email.toLowerCase() !== email);
    saveAccounts([...accounts, { name, email, phone: formattedPhone, password: signupPassword }]);

    completeOnboarding({
      isAuthenticated: true,
      isGuest: false,
      id: `usr-${Date.now()}`,
      name,
      email,
      phone: formattedPhone,
    });
    showToast('تم إنشاء حسابك بنجاح، أهلاً بك!', 'success');
  };

  const ActiveIcon = SLIDES[slideIdx].icon;

  return (
    <div className="absolute inset-0 z-50 flex flex-col overflow-y-auto bg-[#FAF3E0] dark:bg-[#0D0D0D] text-[#0D0D0D] dark:text-[#FAF3E0]">
      {/* Mobile Visual Top Hero */}
      <div className={`relative ${stage === 'auth' ? 'h-40' : 'h-60'} shrink-0 overflow-hidden bg-[#0D0D0D] transition-all`}>
        <FoodImage
          src={R7_IMAGES.smash}
          alt="R7 Double Smash Burger"
          className="w-full h-full object-cover opacity-85"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-[#0D0D0D] via-[#0D0D0D]/40 to-transparent" />
        <button
          onClick={() => completeOnboarding({ isGuest: true, isAuthenticated: false, name: 'ضيف R7' })}
          className="absolute top-3 left-3 h-8 px-3 rounded-xl bg-black/60 backdrop-blur-sm text-white text-[11px] font-semibold cursor-pointer"
        >
          تخطي كضيف
        </button>
        <div className="absolute bottom-3.5 right-4 left-4 text-white flex items-center gap-3">
          <img
            src={R7_IMAGES.logo}
            alt="R7 Burger"
            className="w-11 h-11 rounded-xl object-cover border border-white/20 shrink-0"
          />
          <div>
            <div className="text-xl font-extrabold leading-tight">R7 Burger</div>
            <p className="text-[11px] text-[#FAF3E0]/85 flex items-center gap-1 mt-0.5">
              <MapPin className="w-3 h-3 text-[#FF6347]" />
              <span>نابلس · توصيل سريع خلال 25 دقيقة</span>
            </p>
          </div>
        </div>
      </div>

      {/* Onboarding or Auth Body */}
      <div className="flex-1 flex flex-col justify-between p-4 sm:p-5">
        {stage === 'onboarding' ? (
          <div className="flex-1 flex flex-col justify-between gap-6 animate-r7-slide-up">
            <div className="space-y-4 pt-3">
              <div className="w-12 h-12 rounded-2xl bg-[#D62828]/12 dark:bg-[#D62828]/25 text-[#D62828] dark:text-[#FF6347] flex items-center justify-center">
                <ActiveIcon className="w-6 h-6" />
              </div>
              <h2 className="text-2xl font-extrabold leading-tight">
                {SLIDES[slideIdx].title}
              </h2>
              <p className="text-sm leading-relaxed text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
                {SLIDES[slideIdx].desc}
              </p>

              <div className="flex items-center gap-1.5 pt-2">
                {SLIDES.map((_, i) => (
                  <button
                    key={i}
                    onClick={() => setSlideIdx(i)}
                    aria-label={`شريحة ${i + 1}`}
                    className={`h-2 rounded-full transition-all cursor-pointer ${
                      slideIdx === i ? 'w-7 bg-[#D62828]' : 'w-2 bg-[#0D0D0D]/20 dark:bg-[#FAF3E0]/25'
                    }`}
                  />
                ))}
              </div>
            </div>

            <div className="space-y-2.5 pb-2">
              {slideIdx < SLIDES.length - 1 ? (
                <button
                  onClick={() => setSlideIdx((i) => i + 1)}
                  className="w-full h-12 rounded-2xl bg-[#D62828] active:scale-[0.98] text-white font-bold text-sm flex items-center justify-center gap-2 transition-transform cursor-pointer"
                >
                  <span>التالي</span>
                  <ArrowLeft className="w-4 h-4" />
                </button>
              ) : (
                <button
                  onClick={() => {
                    setAuthTab('login');
                    setStage('auth');
                  }}
                  className="w-full h-12 rounded-2xl bg-[#D62828] active:scale-[0.98] text-white font-bold text-sm flex items-center justify-center gap-2 transition-transform cursor-pointer"
                >
                  <span>تسجيل الدخول / إنشاء حساب</span>
                  <ArrowLeft className="w-4 h-4" />
                </button>
              )}
              <button
                onClick={() => completeOnboarding({ isGuest: true, isAuthenticated: false, name: 'ضيف R7' })}
                className="w-full h-11 rounded-2xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 text-sm font-semibold cursor-pointer"
              >
                ابدأ الطلب كضيف
              </button>
            </div>
          </div>
        ) : (
          <div className="space-y-3.5 animate-r7-slide-up pb-4">
            {/* Segmented Login / Sign Up Switch */}
            <div className="grid grid-cols-2 p-1 rounded-xl bg-[#0D0D0D]/6 dark:bg-white/8">
              <button
                type="button"
                onClick={() => {
                  setAuthTab('login');
                  setErrorMsg('');
                }}
                className={`h-10 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
                  authTab === 'login'
                    ? 'bg-[#D62828] text-white shadow-sm'
                    : 'text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65'
                }`}
              >
                تسجيل الدخول
              </button>
              <button
                type="button"
                onClick={() => {
                  setAuthTab('signup');
                  setErrorMsg('');
                }}
                className={`h-10 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
                  authTab === 'signup'
                    ? 'bg-[#D62828] text-white shadow-sm'
                    : 'text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65'
                }`}
              >
                إنشاء حساب
              </button>
            </div>

            {authTab === 'login' ? (
              /* LOGIN: ONLY Email + Password */
              <div className="space-y-3 pt-1">
                <div className="space-y-1">
                  <label className="text-xs font-semibold flex items-center gap-1.5">
                    <Mail className="w-3.5 h-3.5 text-[#D62828]" />
                    <span>البريد الإلكتروني</span>
                  </label>
                  <input
                    type="email"
                    dir="ltr"
                    value={loginEmail}
                    onChange={(e) => setLoginEmail(e.target.value)}
                    placeholder="name@example.com"
                    className="w-full h-11 px-3 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-sm focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                  />
                </div>

                <div className="space-y-1">
                  <label className="text-xs font-semibold flex items-center gap-1.5">
                    <Lock className="w-3.5 h-3.5 text-[#D62828]" />
                    <span>كلمة المرور</span>
                  </label>
                  <div className="relative">
                    <input
                      type={showLoginPwd ? 'text' : 'password'}
                      dir="ltr"
                      value={loginPassword}
                      onChange={(e) => setLoginPassword(e.target.value)}
                      onKeyDown={(e) => e.key === 'Enter' && handleLoginSubmit()}
                      placeholder="••••••••"
                      className="w-full h-11 pl-10 pr-3 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-sm focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                    />
                    <button
                      type="button"
                      onClick={() => setShowLoginPwd((v) => !v)}
                      aria-label="إظهار أو إخفاء كلمة المرور"
                      className="absolute left-3 top-1/2 -translate-y-1/2 text-[#0D0D0D]/45 dark:text-[#FAF3E0]/45 cursor-pointer"
                    >
                      {showLoginPwd ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                    </button>
                  </div>
                </div>

                {errorMsg && (
                  <p className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347]">{errorMsg}</p>
                )}

                <button
                  type="button"
                  onClick={handleLoginSubmit}
                  className="w-full h-12 rounded-2xl bg-[#D62828] active:scale-[0.98] text-white font-bold text-sm transition-transform cursor-pointer mt-1"
                >
                  تسجيل الدخول
                </button>

                <p className="text-xs text-center text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65 pt-1">
                  ليس لديك حساب؟{' '}
                  <button
                    type="button"
                    onClick={() => {
                      setAuthTab('signup');
                      setErrorMsg('');
                    }}
                    className="font-bold text-[#D62828] dark:text-[#FF6347] hover:underline cursor-pointer"
                  >
                    أنشئ حساباً جديداً
                  </button>
                </p>
              </div>
            ) : (
              /* SIGN UP: Full Name, Email, Phone, Password, Confirm Password, Terms checkbox + link */
              <div className="space-y-2.5 pt-0.5">
                <div className="space-y-1">
                  <label className="text-[11px] font-semibold flex items-center gap-1.5">
                    <User className="w-3.5 h-3.5 text-[#D62828]" />
                    <span>الاسم الكامل</span>
                  </label>
                  <input
                    type="text"
                    value={fullName}
                    onChange={(e) => setFullName(e.target.value)}
                    placeholder="أدخل اسمك الكامل"
                    className="w-full h-10 px-3 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-xs focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                  />
                </div>

                <div className="space-y-1">
                  <label className="text-[11px] font-semibold flex items-center gap-1.5">
                    <Mail className="w-3.5 h-3.5 text-[#D62828]" />
                    <span>البريد الإلكتروني</span>
                  </label>
                  <input
                    type="email"
                    dir="ltr"
                    value={signupEmail}
                    onChange={(e) => setSignupEmail(e.target.value)}
                    placeholder="name@example.com"
                    className="w-full h-10 px-3 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-xs focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                  />
                </div>

                <div className="space-y-1">
                  <label className="text-[11px] font-semibold flex items-center gap-1.5">
                    <Phone className="w-3.5 h-3.5 text-[#D62828]" />
                    <span>رقم الجوال</span>
                  </label>
                  <div className="flex items-center gap-1.5" dir="ltr">
                    <span className="h-10 px-2.5 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] flex items-center font-semibold tabular-nums text-xs">
                      +970
                    </span>
                    <input
                      type="tel"
                      value={phone}
                      onChange={(e) => setPhone(e.target.value)}
                      placeholder="59 000 0000"
                      className="flex-1 h-10 px-3 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-xs tabular-nums focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-2">
                  <div className="space-y-1">
                    <label className="text-[11px] font-semibold flex items-center gap-1">
                      <Lock className="w-3 h-3 text-[#D62828]" />
                      <span>كلمة المرور</span>
                    </label>
                    <div className="relative">
                      <input
                        type={showSignupPwd ? 'text' : 'password'}
                        dir="ltr"
                        value={signupPassword}
                        onChange={(e) => setSignupPassword(e.target.value)}
                        placeholder="6+ أحرف"
                        className="w-full h-10 pl-8 pr-2.5 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-xs focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                      />
                      <button
                        type="button"
                        onClick={() => setShowSignupPwd((v) => !v)}
                        aria-label="إظهار كلمة المرور"
                        className="absolute left-2 top-1/2 -translate-y-1/2 text-[#0D0D0D]/45 dark:text-[#FAF3E0]/45 cursor-pointer"
                      >
                        {showSignupPwd ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                      </button>
                    </div>
                  </div>

                  <div className="space-y-1">
                    <label className="text-[11px] font-semibold flex items-center gap-1">
                      <Lock className="w-3 h-3 text-[#D62828]" />
                      <span>تأكيد كلمة المرور</span>
                    </label>
                    <div className="relative">
                      <input
                        type={showConfirmPwd ? 'text' : 'password'}
                        dir="ltr"
                        value={confirmPassword}
                        onChange={(e) => setConfirmPassword(e.target.value)}
                        placeholder="أعد الإدخال"
                        className="w-full h-10 pl-8 pr-2.5 rounded-xl border border-[#0D0D0D]/15 dark:border-[#FAF3E0]/20 bg-white dark:bg-[#161616] text-xs focus:outline-none focus:ring-2 focus:ring-[#D62828]"
                      />
                      <button
                        type="button"
                        onClick={() => setShowConfirmPwd((v) => !v)}
                        aria-label="إظهار تأكيد كلمة المرور"
                        className="absolute left-2 top-1/2 -translate-y-1/2 text-[#0D0D0D]/45 dark:text-[#FAF3E0]/45 cursor-pointer"
                      >
                        {showConfirmPwd ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                      </button>
                    </div>
                  </div>
                </div>

                {/* Terms & Conditions Checkbox + Dedicated Page Link */}
                <div className="flex items-start gap-2.5 pt-1">
                  <button
                    type="button"
                    role="checkbox"
                    aria-checked={acceptedTerms}
                    onClick={() => setAcceptedTerms((v) => !v)}
                    className={`w-5 h-5 mt-0.5 rounded-md border flex items-center justify-center shrink-0 text-xs font-bold transition-colors cursor-pointer ${
                      acceptedTerms
                        ? 'bg-[#43A047] border-[#43A047] text-white'
                        : 'bg-white dark:bg-[#161616] border-[#0D0D0D]/25 dark:border-white/25'
                    }`}
                  >
                    {acceptedTerms ? '✓' : ''}
                  </button>
                  <span className="text-[11px] leading-relaxed text-[#0D0D0D]/75 dark:text-[#FAF3E0]/75">
                    أوافق على{' '}
                    <button
                      type="button"
                      onClick={() => setStage('terms')}
                      className="font-bold text-[#D62828] dark:text-[#FF6347] underline underline-offset-2 cursor-pointer"
                    >
                      الشروط والأحكام وسياسة الخصوصية
                    </button>{' '}
                    الخاصة بمطعم R7 Burger.
                  </span>
                </div>

                {errorMsg && (
                  <p className="text-xs font-semibold text-[#D62828] dark:text-[#FF6347]">{errorMsg}</p>
                )}

                <button
                  type="button"
                  onClick={handleSignupSubmit}
                  className="w-full h-11 rounded-2xl bg-[#D62828] active:scale-[0.98] text-white font-bold text-sm transition-transform cursor-pointer"
                >
                  إنشاء الحساب
                </button>

                <p className="text-xs text-center text-[#0D0D0D]/65 dark:text-[#FAF3E0]/65">
                  لديك حساب بالفعل؟{' '}
                  <button
                    type="button"
                    onClick={() => {
                      setAuthTab('login');
                      setErrorMsg('');
                    }}
                    className="font-bold text-[#D62828] dark:text-[#FF6347] hover:underline cursor-pointer"
                  >
                    سجّل دخولك
                  </button>
                </p>
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
