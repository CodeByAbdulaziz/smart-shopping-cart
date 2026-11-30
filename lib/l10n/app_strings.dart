import 'package:flutter/material.dart';

import 'marketplace_ar.dart';
import 'profile_ar.dart';
import 'catalog_ar.dart';
import 'grocery_research_ar.dart';
import 'product_research_ar.dart';
import 'workshop_ar.dart';
import 'restoration_ar.dart';

import '../data/demo_products.dart';
import '../data/equipment_products.dart';

/// The English text is the key. Keeping both languages here makes student edits easy.
class AppStrings {
  const AppStrings(this.language);
  final String language;
  bool get isArabic => language == 'ar';
  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode);
  static final Set<String> untranslated = {};

  String t(String value) {
    if (!isArabic) return value;
    if (arabic.containsKey(value)) return arabic[value]!;
    for (final product in [...demoProducts, ...equipmentProducts]) {
      if (value == product.name) return product.nameAr;
      if (value == product.description) return product.descriptionAr;
      if (value == product.brand || value == product.brand.toUpperCase()) {
        return value;
      }
    }
    final patterns = <(String, String Function(RegExpMatch))>[
      (r'^(\d+) essentials to explore$', (m) => '${m[1]} منتجات بانتظارك'),
      (r'^(\d+) equipment items$', (m) => '${m[1]} منتجات للمعدات'),
      (
        r'^(\d+) items picked\. Looking good!$',
        (m) => '${m[1]} منتجات في عربتك. اختيار موفق!',
      ),
      (r'^View cart · (\d+) items$', (m) => 'عرض العربة · ${m[1]} منتجات'),
      (
        r'^Add another · (\d+) in cart$',
        (m) => 'أضف قطعة أخرى · ${m[1]} في العربة',
      ),
      (r'^(.+) added to cart\.$', (m) => 'تمت إضافة ${t(m[1]!)} إلى العربة.'),
      (r'^Demo nutrition • (.+)$', (m) => 'قيم غذائية تجريبية • ${t(m[1]!)}'),
      (r'^Remove (.+)$', (m) => 'حذف ${t(m[1]!)}'),
      (r'^Increase (.+)$', (m) => 'زيادة كمية ${t(m[1]!)}'),
      (r'^Decrease (.+)$', (m) => 'تقليل كمية ${t(m[1]!)}'),
      (r'^(.+) package illustration$', (m) => 'صورة عبوة ${t(m[1]!)}'),
      (r'^Aisle (\d+)$', (m) => 'الممر ${m[1]}'),
      (r'^Shelf (\d+)$', (m) => 'الرف ${m[1]}'),
      (r'^Continue into aisle (\d+)$', (m) => 'تابع إلى الممر ${m[1]}'),
      (r'^Your item is at shelf (\d+)$', (m) => 'منتجك على الرف ${m[1]}'),
      (
        r'^Turn left toward shelf (\d+)$',
        (m) => 'انعطف يساراً نحو الرف ${m[1]}',
      ),
      (
        r'^Turn right toward shelf (\d+)$',
        (m) => 'انعطف يميناً نحو الرف ${m[1]}',
      ),
    ];
    for (final entry in patterns) {
      final match = RegExp(entry.$1).firstMatch(value);
      if (match != null) return entry.$2(match);
    }
    if (value.contains(' / ')) return value.split(' / ').map(t).join(' / ');
    final quantity = RegExp(r'^([\d.]+) (g|mg|mg/L|ml|L|IU)$')
        .firstMatch(value);
    if (quantity != null) {
      final unit = switch (quantity[2]) {
        'g' => 'غ',
        'mg' => 'ملغ',
        'mg/L' => 'ملغ/لتر',
        'ml' => 'مل',
        'L' => 'لتر',
        'IU' => 'وحدة دولية',
        _ => quantity[2]!,
      };
      return '${quantity[1]} $unit';
    }
    if (value.contains('SAR ')) {
      return value
          .replaceAll('SAR ', 'ر.س ')
          .replaceAll(' each', ' للقطعة')
          .replaceAll(' ml', ' مل')
          .replaceAll(' L', ' لتر')
          .replaceAll(' g', ' غ');
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        value.startsWith('SMARTCART:') ||
        value.startsWith('SC-') ||
        RegExp(r'^[PE]\d{3}$').hasMatch(value) ||
        value == 'SmartCart' ||
        RegExp(r'^(?=.*\d)[A-Z0-9][A-Z0-9 ._/-]*$').hasMatch(value)) {
      return value;
    }
    untranslated.add(value);
    return value;
  }

  static final arabic = <String, String>{
    ...marketplaceArabic,
    ...profileArabic,
    ...productResearchArabic,
    ...groceryResearchArabic,
    ...catalogArabic,
    ...workshopArabic,
    ...restorationArabic,
    'Scan a product label to explore its details.':
        'امسح ملصق المنتج لاستكشاف تفاصيله.',
    'Product not found': 'المنتج غير موجود',
    'This product link is invalid or no longer available.':
        'رابط المنتج غير صالح أو لم يعد متاحاً.',
    'Explore with a scan.': 'اكتشف المنتج بمسح الرمز.',
    'Scan a product label to view its details. Add it to your cart when you are ready.':
        'امسح ملصق المنتج لعرض تفاصيله. أضفه إلى عربتك عندما ترغب.',
    'Scanning opens product details. It does not add the product to your cart.':
        'المسح يفتح تفاصيل المنتج ولا يضيفه إلى عربتك.',
    'Enter a product URL or ID.': 'أدخل رابط المنتج أو معرّفه.',
    'Product URL or ID': 'رابط المنتج أو معرّفه',
    'View product': 'عرض المنتج',
    'Use the Add button to put a product in your cart.':
        'استخدم زر الإضافة لوضع المنتج في عربتك.',
    'Your phone opens product details. Only the Add button changes your cart.':
        'يفتح الهاتف تفاصيل المنتج. زر الإضافة وحده يضيفه إلى العربة.',
    'smart cart': 'SmartCart',
    'DEMO': 'نسخة تجريبية',
    'Products': 'المنتجات',
    'Scan': 'المسح',
    'Cart': 'العربة',
    'Settings': 'الإعدادات',
    'A little smarter. A lot easier.': 'تسوّق أذكى. حياة أسهل.',
    'Your everyday shop,\nreimagined.': 'تسوّقك اليومي،\nبطريقة أذكى.',
    'Pick your favourites. Scan as you go.\nEnjoy a simpler way to fill your cart.':
        'اختر ما تحب وامسح الرمز أثناء التسوّق.\nتجربة أسهل لملء عربتك.',
    'Start shopping': 'ابدأ التسوّق',
    'Try the scanner': 'جرّب الماسح',
    'A fresh take on your grocery trip': 'تجربة جديدة لتسوّق احتياجاتك',
    'Less waiting, more living': 'انتظار أقل، وقت أكثر لك',
    'Good shopping. Three simple steps.': 'تسوّق مريح في ثلاث خطوات.',
    'Discover your essentials': 'اكتشف احتياجاتك',
    'Browse familiar favourites and see what is inside.':
        'تصفّح منتجاتك المفضلة وتعرّف على مكوناتها.',
    'Scan. Add. Keep going.': 'امسح. أضف. واصل التسوّق.',
    'Scan a product QR label and watch your cart update.':
        'امسح رمز المنتج وشاهد عربتك تتحدث فوراً.',
    'Leave with a little ease': 'أكمل رحلتك بسهولة',
    'Review your total and get an instant demo receipt.':
        'راجع الإجمالي واحصل على إيصال تجريبي فوري.',
    'Graduation project prototype. Prices and nutrition are editable demo data. Checkout is simulated.': 'نموذج لمشروع تخرج. الأسعار والقيم الغذائية تجريبية وقابلة للتعديل. إتمام الشراء محاكاة.',
    'The everyday collection': 'اختياراتك اليومية',
    'Fresh picks for your cart': 'اختيارات طازجة لعربتك',
    'A few familiar favourites. A smarter way to shop.':
        'منتجات مألوفة تحبها. وطريقة أذكى للتسوّق.',
    'Search your essentials': 'ابحث عن احتياجاتك',
    'All products': 'كل المنتجات',
    'All': 'الكل',
    'Dairy': 'الألبان',
    'Drinks': 'المشروبات',
    'Snacks': 'الوجبات الخفيفة',
    'No products found. Try another name or category.':
        'لم نعثر على منتجات. جرّب اسماً أو فئة أخرى.',
    'Demo products and prices. Nutrition is illustrative; check the actual package for accurate information.': 'الأسعار والقيم الغذائية تجريبية. راجع العبوة الفعلية للحصول على معلومات دقيقة.',
    'Add to cart': 'أضف إلى العربة',
    'Product details': 'تفاصيل المنتج',
    'A look inside': 'القيم الغذائية',
    'Calories (kcal)': 'السعرات الحرارية',
    'Protein': 'البروتين',
    'Carbohydrates': 'الكربوهيدرات',
    'Fat': 'الدهون',
    'per 100 ml': 'لكل 100 مل',
    'per 50 g pack': 'لكل عبوة 50 غ',
    'per 48 g pack': 'لكل عبوة 48 غ',
    'Product QR code': 'رمز المنتج',
    'Illustrative nutrition and packaging. Refer to the real product label for dietary decisions.': 'القيم الغذائية تجريبية. راجع ملصق العبوة الحقيقية لمعرفة المعلومات الغذائية الدقيقة.',
    'Your shopping companion': 'رفيقك في التسوّق',
    'Scan it. Cart it.': 'امسح الرمز. أضف للعربة.',
    'Scan a SmartCart QR label, or use the manual options below.':
        'امسح رمز منتج SmartCart أو استخدم الخيارات اليدوية أدناه.',
    'Camera QR scanner': 'ماسح رموز الكاميرا',
    'Start camera': 'تشغيل الكاميرا',
    'Stop camera': 'إيقاف الكاميرا',
    'Camera permission': 'إذن استخدام الكاميرا',
    'Allow camera access to scan product QR labels. Video stays on your device and is never uploaded.': 'اسمح باستخدام الكاميرا لمسح رموز المنتجات. يبقى الفيديو على جهازك ولا يتم رفعه.',
    'Point the camera at a product QR label.': 'وجّه الكاميرا إلى رمز المنتج.',
    'Move the QR code away for 2 seconds before scanning it again.':
        'أبعد الرمز عن الكاميرا لمدة ثانيتين قبل مسحه مرة أخرى.',
    'Camera needs HTTPS. Open the public website to scan on your iPhone. Manual entry still works here.': 'تحتاج الكاميرا إلى اتصال HTTPS. افتح الموقع العام للمسح على آيفون. الإدخال اليدوي متاح هنا.',
    'Camera access was denied. Allow Camera in Safari website settings, then try again.': 'تم رفض إذن الكاميرا. اسمح بالكاميرا من إعدادات الموقع في سفاري ثم حاول مجدداً.',
    'No camera is available. Use manual QR entry or select a product below.':
        'لا توجد كاميرا متاحة. أدخل الرمز يدوياً أو اختر منتجاً أدناه.',
    'Unable to start the camera. Close other camera apps and try again, or use manual entry.': 'تعذر تشغيل الكاميرا. أغلق التطبيقات التي تستخدمها وحاول مجدداً، أو استخدم الإدخال اليدوي.',
    'Starting camera…': 'جارٍ تشغيل الكاميرا…',
    'Try again': 'حاول مجدداً',
    'Enter a QR payload': 'أدخل محتوى رمز المنتج',
    'Scan QR code': 'مسح رمز المنتج',
    'Scanning…': 'جارٍ المسح…',
    'Or, choose a product': 'أو اختر منتجاً',
    'Tap Scan to add one. Scan again to add another.':
        'اضغط على المسح لإضافة قطعة. امسح مجدداً لإضافة قطعة أخرى.',
    'Each scan adds one item. Your running total is always available in Cart.':
        'كل عملية مسح تضيف قطعة واحدة. يمكنك مراجعة الإجمالي في العربة.',
    'Enter a QR payload to scan.': 'أدخل محتوى رمز المنتج للمسح.',
    'Unknown or invalid QR code. Use a SmartCart product label.':
        'رمز غير معروف أو غير صالح. استخدم ملصق منتج SmartCart.',
    'Scanner unavailable. Please try again.': 'الماسح غير متاح. حاول مجدداً.',
    'Your shopping trip': 'رحلتك للتسوّق',
    'A cart full of good things': 'عربة مليئة باختياراتك',
    'Your next favourite is just a scan away.': 'منتجك المفضل التالي ينتظرك.',
    'Your cart is feeling light': 'عربتك فارغة حالياً',
    'Browse the essentials or scan a demo product\nto start your shopping trip.':
        'تصفّح المنتجات أو امسح رمز منتج\nلبدء رحلة التسوّق.',
    'Explore products': 'استكشف المنتجات',
    'Your trip at a glance': 'ملخص رحلتك',
    'Items': 'المنتجات',
    'Subtotal': 'المجموع الفرعي',
    'Additional charges': 'رسوم إضافية',
    'Total': 'الإجمالي',
    'Continue to checkout': 'المتابعة لإتمام الشراء',
    'Demo checkout. No real payment or additional charges.':
        'إتمام شراء تجريبي، دون دفع حقيقي أو رسوم إضافية.',
    'Checkout': 'إتمام الشراء',
    'One last look': 'نظرة أخيرة',
    'All set to check out?': 'هل أنت مستعد لإتمام الشراء؟',
    'Review your picks and finish your demo shopping trip.':
        'راجع اختياراتك وأكمل رحلة التسوّق التجريبية.',
    'Order summary': 'ملخص الطلب',
    'Total items': 'إجمالي القطع',
    'Just a demo. All the convenience.': 'تجربة تجريبية بكل سهولة.',
    'No payment details needed. Completing this order creates a sample receipt and clears your cart.': 'لا تحتاج إلى بيانات دفع. عند إتمام الطلب يُنشأ إيصال تجريبي وتُفرغ العربة.',
    'Complete demo checkout': 'إتمام الشراء التجريبي',
    'This is a simulated purchase. No money will be charged.':
        'هذه عملية شراء تجريبية. لن يُخصم أي مبلغ.',
    'Your receipt': 'إيصالك',
    'You’re good to go!': 'تمت رحلتك بنجاح!',
    'A smarter shop, from first scan to last item.':
        'تسوّق أذكى، من أول رمز إلى آخر منتج.',
    'Smart Cart / Demo receipt': 'SmartCart / إيصال تجريبي',
    'ORDER NUMBER': 'رقم الطلب',
    'SIMULATED · NO PAYMENT TAKEN': 'عملية تجريبية · لم يتم الدفع',
    'Thank you for shopping a little smarter.': 'شكراً لاختيارك التسوّق بذكاء.',
    'Start New Shopping Trip': 'ابدأ رحلة تسوّق جديدة',
    'Keep a screenshot if you need a copy. Your signed-in orders are saved in Order history.':
        'احتفظ بصورة للإيصال عند الحاجة. تُحفظ طلبات الحساب في سجل الطلبات.',
    'local time': 'التوقيت المحلي',
    'Product QR Labels': 'ملصقات رموز المنتجات',
    'Ready for your demo': 'جاهز لعرض مشروعك',
    'Print these labels or save a PDF, then scan them with another device.':
        'اطبع هذه الملصقات أو احفظ ملف PDF ثم امسحها باستخدام جهاز آخر.',
    'Print labels': 'طباعة الملصقات',
    'Save PDF': 'حفظ PDF',
    'Preparing labels…': 'جارٍ تجهيز الملصقات…',
    'Unable to prepare the labels. Please try again.':
        'تعذر تجهيز الملصقات. حاول مجدداً.',
    'Product ID': 'معرّف المنتج',
    'QR payload': 'محتوى الرمز',
    'Scan to add to your cart': 'امسح لإضافته إلى العربة',
    'Make yourself at home': 'أهلاً بك',
    'Shop freely. An account is always optional.':
        'تسوّق بحرية. إنشاء الحساب اختياري دائماً.',
    'Continue as Guest': 'المتابعة كضيف',
    'Create Account': 'إنشاء حساب',
    'Sign In': 'تسجيل الدخول',
    'Sign Out': 'تسجيل الخروج',
    'Forgot Password': 'نسيت كلمة المرور',
    'Account': 'الحساب',
    'Guest': 'ضيف',
    'Guest shopping': 'التسوّق كضيف',
    'Profile': 'الملف الشخصي',
    'Display name (optional)': 'الاسم المعروض (اختياري)',
    'Email address': 'البريد الإلكتروني',
    'Password': 'كلمة المرور',
    'Save profile': 'حفظ الملف الشخصي',
    'Profile updated.': 'تم تحديث الملف الشخصي.',
    'Order history': 'سجل الطلبات',
    'No orders yet': 'لا توجد طلبات بعد',
    'Your completed orders will appear here when you shop while signed in.':
        'ستظهر طلباتك المكتملة هنا عند التسوّق بعد تسجيل الدخول.',
    'Language': 'اللغة',
    'English': 'الإنجليزية',
    'Arabic': 'العربية',
    'About SmartCart': 'عن SmartCart',
    'Privacy notice': 'إشعار الخصوصية',
    'SmartCart is a university graduation prototype for multi-store shopping with QR product links. All payments are simulated. Prices, nutrition and equipment specifications are editable demo data.': 'SmartCart نموذج لمشروع تخرج جامعي للتسوّق في متاجر متعددة باستخدام روابط المنتجات ورموز QR. جميع عمليات الدفع محاكاة، والأسعار والقيم الغذائية ومواصفات المعدات بيانات تجريبية قابلة للتعديل.',
    'Guest carts and language preferences are saved in this browser. Account passwords are handled by Firebase Authentication, never stored by this app. Signed-in order history is currently stored on this device, separately for each account. Camera frames stay on your device. No real payment data is collected.': 'تُحفظ عربة الضيف واللغة في هذا المتصفح. تتولى خدمة Firebase Authentication معالجة كلمات المرور ولا يحفظها التطبيق. يُحفظ سجل الطلبات حالياً على هذا الجهاز بشكل منفصل لكل حساب. تبقى صور الكاميرا على جهازك ولا تُجمع بيانات دفع حقيقية.',
    'Your cart is saved on this device. No account needed.':
        'تُحفظ عربتك على هذا الجهاز. لا حاجة إلى حساب.',
    'Account setup is not complete yet. Continue shopping as a guest.':
        'لم يكتمل إعداد الحسابات بعد. يمكنك مواصلة التسوّق كضيف.',
    'Use at least 8 characters for your password.':
        'استخدم 8 أحرف على الأقل لكلمة المرور.',
    'Please enter a valid email address.': 'يرجى إدخال بريد إلكتروني صالح.',
    'Please enter your password.': 'يرجى إدخال كلمة المرور.',
    'Password is too weak. Use at least 8 characters.':
        'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل.',
    'The email or password is incorrect.':
        'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'This email already has an account. Try signing in.':
        'يوجد حساب بهذا البريد. جرّب تسجيل الدخول.',
    'Too many attempts. Please wait and try again.':
        'محاولات كثيرة. انتظر قليلاً ثم حاول مجدداً.',
    'Check your connection and try again.': 'تحقق من الاتصال وحاول مجدداً.',
    'Email/password sign-in is not enabled for this project yet.':
        'لم يُفعّل تسجيل الدخول بالبريد وكلمة المرور لهذا المشروع بعد.',
    'Account action failed. Please try again.':
        'تعذر إكمال إجراء الحساب. حاول مجدداً.',
    'This account has been disabled.': 'تم تعطيل هذا الحساب.',
    'Working…': 'جارٍ التنفيذ…',
    'Send reset link': 'إرسال رابط إعادة التعيين',
    'Enter your email to receive a password reset link.':
        'أدخل بريدك الإلكتروني لاستلام رابط إعادة تعيين كلمة المرور.',
    'If an account exists for this email, a reset link has been sent.':
        'إذا وُجد حساب بهذا البريد فقد أُرسل رابط إعادة التعيين.',
    'Signed out. Guest shopping is ready.':
        'تم تسجيل الخروج. يمكنك التسوّق كضيف.',
    'Account connection unavailable. Please try again.':
        'الاتصال بالحساب غير متاح. حاول مجدداً.',
    'Preferences could not be saved on this device.':
        'تعذر حفظ التفضيلات على هذا الجهاز.',
    'Order history could not be saved on this device.':
        'تعذر حفظ سجل الطلبات على هذا الجهاز.',
    'Close': 'إغلاق',
    'Back': 'رجوع',
    'Save': 'حفظ',
    'Loading…': 'جارٍ التحميل…',
    'Fresh favourites, thoughtfully picked.': 'منتجات تحبها، اخترناها بعناية.',
    'Everyday essentials': 'احتياجاتك اليومية',
    'Your next great grocery trip starts here.':
        'رحلتك القادمة للتسوّق تبدأ هنا.',
    'Shop the collection': 'تسوّق المجموعة',
    'Map': 'الخريطة',
    'Store map': 'خريطة المتجر',
    'In-store navigation': 'التنقّل داخل المتجر',
    'Demo store layout': 'مخطط المتجر التجريبي',
    'Explore the aisles and preview a route to any product.':
        'استكشف الممرات وشاهد مساراً تجريبياً إلى أي منتج.',
    'Find a product': 'ابحث عن منتج',
    'Choose a product to preview its location': 'اختر منتجاً لمعاينة موقعه',
    'Your destination': 'وجهتك',
    'Find in store': 'اعثر عليه في المتجر',
    'Route preview · not live tracking': 'مسار تجريبي · ليس تتبعاً مباشراً',
    'Play': 'تشغيل',
    'Pause': 'إيقاف مؤقت',
    'Replay': 'إعادة',
    'Zoom in': 'تكبير',
    'Zoom out': 'تصغير',
    'Reset view': 'إعادة ضبط العرض',
    'Directions': 'الاتجاهات',
    'Start at the store entrance': 'ابدأ من مدخل المتجر',
    'Turn left at the cross aisle': 'انعطف يساراً عند الممر الرئيسي',
    'Turn right at the cross aisle': 'انعطف يميناً عند الممر الرئيسي',
    'Checkout area': 'منطقة الدفع',
    'Store entrance': 'مدخل المتجر',
    'Destination': 'الوجهة',
    'Product location is not available in this demo layout.':
        'موقع المنتج غير متاح في هذا المخطط التجريبي.',
    'No walkable route is available for this product.':
        'لا يتوفر مسار سالك لهذا المنتج.',
    'Choose a product to show its location and an accessible route from the entrance.':
        'اختر منتجاً لعرض موقعه ومساراً ميسّراً من المدخل.',
    'This is a demo store layout. Routes are previews only—not live tracking or physical robot navigation.': 'هذا مخطط تجريبي للمتجر. المسارات للمعاينة فقط، وليست تتبعاً مباشراً أو ملاحة فعلية للروبوت.',
    'Two stores. One SmartCart.': 'متجران. SmartCart واحدة.',
    'Choose your SmartCart store': 'اختر متجر SmartCart',
    'Shop groceries or explore equipment and electronics.':
        'تسوّق البقالة أو استكشف المعدات والإلكترونيات.',
    'Supermarket': 'السوبرماركت',
    'Everyday groceries and familiar favourites.':
        'مواد البقالة اليومية ومنتجاتك المفضلة.',
    'Shop supermarket': 'تسوّق السوبرماركت',
    'Equipment & Electronics': 'المعدات والإلكترونيات',
    'Tools, home equipment and useful devices.':
        'أدوات ومعدات منزلية وأجهزة مفيدة.',
    'Explore equipment': 'استكشف المعدات',
    'Switch store': 'تبديل المتجر',
    'Choose a store': 'اختر متجراً',
    'Tools & workshop': 'الأدوات وورشة العمل',
    'Electrical & lighting': 'الكهرباء والإضاءة',
    'Storage & organization': 'التخزين والتنظيم',
    'Safety equipment': 'معدات السلامة',
    'Home & kitchen equipment': 'معدات المنزل والمطبخ',
    'Electronics & devices': 'الإلكترونيات والأجهزة',
    'Accessories & spare parts': 'الملحقات وقطع الغيار',
    'Power tools': 'أدوات كهربائية',
    'Light bulbs': 'مصابيح',
    'Home organizers': 'منظمات منزلية',
    'Audio': 'الصوتيات',
    'Eye protection': 'حماية العين',
    'Chargers': 'الشواحن',
    'Milk': 'الحليب',
    'Juice': 'العصائر',
    'Water': 'المياه',
    'Chocolate bars': 'ألواح الشوكولاتة',
    'Chips': 'رقائق البطاطس',
    'Kitchen appliances': 'أجهزة المطبخ',
    'Tools and useful technology': 'أدوات وتقنيات عملية',
    'Equipment for everyday projects': 'معدات لمشاريعك اليومية',
    'Explore tools, home equipment and electronics.':
        'استكشف الأدوات والمعدات المنزلية والإلكترونيات.',
    'Search equipment': 'ابحث عن المعدات',
    'Brand': 'العلامة التجارية',
    'All brands': 'كل العلامات التجارية',
    'All subcategories': 'كل الفئات الفرعية',
    'Sort by': 'ترتيب حسب',
    'Featured': 'مميزة',
    'Price: low to high': 'السعر: من الأقل إلى الأعلى',
    'Price: high to low': 'السعر: من الأعلى إلى الأقل',
    'Name': 'الاسم',
    'Available only': 'المتوفر فقط',
    'Price range': 'نطاق السعر',
    'Demo availability — verify in store': 'توفر تجريبي — تحقق من المتجر',
    'Unavailable in demo': 'غير متاح في النسخة التجريبية',
    'Specifications': 'المواصفات',
    'Allergy and package information': 'معلومات الحساسية والعبوة',
    'Allergy notice: information is unverified. Always check the package label before consuming.': 'تنبيه الحساسية: المعلومات غير مؤكدة. تحقق دائماً من ملصق العبوة قبل الاستهلاك.',
    'Package information can change. Verify the current label before consuming.':
        'قد تتغير معلومات العبوة. تحقق من الملصق الحالي قبل الاستهلاك.',
    'Expiration date': 'تاريخ انتهاء الصلاحية',
    'Allergens': 'مسببات الحساسية',
    'Possible traces': 'آثار محتملة',
    'Ingredients': 'المكونات',
    'Storage instructions': 'تعليمات التخزين',
    'Not provided — verify on package': 'غير متوفر — تحقق من العبوة',
    'Not provided — verify before use': 'غير متوفر — تحقق قبل الاستخدام',
    'Not provided — verify with seller': 'غير متوفر — تحقق مع البائع',
    'Not provided — verify fitting': 'غير متوفر — تحقق من نوع القاعدة',
    'Not provided — verify device power requirements':
        'غير متوفر — تحقق من متطلبات طاقة الجهاز',
    'Not provided': 'غير متوفر',
    'Model': 'الطراز',
    'SKU': 'رمز المنتج',
    'Warranty': 'الضمان',
    'Compatibility': 'التوافق',
    'Included accessories': 'الملحقات المرفقة',
    'Safety instructions': 'تعليمات السلامة',
    'Dimensions': 'الأبعاد',
    'Power': 'الطاقة',
    'Speed': 'السرعة',
    'Wattage': 'القدرة الكهربائية',
    'Fitting': 'نوع القاعدة',
    'Connectivity': 'الاتصال',
    'Battery life': 'عمر البطارية',
    'Protection rating': 'تصنيف الحماية',
    'Output': 'الخرج',
    'Connector': 'الموصل',
    'Material': 'المادة',
    'Capacity': 'السعة',
    '1 pair': 'زوج واحد',
    '1 piece': 'قطعة واحدة',
    'Tool': 'أداة',
    'Product link': 'رابط المنتج',
    'Related products': 'منتجات ذات صلة',
    'Demo specifications. Verify product ratings, compatibility, safety and warranty with the manufacturer or seller.': 'مواصفات تجريبية. تحقق من تقييمات المنتج والتوافق والسلامة والضمان لدى الشركة المصنعة أو البائع.',
    'Verify current manufacturer documentation before using this product.':
        'تحقق من وثائق الشركة المصنعة الحالية قبل استخدام هذا المنتج.',
    'Demo products and prices. Specifications and warranty information must be verified before purchase.': 'المنتجات والأسعار تجريبية. يجب التحقق من المواصفات والضمان قبل الشراء.',
    'Cordless Drill Driver': 'مثقاب كهربائي متعدد الاستخدامات',
    'A demo cordless drill concept for common home and workshop tasks.':
        'تصميم تجريبي لمثقاب لاسلكي لمهام المنزل وورشة العمل.',
    'LED Bulb': 'مصباح LED',
    'A demo lighting product. Check fitting and electrical ratings before purchase or installation.': 'منتج إضاءة تجريبي. تحقق من نوع القاعدة والتصنيفات الكهربائية قبل الشراء أو التركيب.',
    'Stackable Storage Organizer': 'منظم تخزين متعدد الاستخدامات',
    'A demo storage organizer for everyday home organization.':
        'منظم تخزين تجريبي للمساعدة في ترتيب المنزل.',
    'Wireless Headphones': 'سماعات لاسلكية',
    'A demo wireless audio device listing. Confirm device compatibility and specifications before purchase.': 'قائمة تجريبية لجهاز صوتي لاسلكي. تحقق من التوافق والمواصفات قبل الشراء.',
    'Workshop Safety Glasses': 'نظارات حماية',
    'A demo workshop safety item. Verify the protective rating and fit for your task.':
        'منتج سلامة تجريبي للورشة. تحقق من مستوى الحماية وملاءمته للمهمة.',
    'USB-C Wall Charger': 'شاحن USB-C',
    'Electric Kettle': 'غلاية كهربائية',
    'A demo USB-C charger listing. Confirm its output ratings match your device.':
        'قائمة تجريبية لشاحن USB-C. تحقق من توافق قدرات الخرج مع جهازك.',
    'A demo home appliance listing. Verify electrical ratings, capacity and safety information before use.': 'قائمة تجريبية لجهاز منزلي. تحقق من التصنيفات الكهربائية والسعة ومعلومات السلامة قبل الاستخدام.',
    'Demo specification — verify before use':
        'مواصفة تجريبية — تحقق منها قبل الاستخدام',
    'Verify the manufacturer instructions and electrical rating before use.':
        'تحقق من تعليمات الشركة المصنعة والتصنيف الكهربائي قبل الاستخدام.',
    '1 bulb (demo listing)': 'مصباح واحد (قائمة تجريبية)',
    '1 organizer (demo listing)': 'منظم واحد (قائمة تجريبية)',
    '1 pair (demo listing)': 'زوج واحد (قائمة تجريبية)',
    'USB-C (demo listing)': 'USB-C (قائمة تجريبية)',
    'Use eye protection. Verify the manufacturer instructions before use.':
        'استخدم واقياً للعين. تحقق من تعليمات الشركة المصنعة قبل الاستخدام.',
    'Switch off power before replacing a bulb. Verify its rating and fitting.':
        'افصل الطاقة قبل استبدال المصباح. تحقق من تصنيفه ونوع قاعدته.',
    'Fit and protection suitability not provided':
        'ملاءمة المقاس والحماية غير متوفرة',
    'Do not rely on this demo listing for PPE selection. Verify the product certification and rating.': 'لا تعتمد على هذه القائمة التجريبية لاختيار معدات الوقاية. تحقق من اعتماد المنتج وتصنيفه.',
    'Use only with compatible devices. Verify electrical ratings before use.': 'استخدمه فقط مع الأجهزة المتوافقة. تحقق من التصنيفات الكهربائية قبل الاستخدام.',
  };
}

extension TranslatedContext on BuildContext {
  String tr(String text) => AppStrings.of(this).t(text);
}

class LText extends StatelessWidget {
  const LText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textDirection,
  });
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDirection? textDirection;
  @override
  Widget build(BuildContext context) => Text(
    context.tr(data),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    textDirection: textDirection,
  );
}
