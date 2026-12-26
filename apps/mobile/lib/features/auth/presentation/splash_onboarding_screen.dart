import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../providers/auth_provider.dart';
import 'terms_screen.dart';

class _SlideData {
  const _SlideData(this.icon, this.title, this.desc);
  final IconData icon;
  final String title;
  final String desc;
}

const _slides = [
  _SlideData(
    Icons.local_fire_department_rounded,
    'سماش برجر طازج على اللهب',
    'لحم أنجوس طازج يومياً يُضغط مباشرة على الصاج الساخن لحواف مقرمشة وعصارة لا تُقاوم.',
  ),
  _SlideData(
    Icons.auto_awesome_rounded,
    'توصيات ذكاء اصطناعي تفهم ذوقك',
    'مساعد عربي ذكي يرشّح لك الوجبة المناسبة لوقتك ويطبّق أفضل كوبون خصم بضغطة واحدة.',
  ),
  _SlideData(
    Icons.timer_outlined,
    'تتبع لحظي حتى باب منزلك',
    'راقب حالة التحضير وحركة المندوب مباشرة على الخريطة مع إمكانية الإلغاء قبل الانطلاق.',
  ),
];

enum _EntryStage { splash, onboarding, auth }

class SplashOnboardingScreen extends ConsumerStatefulWidget {
  const SplashOnboardingScreen({super.key});

  @override
  ConsumerState<SplashOnboardingScreen> createState() =>
      _SplashOnboardingScreenState();
}

