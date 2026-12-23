// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get nearby => 'بالقرب منك';

  @override
  String get yourMoment => 'لحظتك';

  @override
  String get emptyFeed => 'لا توجد منشورات بعد';

  @override
  String get emptyFeedInfo => 'ستظهر هنا السيارات التي يشاركها المجتمع.';

  @override
  String get feedError => 'تعذّر تحميل الخلاصة.';

  @override
  String get enterEmail => 'أدخل بريدك الإلكتروني.';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get shortPassword => 'استخدم 8 أحرف على الأقل.';

  @override
  String get mixedPassword => 'استخدم أحرفًا وأرقامًا في كلمة المرور.';

  @override
  String get invalidUsername =>
      'استخدم من 3 إلى 24 محرفًا: أحرف لاتينية أو أرقام أو نقاط أو شرطات سفلية.';

  @override
  String get browserSignIn => 'أكمل تسجيل الدخول في المتصفح.';

  @override
  String get browserSignup => 'أكمل إنشاء الحساب في المتصفح.';

  @override
  String get emailSent => 'أُرسلت رسالة التأكيد';

  @override
  String activateEmail(String email) {
    return 'افتح الرسالة المرسلة إلى $email واتبع الرابط لتفعيل حساب RareGister.';
  }

  @override
  String get recoverHelp => 'أدخل بريد حسابك لتلقي رابط الاستعادة.';

  @override
  String get recoverySent =>
      'إذا كان الحساب موجودًا فسنرسل رابطًا. تحقق بعد بضع دقائق من البريد الوارد والبريد العشوائي والعروض.';

  @override
  String get resetHelp => 'أدخل كلمة مرور جديدة لإكمال استعادة الحساب.';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور.';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString إعجابًا',
      few: '$countString إعجابات',
      two: 'إعجابان',
      one: 'إعجاب واحد',
      zero: 'لا إعجابات',
    );
    return '$_temp0';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'عرض التعليقات ($countString)';
  }

  @override
  String get hub => 'مركز RareGister';

  @override
  String get hubInfo => 'الأخبار والدليل السريع وحالة التطبيق.';

  @override
  String get eventInfo => 'أنشئ واكتشف تجمعات السيارات.';

  @override
  String get adsBoosts => 'الإعلانات والترويج';

  @override
  String get freeNow => 'مجاني حاليًا.';

  @override
  String get adminInfo => 'حالة التطبيق والاختصارات والإشراف.';

  @override
  String get monthlyInfo => 'السيارات الأكثر إعجابًا هذا الشهر والشهر الماضي.';

  @override
  String get darkOn => 'الوضع الداكن مفعّل.';

  @override
  String get lightOn => 'الوضع الفاتح مفعّل.';

  @override
  String get approxOnly => 'تُحفظ المواقع التقريبية فقط.';

  @override
  String get locationOff => 'الموقع الاختياري معطّل افتراضيًا.';

  @override
  String get alertsOn =>
      'تنبيهات الإعجابات والتعليقات والمتابعين والرسائل مفعّلة.';

  @override
  String get alertsOff => 'التنبيهات معطّلة على هذا الجهاز.';

  @override
  String get deleteAccountInfo =>
      'يتطلب Edge Function أو خادمًا آمنًا. راجع README.';

  @override
  String get classicCar => 'كلاسيكية';

  @override
  String get sportsCar => 'سيارة رياضية';

  @override
  String get supercar => 'سيارة خارقة';

  @override
  String get hypercar => 'هايبركار';

  @override
  String get luxury => 'فاخرة';

  @override
  String get modified => 'معدّلة';

  @override
  String get prototype => 'نموذج أولي';

  @override
  String get other => 'أخرى';

  @override
  String get common => 'شائع';

  @override
  String get uncommon => 'غير شائع';

  @override
  String get rare => 'نادر';

  @override
  String get veryRare => 'نادر جدًا';

  @override
  String get legendary => 'أسطوري';

  @override
  String get newLike => 'إعجاب جديد';

  @override
  String get newComment => 'تعليق جديد';

  @override
  String get newFollower => 'متابع جديد';

  @override
  String get newMessage => 'رسالة جديدة';

  @override
  String likedPost(String actor) {
    return 'أعجب $actor بمنشورك.';
  }

  @override
  String commentedPost(String actor) {
    return 'علّق $actor على منشورك.';
  }

  @override
  String startedFollowing(String actor) {
    return 'بدأ $actor بمتابعتك.';
  }

  @override
  String get make => 'الشركة المصنعة';

  @override
  String get model => 'الطراز';

  @override
  String get category => 'الفئة';

  @override
  String get rarity => 'الندرة';

  @override
  String get description => 'الوصف';

  @override
  String get optionalYear => 'السنة (اختياري)';

  @override
  String get city => 'المدينة';

  @override
  String get optionalCity => 'المدينة (اختياري)';

  @override
  String get state => 'الولاية أو المنطقة';

  @override
  String get bio => 'نبذة شخصية';

  @override
  String get name => 'الاسم';

  @override
  String get message => 'رسالة';

  @override
  String get messages => 'الرسائل';

  @override
  String get followers => 'المتابعون';

  @override
  String get following => 'تتابع';

  @override
  String get badges => 'الشارات';

  @override
  String get posts => 'المنشورات';

  @override
  String get post => 'منشور';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get remove => 'إزالة';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get reply => 'رد';

  @override
  String get report => 'إبلاغ';

  @override
  String get share => 'مشاركة';

  @override
  String get send => 'إرسال';

  @override
  String get camera => 'الكاميرا';

  @override
  String get photo => 'صورة';

  @override
  String get photos => 'الصور';

  @override
  String get video => 'فيديو';

  @override
  String get file => 'ملف';

  @override
  String get sightingDate => 'تاريخ المشاهدة';

  @override
  String get approxLocation => 'الموقع التقريبي';

  @override
  String get recover => 'إعادة تعيين كلمة المرور';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get savePassword => 'حفظ كلمة المرور';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get alreadyAccount => 'لدي حساب بالفعل';

  @override
  String get createProfile => 'أنشئ ملفك الشخصي';

  @override
  String get confirmEmail => 'أكّد بريدك الإلكتروني';

  @override
  String get backLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get editEmail => 'تصحيح البريد الإلكتروني';

  @override
  String get highlights => 'أبرز المشاهدات';

  @override
  String get monthlyHighlights => 'أبرز مشاهدات الشهر';

  @override
  String get ads => 'الإعلانات';

  @override
  String get adminPanel => 'لوحة الإدارة';

  @override
  String get clearCache => 'مسح ذاكرة الصور المؤقتة';

  @override
  String get deviceAlerts => 'إشعارات الجهاز';

  @override
  String get locationPrivacy => 'خصوصية الموقع';

  @override
  String get language => 'اللغة';

  @override
  String get systemLanguage => 'استخدام لغة الجهاز';

  @override
  String get confirm => 'تأكيد';

  @override
  String get saveFailed => 'تعذّر حفظ التفضيل.';

  @override
  String get feed => 'الخلاصة';

  @override
  String get explore => 'استكشاف';

  @override
  String get publish => 'نشر';

  @override
  String get map => 'الخريطة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get saved => 'المنشورات المحفوظة';

  @override
  String get events => 'الفعاليات';

  @override
  String get darkMode => 'المظهر الداكن';

  @override
  String get terms => 'شروط الاستخدام';

  @override
  String get privacy => 'سياسة الخصوصية';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get password => 'كلمة المرور';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get displayName => 'الاسم المعروض';

  @override
  String get forgot => 'نسيت كلمة المرور؟';

  @override
  String get or => 'أو';

  @override
  String get back => 'رجوع';

  @override
  String get continueGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueApple => 'المتابعة باستخدام Apple';

  @override
  String get garage => 'سجّل الدخول إلى مرآب سياراتك النادرة';

  @override
  String get tagline => 'سيارات نادرة ومشاهدات حقيقية';

  @override
  String get intro =>
      'سجّل مشاهداتك واكتشف سيارات نادرة وشارك السيارات التي تستحق أن تبقى في الذاكرة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get readAll => 'تحديد الكل كمقروء';

  @override
  String get noAlerts => 'لا توجد إشعارات بعد.';

  @override
  String get alertError => 'تعذّر تحميل الإشعارات.';
}
