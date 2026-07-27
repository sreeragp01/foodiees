import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const delegate = _Delegate();
  static const List<LocalizationsDelegate<dynamic>>
  localizationsDelegates = [
    _Delegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('ar'),
  ];
  bool get isRtl => locale.languageCode == 'ar';

  static const _en = {
    'appName': 'Foody', 'tagline': 'Order food, fast & fresh!',
    'home': 'Home', 'search': 'Search', 'orders': 'Orders',
    'cart': 'Cart', 'profile': 'Profile',
    'searchHint': 'Search food, restaurants...',
    'categories': 'Categories', 'popular': 'Popular Near You',
    'nearYou': 'Fresh Picks', 'seeAll': 'See all',
    'addToCart': 'Add to Cart', 'orderNow': 'Order Now',
    'description': 'Description', 'ingredients': 'Ingredients',
    'prepTime': 'Prep Time', 'reviews': 'reviews',
    'rating': 'Rating', 'free': 'FREE',
    'myCart': 'My Cart', 'clearCart': 'Clear cart',
    'emptyCart': 'Your cart is empty',
    'emptyCartSub': 'Add delicious food to get started!',
    'startOrdering': 'Start Ordering',
    'subtotal': 'Subtotal', 'deliveryFee': 'Delivery Fee',
    'platformFee': 'Platform Fee', 'discount': 'Discount',
    'total': 'Total', 'promoCode': 'Promo Code',
    'enterPromo': 'Enter promo code',
    'apply': 'Apply', 'proceedToCheckout': 'Proceed to Checkout',
    'checkout': 'Checkout', 'deliveryAddress': 'Delivery Address',
    'paymentMethod': 'Payment Method', 'reviewOrder': 'Review Order',
    'placeOrder': 'Place Order 🎉', 'back': 'Back',
    'orderPlaced': 'Order Placed! 🎉',
    'orderPlacedSub': 'Your food is being prepared!',
    'trackOrder': 'Track Order', 'continueShopping': 'Order More Food',
    'myOrders': 'My Orders', 'noOrders': 'No orders yet',
    'noOrdersSub': 'Your order history will appear here',
    'wishlist': 'Favourites',
    'emptyWishlist': 'No favourites yet',
    'emptyWishlistSub': 'Tap ♡ on any food to save it here',
    'myProfile': 'My Profile', 'editProfile': 'Edit Profile',
    'settings': 'Settings', 'language': 'Language',
    'darkMode': 'Dark Mode', 'appearance': 'Appearance',
    'notifications': 'Notifications', 'helpSupport': 'Help & Support',
    'logout': 'Log Out', 'logoutConfirm': 'Are you sure you want to log out?',
    'cancel': 'Cancel', 'confirm': 'Confirm',
    'login': 'Sign In', 'welcomeBack': 'Welcome back! 👋',
    'loginSub': 'Sign in to order your favourite food',
    'register': 'Create Account', 'joinFoody': 'Join Foody',
    'registerSub': 'Create your account to get started',
    'email': 'Email', 'emailHint': 'you@example.com',
    'password': 'Password', 'passwordHint': 'Min 6 characters',
    'name': 'Full Name', 'nameHint': 'Your name',
    'forgotPassword': 'Forgot Password?',
    'dontHaveAccount': "Don't have an account?",
    'alreadyHaveAccount': 'Already have an account?',
    'signUp': 'Sign Up', 'signIn': 'Sign In',
    'saveChanges': 'Save Changes',
    'upi': 'UPI', 'card': 'Card', 'cod': 'Cash on Delivery',
    'walletPay': 'Wallet',
    'mins': 'mins', 'km': 'km away',
    'veg': 'Veg', 'nonVeg': 'Non-Veg',
    'specialInstructions': 'Special Instructions',
    'addInstructions': 'Add cooking instructions...',
    'quantity': 'Quantity', 'size': 'Size',
    'noResults': 'No food found',
    'noResultsSub': 'Try searching for something else',
    'recentSearches': 'Recent Searches',
    'trendingNow': 'Trending Now',
    'address': 'Address', 'addAddress': 'Add Address',
    'fullAddress': 'Full Address',
    'addressHint': 'House no, Street, Area...',
    'version': 'Version',
    'clearCache': 'Clear Cache',
    'privacyPolicy': 'Privacy Policy',
    'aboutApp': 'About Foody',
    'onboard1Title': 'Order in Seconds',
    'onboard1Sub': 'Browse hundreds of restaurants and order your favourite food with just a few taps.',
    'onboard2Title': 'Fast Delivery',
    'onboard2Sub': 'Get hot, fresh food delivered to your door in 30 minutes or less. Guaranteed.',
    'onboard3Title': 'Track in Real-time',
    'onboard3Sub': 'Watch your order being prepared and delivered live on the map. No surprises!',
    'getStarted': 'Get Started', 'next': 'Next', 'skip': 'Skip',
  };

  static const _hi = {
    'appName': 'फूडी', 'tagline': 'खाना ऑर्डर करें, तेज़ और ताज़ा!',
    'home': 'होम', 'search': 'खोजें', 'orders': 'ऑर्डर',
    'cart': 'कार्ट', 'profile': 'प्रोफ़ाइल',
    'searchHint': 'खाना, रेस्तरां खोजें...',
    'categories': 'श्रेणियां', 'popular': 'आपके पास लोकप्रिय',
    'nearYou': 'ताज़े चुनाव', 'seeAll': 'सभी देखें',
    'addToCart': 'कार्ट में जोड़ें', 'orderNow': 'अभी ऑर्डर करें',
    'description': 'विवरण', 'ingredients': 'सामग्री',
    'prepTime': 'तैयारी का समय', 'reviews': 'समीक्षाएं',
    'rating': 'रेटिंग', 'free': 'मुफ्त',
    'myCart': 'मेरी कार्ट', 'clearCart': 'कार्ट खाली करें',
    'emptyCart': 'आपकी कार्ट खाली है',
    'emptyCartSub': 'स्वादिष्ट खाना जोड़ें!',
    'startOrdering': 'ऑर्डर शुरू करें',
    'subtotal': 'उप-योग', 'deliveryFee': 'डिलीवरी शुल्क',
    'platformFee': 'प्लेटफॉर्म शुल्क', 'discount': 'छूट',
    'total': 'कुल', 'promoCode': 'प्रोमो कोड',
    'enterPromo': 'प्रोमो कोड दर्ज करें',
    'apply': 'लागू करें', 'proceedToCheckout': 'चेकआउट करें',
    'checkout': 'चेकआउट', 'deliveryAddress': 'डिलीवरी पता',
    'paymentMethod': 'भुगतान विधि', 'reviewOrder': 'ऑर्डर समीक्षा',
    'placeOrder': 'ऑर्डर दें 🎉', 'back': 'वापस',
    'orderPlaced': 'ऑर्डर हो गया! 🎉',
    'orderPlacedSub': 'आपका खाना तैयार किया जा रहा है!',
    'trackOrder': 'ऑर्डर ट्रैक करें', 'continueShopping': 'और खाना ऑर्डर करें',
    'myOrders': 'मेरे ऑर्डर', 'noOrders': 'अभी कोई ऑर्डर नहीं',
    'noOrdersSub': 'आपका ऑर्डर इतिहास यहाँ दिखेगा',
    'wishlist': 'पसंदीदा',
    'emptyWishlist': 'अभी कोई पसंदीदा नहीं',
    'emptyWishlistSub': 'किसी खाने पर ♡ दबाएं',
    'myProfile': 'मेरी प्रोफ़ाइल', 'editProfile': 'प्रोफ़ाइल संपादित करें',
    'settings': 'सेटिंग्स', 'language': 'भाषा',
    'darkMode': 'डार्क मोड', 'appearance': 'दिखावट',
    'notifications': 'सूचनाएं', 'helpSupport': 'सहायता',
    'logout': 'लॉग आउट', 'logoutConfirm': 'क्या आप लॉग आउट करना चाहते हैं?',
    'cancel': 'रद्द करें', 'confirm': 'पुष्टि करें',
    'login': 'साइन इन', 'welcomeBack': 'वापसी पर स्वागत! 👋',
    'loginSub': 'अपना पसंदीदा खाना ऑर्डर करने के लिए साइन इन करें',
    'register': 'खाता बनाएं', 'joinFoody': 'फूडी से जुड़ें',
    'registerSub': 'शुरुआत के लिए अपना खाता बनाएं',
    'email': 'ईमेल', 'emailHint': 'aap@example.com',
    'password': 'पासवर्ड', 'passwordHint': 'न्यूनतम 6 अक्षर',
    'name': 'पूरा नाम', 'nameHint': 'आपका नाम',
    'forgotPassword': 'पासवर्ड भूल गए?',
    'dontHaveAccount': 'खाता नहीं है?',
    'alreadyHaveAccount': 'पहले से खाता है?',
    'signUp': 'साइन अप', 'signIn': 'साइन इन',
    'saveChanges': 'बदलाव सहेजें',
    'upi': 'UPI', 'card': 'कार्ड', 'cod': 'कैश ऑन डिलीवरी',
    'walletPay': 'वॉलेट',
    'mins': 'मिनट', 'km': 'किमी दूर',
    'veg': 'शाकाहारी', 'nonVeg': 'मांसाहारी',
    'specialInstructions': 'विशेष निर्देश',
    'addInstructions': 'पकाने के निर्देश जोड़ें...',
    'quantity': 'मात्रा', 'size': 'साइज़',
    'noResults': 'कोई खाना नहीं मिला',
    'noResultsSub': 'कुछ और खोजें',
    'recentSearches': 'हाल की खोजें',
    'trendingNow': 'अभी ट्रेंडिंग',
    'address': 'पता', 'addAddress': 'पता जोड़ें',
    'fullAddress': 'पूरा पता',
    'addressHint': 'मकान नं., गली, क्षेत्र...',
    'version': 'संस्करण', 'clearCache': 'कैश साफ़ करें',
    'privacyPolicy': 'गोपनीयता नीति', 'aboutApp': 'फूडी के बारे में',
    'onboard1Title': 'सेकंडों में ऑर्डर करें',
    'onboard1Sub': 'सैकड़ों रेस्तरां ब्राउज़ करें और कुछ ही टैप में अपना पसंदीदा खाना ऑर्डर करें।',
    'onboard2Title': 'तेज़ डिलीवरी',
    'onboard2Sub': '30 मिनट या उससे कम समय में गर्म, ताज़ा खाना आपके दरवाजे तक।',
    'onboard3Title': 'रीयल-टाइम में ट्रैक करें',
    'onboard3Sub': 'अपने ऑर्डर को लाइव मैप पर देखें। कोई आश्चर्य नहीं!',
    'getStarted': 'शुरू करें', 'next': 'आगे', 'skip': 'छोड़ें',
  };

  static const _ar = {
    'appName': 'فودي', 'tagline': 'اطلب طعامك بسرعة وطازجاً!',
    'home': 'الرئيسية', 'search': 'بحث', 'orders': 'الطلبات',
    'cart': 'السلة', 'profile': 'الملف الشخصي',
    'searchHint': 'ابحث عن طعام، مطاعم...',
    'categories': 'الفئات', 'popular': 'الأكثر شعبية قربك',
    'nearYou': 'اختيارات طازجة', 'seeAll': 'عرض الكل',
    'addToCart': 'أضف للسلة', 'orderNow': 'اطلب الآن',
    'description': 'الوصف', 'ingredients': 'المكونات',
    'prepTime': 'وقت التحضير', 'reviews': 'تقييمات',
    'rating': 'التقييم', 'free': 'مجاني',
    'myCart': 'سلتي', 'clearCart': 'إفراغ السلة',
    'emptyCart': 'سلتك فارغة',
    'emptyCartSub': 'أضف طعاماً لذيذاً للبدء!',
    'startOrdering': 'ابدأ الطلب',
    'subtotal': 'المجموع الفرعي', 'deliveryFee': 'رسوم التوصيل',
    'platformFee': 'رسوم المنصة', 'discount': 'الخصم',
    'total': 'الإجمالي', 'promoCode': 'كود الخصم',
    'enterPromo': 'أدخل كود الخصم',
    'apply': 'تطبيق', 'proceedToCheckout': 'إتمام الشراء',
    'checkout': 'الدفع', 'deliveryAddress': 'عنوان التسليم',
    'paymentMethod': 'طريقة الدفع', 'reviewOrder': 'مراجعة الطلب',
    'placeOrder': 'تأكيد الطلب 🎉', 'back': 'رجوع',
    'orderPlaced': 'تم الطلب! 🎉',
    'orderPlacedSub': 'يتم الآن تحضير طعامك!',
    'trackOrder': 'تتبع الطلب', 'continueShopping': 'اطلب المزيد',
    'myOrders': 'طلباتي', 'noOrders': 'لا توجد طلبات بعد',
    'noOrdersSub': 'سيظهر سجل طلباتك هنا',
    'wishlist': 'المفضلة',
    'emptyWishlist': 'لا يوجد مفضلة بعد',
    'emptyWishlistSub': 'اضغط ♡ على أي طعام لحفظه',
    'myProfile': 'ملفي الشخصي', 'editProfile': 'تعديل الملف',
    'settings': 'الإعدادات', 'language': 'اللغة',
    'darkMode': 'الوضع الليلي', 'appearance': 'المظهر',
    'notifications': 'الإشعارات', 'helpSupport': 'المساعدة',
    'logout': 'تسجيل الخروج', 'logoutConfirm': 'هل تريد تسجيل الخروج؟',
    'cancel': 'إلغاء', 'confirm': 'تأكيد',
    'login': 'تسجيل الدخول', 'welcomeBack': 'مرحباً بعودتك! 👋',
    'loginSub': 'سجّل دخولك لطلب طعامك المفضل',
    'register': 'إنشاء حساب', 'joinFoody': 'انضم إلى فودي',
    'registerSub': 'أنشئ حسابك للبدء',
    'email': 'البريد الإلكتروني', 'emailHint': 'you@example.com',
    'password': 'كلمة المرور', 'passwordHint': '٦ أحرف على الأقل',
    'name': 'الاسم الكامل', 'nameHint': 'اسمك',
    'forgotPassword': 'نسيت كلمة المرور؟',
    'dontHaveAccount': 'ليس لديك حساب؟',
    'alreadyHaveAccount': 'لديك حساب بالفعل؟',
    'signUp': 'إنشاء حساب', 'signIn': 'تسجيل الدخول',
    'saveChanges': 'حفظ التغييرات',
    'upi': 'UPI', 'card': 'بطاقة', 'cod': 'الدفع عند الاستلام',
    'walletPay': 'المحفظة',
    'mins': 'دقيقة', 'km': 'كم',
    'veg': 'نباتي', 'nonVeg': 'غير نباتي',
    'specialInstructions': 'تعليمات خاصة',
    'addInstructions': 'أضف تعليمات الطهي...',
    'quantity': 'الكمية', 'size': 'الحجم',
    'noResults': 'لا يوجد طعام',
    'noResultsSub': 'جرب البحث عن شيء آخر',
    'recentSearches': 'عمليات البحث الأخيرة',
    'trendingNow': 'الأكثر رواجاً',
    'address': 'العنوان', 'addAddress': 'إضافة عنوان',
    'fullAddress': 'العنوان الكامل',
    'addressHint': 'رقم المنزل، الشارع، المنطقة...',
    'version': 'الإصدار', 'clearCache': 'مسح التخزين المؤقت',
    'privacyPolicy': 'سياسة الخصوصية', 'aboutApp': 'حول فودي',
    'onboard1Title': 'اطلب في ثوانٍ',
    'onboard1Sub': 'تصفح مئات المطاعم واطلب طعامك المفضل بنقرات قليلة.',
    'onboard2Title': 'توصيل سريع',
    'onboard2Sub': 'احصل على طعامك ساخناً وطازجاً في 30 دقيقة أو أقل.',
    'onboard3Title': 'تتبع لحظي',
    'onboard3Sub': 'شاهد طلبك وهو يُحضَّر ويُوصَّل على الخريطة مباشرة.',
    'getStarted': 'ابدأ الآن', 'next': 'التالي', 'skip': 'تخطي',
  };

  String get(String key) {
    final lang = locale.languageCode;
    if (lang == 'hi') return _hi[key] ?? _en[key] ?? key;
    if (lang == 'ar') return _ar[key] ?? _en[key] ?? key;
    return _en[key] ?? key;
  }

  String get appName            => get('appName');
  String get tagline            => get('tagline');
  String get home               => get('home');
  String get search             => get('search');
  String get orders             => get('orders');
  String get cart               => get('cart');
  String get profile            => get('profile');
  String get searchHint         => get('searchHint');
  String get categories         => get('categories');
  String get popular            => get('popular');
  String get nearYou            => get('nearYou');
  String get seeAll             => get('seeAll');
  String get addToCart          => get('addToCart');
  String get orderNow           => get('orderNow');
  String get description        => get('description');
  String get ingredients        => get('ingredients');
  String get prepTime           => get('prepTime');
  String get reviews            => get('reviews');
  String get rating             => get('rating');
  String get free               => get('free');
  String get myCart             => get('myCart');
  String get clearCart          => get('clearCart');
  String get emptyCart          => get('emptyCart');
  String get emptyCartSub       => get('emptyCartSub');
  String get startOrdering      => get('startOrdering');
  String get subtotal           => get('subtotal');
  String get deliveryFee        => get('deliveryFee');
  String get platformFee        => get('platformFee');
  String get discount           => get('discount');
  String get total              => get('total');
  String get promoCode          => get('promoCode');
  String get enterPromo         => get('enterPromo');
  String get apply              => get('apply');
  String get proceedToCheckout  => get('proceedToCheckout');
  String get checkout           => get('checkout');
  String get deliveryAddress    => get('deliveryAddress');
  String get paymentMethod      => get('paymentMethod');
  String get reviewOrder        => get('reviewOrder');
  String get placeOrder         => get('placeOrder');
  String get back               => get('back');
  String get orderPlaced        => get('orderPlaced');
  String get orderPlacedSub     => get('orderPlacedSub');
  String get trackOrder         => get('trackOrder');
  String get continueShopping   => get('continueShopping');
  String get myOrders           => get('myOrders');
  String get noOrders           => get('noOrders');
  String get noOrdersSub        => get('noOrdersSub');
  String get wishlist           => get('wishlist');
  String get emptyWishlist      => get('emptyWishlist');
  String get emptyWishlistSub   => get('emptyWishlistSub');
  String get myProfile          => get('myProfile');
  String get editProfile        => get('editProfile');
  String get settings           => get('settings');
  String get language           => get('language');
  String get darkMode           => get('darkMode');
  String get appearance         => get('appearance');
  String get notifications      => get('notifications');
  String get helpSupport        => get('helpSupport');
  String get logout             => get('logout');
  String get logoutConfirm      => get('logoutConfirm');
  String get cancel             => get('cancel');
  String get confirm            => get('confirm');
  String get login              => get('login');
  String get welcomeBack        => get('welcomeBack');
  String get loginSub           => get('loginSub');
  String get register           => get('register');
  String get joinFoody          => get('joinFoody');
  String get registerSub        => get('registerSub');
  String get email              => get('email');
  String get emailHint          => get('emailHint');
  String get password           => get('password');
  String get passwordHint       => get('passwordHint');
  String get name               => get('name');
  String get nameHint           => get('nameHint');
  String get forgotPassword     => get('forgotPassword');
  String get dontHaveAccount    => get('dontHaveAccount');
  String get alreadyHaveAccount => get('alreadyHaveAccount');
  String get signUp             => get('signUp');
  String get signIn             => get('signIn');
  String get saveChanges        => get('saveChanges');
  String get mins               => get('mins');
  String get noResults          => get('noResults');
  String get noResultsSub       => get('noResultsSub');
  String get recentSearches     => get('recentSearches');
  String get trendingNow        => get('trendingNow');
  String get address            => get('address');
  String get addAddress         => get('addAddress');
  String get fullAddress        => get('fullAddress');
  String get addressHint        => get('addressHint');
  String get version            => get('version');
  String get privacyPolicy      => get('privacyPolicy');
  String get aboutApp           => get('aboutApp');
  String get onboard1Title      => get('onboard1Title');
  String get onboard1Sub        => get('onboard1Sub');
  String get onboard2Title      => get('onboard2Title');
  String get onboard2Sub        => get('onboard2Sub');
  String get onboard3Title      => get('onboard3Title');
  String get onboard3Sub        => get('onboard3Sub');
  String get getStarted         => get('getStarted');
  String get next               => get('next');
  String get skip               => get('skip');
  String get veg                => get('veg');
  String get nonVeg             => get('nonVeg');
  String get specialInstructions=> get('specialInstructions');
  String get addInstructions    => get('addInstructions');
}

class _Delegate extends LocalizationsDelegate<AppLocalizations> {
  const _Delegate();
  @override bool isSupported(Locale l) => ['en','hi','ar'].contains(l.languageCode);
  @override Future<AppLocalizations> load(Locale l) => SynchronousFuture(AppLocalizations(l));
  @override bool shouldReload(_Delegate o) => false;
}
