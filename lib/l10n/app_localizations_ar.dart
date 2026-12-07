// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'MyCar';

  @override
  String get otherLanguageName => 'English';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMaintenance => 'الصيانة';

  @override
  String get navServices => 'الخدمات';

  @override
  String get navMore => 'المزيد';

  @override
  String get tabRepairs => 'الإصلاحات';

  @override
  String get tabShops => 'الورش';

  @override
  String get statusNotYetDue => 'لم يحن بعد';

  @override
  String get statusApproaching => 'اقترب الموعد';

  @override
  String get statusDue => 'مستحق';

  @override
  String get statusNoParts => 'لا توجد قطع';

  @override
  String get categoryOilFilter => 'الزيت والفلتر';

  @override
  String get categoryTyres => 'الإطارات';

  @override
  String get categoryBrakes => 'نظام الفرامل';

  @override
  String get categoryMotorService => 'صيانة المحرك';

  @override
  String get categorySuspension => 'نظام التعليق';

  @override
  String get categoryElectricalAc => 'الكهرباء والتكييف';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get emptyCarTitle => 'أضف سيارتك الأولى';

  @override
  String get emptyCarMessage => 'أدخل اسمها وقراءة العداد الحالية.';

  @override
  String get addCar => 'إضافة سيارة';

  @override
  String get emptyPartsTitle => 'لا توجد قطع بعد';

  @override
  String get emptyPartsMessage => 'أضف القطع التي تتابعها في كل فئة.';

  @override
  String get addPart => 'إضافة قطعة';

  @override
  String get emptyRepairsTitle => 'لا توجد إصلاحات بعد';

  @override
  String get emptyRepairsMessage =>
      'سجّل إصلاحًا لتعرف ما تنفقه على هذه السيارة.';

  @override
  String get addRepair => 'إضافة إصلاح';

  @override
  String get emptyShopsTitle => 'لا توجد ورش بعد';

  @override
  String get emptyShopsMessage =>
      'احفظ الورش التي تتعامل معها مع رابط الخريطة.';

  @override
  String get addShop => 'إضافة ورشة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get galleryTitle => 'معرض العناصر';

  @override
  String get galleryStatusChips => 'شارات الحالة';

  @override
  String get galleryCategoryIcons => 'أيقونات الفئات';

  @override
  String get galleryEmptyState => 'الحالة الفارغة';

  @override
  String get errorFieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get errorEmailInvalid => 'أدخل عنوان بريد إلكتروني صحيحًا.';

  @override
  String errorPasswordShort(int count) {
    return 'استخدم $count أحرف على الأقل.';
  }

  @override
  String get errorPasswordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get authErrorInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get authErrorWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrorEmailInUse => 'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get authErrorWeakPassword => 'كلمة المرور ضعيفة جدًا. جرّب كلمة أطول.';

  @override
  String get authErrorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقق منه وحاول مرة أخرى.';

  @override
  String get authErrorTooManyRequests =>
      'محاولات كثيرة جدًا. انتظر بضع دقائق ثم حاول مرة أخرى.';

  @override
  String get authErrorRequiresRecentLogin =>
      'لحمايتك، سجّل الدخول مرة أخرى ثم أعد المحاولة.';

  @override
  String get authErrorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get brandName => 'عدّاد';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لمتابعة صيانة سيارتك.';

  @override
  String get fieldName => 'اسم المستخدم';

  @override
  String get fieldEmail => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get fieldPassword => 'كلمة المرور';

  @override
  String get fieldConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String passwordHelper(int count) {
    return '$count أحرف على الأقل.';
  }

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get forgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get noAccountPrompt => 'جديد على عدّاد؟';

  @override
  String get createAccountLink => 'إنشاء حساب';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get signUpSubtitle => 'ثم أضف سيارتك الأولى.';

  @override
  String get signUpButton => 'إنشاء حساب';

  @override
  String get haveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get loginLink => 'تسجيل الدخول';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordMessage =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لتعيين كلمة مرور جديدة.';

  @override
  String get sendResetLinkButton => 'إرسال رابط إعادة التعيين';

  @override
  String get resetLinkSent => 'تم إرسال الرابط. تحقق من بريدك.';

  @override
  String get resetSpamHint =>
      'لم يصلك البريد؟ تحقق من مجلد الرسائل غير المرغوب فيها.';

  @override
  String resendLinkIn(String time) {
    return 'إعادة الإرسال بعد $time';
  }

  @override
  String get resendLink => 'إعادة إرسال الرابط';
}
