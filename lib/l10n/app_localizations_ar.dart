// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get brand => 'ROIDNET';

  @override
  String get settings => 'الإعدادات';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get privacy => 'خصوصية التطبيق';

  @override
  String get terms => 'الشروط وإخلاء المسؤولية';

  @override
  String get developer => 'من RoidNet';

  @override
  String get fullTerms => 'افتح شروط RoidNet في المتصفح';

  @override
  String get portfolioPrivacy => 'افتح سياسة RoidNet العامة في المتصفح';

  @override
  String get cannotOpen => 'تعذر فتح الرابط.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get done => 'تم';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get delete => 'إزالة';

  @override
  String get ourApps => 'تطبيقاتنا الأخرى';

  @override
  String get contact => 'تواصل معنا';

  @override
  String get whatsappCta => 'راسلنا على واتساب';

  @override
  String version(String v) {
    return 'الإصدار $v';
  }

  @override
  String get welcomeTitle => 'ساعد طفلك على أول كلماته';

  @override
  String welcomeBody(int count) {
    return 'مدرّب لغة وكلام للوالدين. مراحل بحسب العمر، و$count نشاط باللعب لا يحتاج أدوات خاصة، وسجل لكل كلمة جديدة.';
  }

  @override
  String get childNameLabel => 'اسم طفلك';

  @override
  String get childNameHint => 'مثال: آدم';

  @override
  String get birthLabel => 'تاريخ الميلاد';

  @override
  String get birthHint => 'يُستخدم لاختيار المرحلة العمرية';

  @override
  String get bilingualLabel => 'لغتان في البيت';

  @override
  String get bilingualHint => 'يضيف أنشطة ونصائح للغتين';

  @override
  String get startButton => 'ابدأ';

  @override
  String get skipForNow => 'ليس الآن';

  @override
  String homeEyebrow(String name) {
    return 'اليوم مع $name';
  }

  @override
  String get homeTitle => 'ثلاثة أشياء اليوم';

  @override
  String get homeIntro =>
      'اختر واحداً الآن. كل واحد يحتاج دقائق ويتناسب مع ما تفعله أصلاً.';

  @override
  String get planEmpty => 'لا توجد أنشطة لهذه المرحلة بعد.';

  @override
  String get planDone => 'أنجزت الثلاثة اليوم. عد غداً.';

  @override
  String activityMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get goalListening => 'الإنصات';

  @override
  String get goalUnderstanding => 'الفهم';

  @override
  String get goalFirstwords => 'أول الكلمات';

  @override
  String get goalSounds => 'أصوات الكلام';

  @override
  String get goalPhrases => 'الجمل';

  @override
  String get goalConversation => 'الحوار';

  @override
  String get goalBilingual => 'لغتان';

  @override
  String get markDone => 'أنهيت النشاط';

  @override
  String get doneToday => 'أُنجز اليوم';

  @override
  String wordsLogged(String n) {
    return '$n كلمة مسجلة';
  }

  @override
  String get wordOfDay => 'كلمة اليوم';

  @override
  String get addWord => 'أضف كلمة';

  @override
  String get wordHint => 'ماذا قال طفلك؟';

  @override
  String get wordListTitle => 'كلمات طفلك';

  @override
  String get wordEmpty => 'لا كلمات بعد. أضف الأولى عندما تسمعها.';

  @override
  String wordCount(String n, String limit) {
    return '$n من $limit مجاناً';
  }

  @override
  String get suggestedTitle => 'الكلمات التي يتعلمها الأطفال أولاً';

  @override
  String get addSuggested => 'أضف';

  @override
  String get catPeople => 'الناس';

  @override
  String get catFood => 'الطعام والشراب';

  @override
  String get catAnimals => 'الحيوانات';

  @override
  String get catBody => 'الجسم';

  @override
  String get catToys => 'الألعاب';

  @override
  String get catHome => 'البيت';

  @override
  String get catActions => 'كلمات الفعل';

  @override
  String get catDescribing => 'الصفات';

  @override
  String get catOutside => 'الخارج';

  @override
  String get catNumbers => 'الأرقام';

  @override
  String get catColors => 'الألوان';

  @override
  String get milestonesTitle => 'المراحل';

  @override
  String get milestonesIntro =>
      'علّم ما يفعله طفلك بالفعل. كل طفل مختلف، وتأخر مهارة ليس تشخيصاً.';

  @override
  String milestonesProgress(String done, String total) {
    return '$done من $total مُعلَّمة';
  }

  @override
  String get redFlagsCta => 'متى تسأل مختصاً';

  @override
  String get redFlagsTitle => 'تحدث مع مختص إذا';

  @override
  String get redFlagsIntro =>
      'هذه العلامات تستحق مراجعة أخصائي نطق ولغة أو طبيب طفلك. السؤال المبكر لا يضر أبداً.';

  @override
  String get redFlagsFooter =>
      'هذا التطبيق دليل للوالدين لا أداة طبية. التقييم الحقيقي يقوم به مختص مؤهل فقط.';

  @override
  String get activitiesTitle => 'الأنشطة';

  @override
  String get activitiesIntro =>
      'لعب يومي مبني على ما تفعله أصلاً. صفِّ حسب العمر أو حسب المهارة التي تريد تنميتها.';

  @override
  String get filterAge => 'العمر';

  @override
  String get filterGoal => 'الهدف';

  @override
  String get allAges => 'كل الأعمار';

  @override
  String get allGoals => 'الكل';

  @override
  String get activityWhy => 'لماذا يفيد';

  @override
  String get activitySteps => 'كيف تفعله';

  @override
  String get activityTip => 'نصيحة واحدة';

  @override
  String activityDoneLabel(String date) {
    return 'أنجزت هذا في $date';
  }

  @override
  String get lockedTitle => 'المكتبة الكاملة ضمن برو';

  @override
  String lockedBody(String n) {
    return '$n نشاطاً في هذه المرحلة، وأخرى للأعمار الأكبر. افتحها، أو شاهد إعلاناً قصيراً لفتح المكتبة 24 ساعة.';
  }

  @override
  String get unlockPro => 'افتح برو';

  @override
  String get watchAd => 'شاهد إعلاناً لفتح 24 ساعة';

  @override
  String get adLoading => 'جارٍ تحميل الإعلان';

  @override
  String get adFailed => 'الإعلان غير جاهز. حاول بعد دقيقة.';

  @override
  String get rewardedDismissed => 'أُغلق الإعلان قبل انتهائه.';

  @override
  String get rewardedConfirmTitle => 'تشاهد إعلاناً قصيراً؟';

  @override
  String get rewardedConfirmBody =>
      'تُفتح المكتبة الكاملة 24 ساعة على هذا الجهاز.';

  @override
  String get watchNow => 'شاهد';

  @override
  String get proLockedNote =>
      'خطتك تبقى مجانية: ثلاثة أنشطة يومياً وكل المراحل وسجل الكلمات.';

  @override
  String get band0_6 => '0 إلى 6 أشهر';

  @override
  String get band6_12 => '6 إلى 12 شهراً';

  @override
  String get band12_18 => '12 إلى 18 شهراً';

  @override
  String get band18_24 => '18 إلى 24 شهراً';

  @override
  String get band2_3 => 'سنتان إلى 3 سنوات';

  @override
  String get band3_4 => '3 إلى 4 سنوات';

  @override
  String msMonthsBand(int from, int to) {
    return '$from إلى $to شهراً';
  }

  @override
  String get progressStreak => 'يوماً متتالياً';

  @override
  String get progressWords => 'كلمة مسجلة';

  @override
  String get progressActivities => 'نشاطاً منجزاً';

  @override
  String get recentWords => 'أحدث الكلمات';

  @override
  String get childProfile => 'ملف الطفل';

  @override
  String get childName => 'الاسم';

  @override
  String get childAge => 'العمر';

  @override
  String get editChild => 'تعديل';

  @override
  String ageMonths(String n) {
    return '$n شهراً';
  }

  @override
  String ageYears(String y, String m) {
    return '$y سنة و$m شهراً';
  }

  @override
  String get reminderTitle => 'تذكير يومي';

  @override
  String get reminderBody => 'تنبيه قصير لفعل نشاط واحد مع طفلك.';

  @override
  String reminderOn(String time) {
    return 'التذكير مفعّل عند $time';
  }

  @override
  String get reminderOff => 'التذكير متوقف';

  @override
  String get reminderDenied =>
      'الإشعارات مغلقة لهذا التطبيق في إعدادات النظام.';

  @override
  String get proTitle => 'برو';

  @override
  String get proBody => 'المكتبة الكاملة وأنشطة غير محدودة وتقرير أسبوعي.';

  @override
  String get restore => 'استعادة المشتريات';

  @override
  String get restoreDone => 'تمت استعادة المشتريات.';

  @override
  String get restoreNone => 'لا شيء للاستعادة في هذا الحساب.';

  @override
  String get purchaseUnavailable => 'المتجر غير متاح الآن.';

  @override
  String get planWeekly => 'أسبوعي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planYearlyDiscount => 'سنوي للسنة الأولى';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get planLifetimeDiscount => 'مدى الحياة بسعر الإطلاق';

  @override
  String get planPerWeek => 'في الأسبوع';

  @override
  String get planPerMonth => 'في الشهر';

  @override
  String get planPerYear => 'في السنة';

  @override
  String get planOnce => 'مرة واحدة';

  @override
  String benefitLibrary(int count) {
    return 'كل الأنشطة الـ$count ولكل الأعمار';
  }

  @override
  String get benefitWords => 'كلمات بلا حد وتقرير الكلمات';

  @override
  String get benefitAds => 'إزالة كل الإعلانات';

  @override
  String get benefitDevices => 'الاستعادة على أجهزتك الأخرى';

  @override
  String get termsNote =>
      'تتجدد الاشتراكات تلقائياً حتى الإلغاء. يمكنك الإدارة أو الإلغاء من حساب المتجر.';

  @override
  String get homeTab => 'اليوم';

  @override
  String get activitiesTab => 'الأنشطة';

  @override
  String get milestonesTab => 'المراحل';

  @override
  String get wordsTab => 'الكلمات';

  @override
  String get dayTipTitle => 'نصيحة اليوم';

  @override
  String get dayTipBody =>
      'احكِ ما تفعله بجمل قصيرة. طفلك يحتاج سماع الكلمات أثناء حدوث الفعل.';

  @override
  String get addWordCta => 'سجّلها';

  @override
  String get wordSaved => 'تم الحفظ.';

  @override
  String get wordDuplicate => 'هذه الكلمة موجودة بالفعل.';

  @override
  String get emptyWord => 'اكتب الكلمة أولاً.';

  @override
  String get weekReport => 'هذا الأسبوع';

  @override
  String wordsThisWeek(String n) {
    return '$n كلمة جديدة هذا الأسبوع';
  }

  @override
  String streakDays(String n) {
    return '$n يوم متتابع';
  }

  @override
  String get activityOfDay => 'مقترح الآن';

  @override
  String get redFlagsHeader => 'يستحق مراجعة';

  @override
  String get medicalNote => 'ليس استشارة طبية';

  @override
  String get noResults => 'لا شيء يطابق هذا التصفية.';

  @override
  String get searchHint => 'ابحث في الأنشطة';

  @override
  String get settingsTab => 'الإعدادات';

  @override
  String get proActive => 'برو مفعّل';

  @override
  String get wordsAll => 'كل الكلمات';

  @override
  String get progressTitle => 'التقدم';

  @override
  String activitiesDone(String n) {
    return '$n نشاطاً منجزاً';
  }

  @override
  String get firstYearNote =>
      'تاريخ الميلاد يُستخدم فقط لاختيار المرحلة العمرية ويبقى على هذا الجهاز.';

  @override
  String get rateApp => 'قيّم التطبيق';

  @override
  String get adLabel => 'إعلان';

  @override
  String get continueFree => 'تابع بالخطة المجانية';

  @override
  String get discountTitle => 'شيء أخير';

  @override
  String get discountBody =>
      'هذا السعر للسنة الأولى فقط، ويتجدد بالسعر السنوي العادي ما لم تُلغِ الاشتراك.';

  @override
  String get planAutoRenew => 'يتجدد تلقائياً';

  @override
  String get planOneTime => 'دفعة واحدة';

  @override
  String get proBilling =>
      'الدفع يتم عبر حساب المتجر. يمكنك الإلغاء في أي وقت من إعدادات المتجر.';

  @override
  String get proBuy => 'متابعة';

  @override
  String get proError => 'لم تكتمل عملية الشراء. حاول بعد قليل.';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get rewardedFailed => 'لم يكتمل الإعلان ولم يُفتح شيء.';

  @override
  String get unitTasks => 'نشاطاً';

  @override
  String get unitMinutes => 'دقيقة';

  @override
  String get unitRooms => 'كلمة';

  @override
  String get privacyBody =>
      'كل شيء في هذا التطبيق يبقى على هاتفك. اسم الطفل وتاريخ ميلاده والأنشطة التي تُعلّمها والمراحل والكلمات المسجلة تُخزَّن في مساحة التطبيق على هذا الجهاز. لا يوجد نظام حسابات ولا نستلم هذه البيانات.\n\nيعرض التطبيق إعلانات عبر Google AdMob، وقد تستخدم AdMob معرّفاً للجهاز لاختيار الإعلان وقياسه وفق سياسة خصوصية Google. شراء برو يزيل كل الإعلانات. التطبيق لا يطلب موقعك ولا جهات اتصالك ولا الكاميرا ولا الميكروفون.\n\nإذا راسلتنا نرى رسالتك فقط. حذف التطبيق يحذف كل ما خزّنه على الجهاز.';

  @override
  String get termsBody =>
      'هذا التطبيق دليل للوالدين ومقدمي الرعاية، وليس جهازاً طبياً ولا يشخّص أي حالة. المراحل إرشاد عام: الأطفال يتطورون بسرعات مختلفة، والتقييم الحقيقي يقوم به مختص مؤهل فقط.\n\nالأنشطة اقتراحات للعب اليومي، وتبقى مسؤولاً عن مراقبة طفلك وعن سلامة الأشياء المستخدمة وعن اختيار ما يناسب طفلك.\n\nيُباع برو عبر Google Play أو App Store. الاشتراكات تتجدد تلقائياً حتى الإلغاء، ويمكنك الإلغاء من حساب المتجر. الأسعار تظهر في المتجر قبل الدفع. لا شيء في هذا التطبيق وعد بنتيجة معينة.';

  @override
  String get watchAdUnlock => 'افتح المكتبة 24 ساعة';

  @override
  String get nextStep => 'الخطوة التالية';
}