class _SplashOnboardingScreenState
    extends ConsumerState<SplashOnboardingScreen> {
  _EntryStage _stage = _EntryStage.splash;
  int _slideIdx = 0;
  bool _isSignup = false;
  Timer? _splashTimer;

  // Login controllers (ONLY email + password)
  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  bool _showLoginPass = false;

  // Signup controllers
  final _fullNameCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _showSignupPass = false;
  bool _showConfirmPass = false;
  bool _acceptedTerms = false;

  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) {
        final seen = ref.read(authProvider).hasSeenOnboarding;
        if (seen) {
          context.go('/');
        } else {
          setState(() => _stage = _EntryStage.onboarding);
        }
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    _fullNameCtrl.dispose();
    _signupEmailCtrl.dispose();
    _phoneCtrl.dispose();
    _signupPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    setState(() => _errorMsg = null);
    final err = await ref.read(authProvider.notifier).login(
          email: _loginEmailCtrl.text,
          password: _loginPassCtrl.text,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }
    showR7Toast(context, 'تم تسجيل الدخول بنجاح', tone: R7ToastTone.success);
    context.go('/');
  }

  Future<void> _submitSignup() async {
    setState(() => _errorMsg = null);
    final err = await ref.read(authProvider.notifier).signup(
          fullName: _fullNameCtrl.text,
          email: _signupEmailCtrl.text,
          phone: _phoneCtrl.text,
          password: _signupPassCtrl.text,
          confirmPassword: _confirmPassCtrl.text,
          acceptedTerms: _acceptedTerms,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }
    showR7Toast(context, 'تم إنشاء حسابك بنجاح، أهلاً بك!',
        tone: R7ToastTone.success);
    context.go('/');
  }

  Future<void> _openTerms() async {
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TermsScreen(
          onAccept: () => setState(() {
            _acceptedTerms = true;
            _errorMsg = null;
          }),
        ),
      ),
    );
    if (accepted == true && mounted) {
      setState(() {
        _acceptedTerms = true;
        _isSignup = true;
        _errorMsg = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == _EntryStage.splash) {
      return Scaffold(
        backgroundColor: R7Colors.night,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: R7Colors.brandRed.withValues(alpha: 0.45),
                      blurRadius: 36,
                    ),
                  ],
                ),
                child: R7FoodImage(
                  imageUrl: R7Config.brandLogoPath,
                  isLogo: true,
                  width: 112,
                  height: 112,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'R7 Burger',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'برجر مشوي على أصوله · نابلس',
                style: TextStyle(
                  color: R7Colors.cream.withValues(alpha: 0.72),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final slide = _slides[_slideIdx];

    return Scaffold(
      body: Column(
        children: [
          // Top hero banner
          SizedBox(
            height: _stage == _EntryStage.auth ? 175 : 250,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const R7FoodImage(
                  imageUrl:
                      '/src/assets/images/r7_hero_smash_burger_1798213084513.jpg',
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        R7Colors.night,
                        Color(0x660D0D0D),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.6),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          ref.read(authProvider.notifier).continueAsGuest();
                          context.go('/');
                        },
                        child: const Text('تخطي كضيف',
                            style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  right: 16,
                  left: 16,
                  child: Row(
                    children: [
                      R7FoodImage(
                        imageUrl: R7Config.brandLogoPath,
                        isLogo: true,
                        width: 44,
                        height: 44,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'R7 Burger',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  size: 13, color: R7Colors.coral),
                              const SizedBox(width: 3),
                              Text(
                                'نابلس · توصيل سريع خلال 25 دقيقة',
                                style: TextStyle(
                                  color: R7Colors.cream.withValues(alpha: 0.85),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _stage == _EntryStage.onboarding
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: R7Colors.brandRed.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(slide.icon,
                              color: R7Colors.brandRed, size: 26),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          slide.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.desc,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: (isDark ? R7Colors.cream : R7Colors.night)
                                .withValues(alpha: 0.75),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: List.generate(_slides.length, (i) {
                            final active = i == _slideIdx;
                            return GestureDetector(
                              onTap: () => setState(() => _slideIdx = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.only(left: 6),
                                width: active ? 28 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? R7Colors.brandRed
                                      : (isDark ? R7Colors.cream : R7Colors.night)
                                          .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 44),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: R7Colors.brandRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              if (_slideIdx < _slides.length - 1) {
                                setState(() => _slideIdx++);
                              } else {
                                setState(() => _stage = _EntryStage.auth);
                              }
                            },
                            child: Text(
                              _slideIdx < _slides.length - 1
                                  ? 'التالي'
                                  : 'تسجيل الدخول / إنشاء حساب',
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              ref.read(authProvider.notifier).continueAsGuest();
                              context.go('/');
                            },
                            child: const Text('ابدأ الطلب كضيف',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Segmented Login / Sign Up toggle
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: (isDark ? Colors.white : R7Colors.night)
                                .withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _isSignup = false;
                                    _errorMsg = null;
                                  }),
                                  child: Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: !_isSignup
                                          ? R7Colors.brandRed
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'تسجيل الدخول',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: !_isSignup ? Colors.white : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _isSignup = true;
                                    _errorMsg = null;
                                  }),
                                  child: Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _isSignup
                                          ? R7Colors.brandRed
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'إنشاء حساب',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: _isSignup ? Colors.white : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (!_isSignup) ...[
                          // Login: ONLY Email + Password
                          const _FieldLabel('البريد الإلكتروني'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _loginEmailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'name@example.com',
                                prefixIcon: Icon(Icons.mail_outline_rounded, size: 18),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const _FieldLabel('كلمة المرور'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _loginPassCtrl,
                              obscureText: !_showLoginPass,
                              onSubmitted: (_) => _submitLogin(),
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                      () => _showLoginPass = !_showLoginPass),
                                  icon: Icon(
                                    _showLoginPass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Text(_errorMsg!,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: R7Colors.brandRed)),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: R7Colors.brandRed,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: _submitLogin,
                              child: const Text('تسجيل الدخول',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => setState(() {
                              _isSignup = true;
                              _errorMsg = null;
                            }),
                            child: const Text('ليس لديك حساب؟ أنشئ حساباً جديداً',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: R7Colors.brandRed)),
                          ),
                        ] else ...[
                          // Sign Up: Full name, Email, Phone (+970), Password, Confirm Password, Terms
                          const _FieldLabel('الاسم الكامل'),
                          TextField(
                            controller: _fullNameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'أدخل اسمك الكامل',
                              prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const _FieldLabel('البريد الإلكتروني'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _signupEmailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'name@example.com',
                                prefixIcon: Icon(Icons.mail_outline_rounded, size: 18),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const _FieldLabel('رقم الجوال (+970)'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              children: [
                                Container(
                                  height: 48,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1A1A1A)
                                        : R7Colors.pureWhite,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: (isDark ? Colors.white : R7Colors.night)
                                          .withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: const Text('+970',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ])),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      hintText: '59 000 0000',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          const _FieldLabel('كلمة المرور'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _signupPassCtrl,
                              obscureText: !_showSignupPass,
                              decoration: InputDecoration(
                                hintText: '6+ أحرف أو أرقام',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                      () => _showSignupPass = !_showSignupPass),
                                  icon: Icon(
                                    _showSignupPass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const _FieldLabel('تأكيد كلمة المرور'),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _confirmPassCtrl,
                              obscureText: !_showConfirmPass,
                              decoration: InputDecoration(
                                hintText: 'أعد إدخال كلمة المرور',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                      () => _showConfirmPass = !_showConfirmPass),
                                  icon: Icon(
                                    _showConfirmPass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Checkbox(
                                value: _acceptedTerms,
                                activeColor: R7Colors.addToCartGreen,
                                onChanged: (v) =>
                                    setState(() => _acceptedTerms = v ?? false),
                              ),
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text('أوافق على ',
                                        style: TextStyle(fontSize: 11.5)),
                                    GestureDetector(
                                      onTap: _openTerms,
                                      child: const Text(
                                        'الشروط والأحكام وسياسة الخصوصية',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: R7Colors.brandRed,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_errorMsg != null) ...[
                            const SizedBox(height: 6),
                            Text(_errorMsg!,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: R7Colors.brandRed)),
                          ],
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: R7Colors.brandRed,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: _submitSignup,
                              child: const Text('إنشاء الحساب',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
