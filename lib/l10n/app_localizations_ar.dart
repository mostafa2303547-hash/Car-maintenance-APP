// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get verifyEmailTitle => 'أكّد بريدك الإلكتروني';

  @override
  String verifyEmailMessage(String email) {
    return 'أرسلنا رابطًا إلى $email. افتحه، ثم ارجع واضغط تم التأكيد.';
  }

  @override
  String get verifyEmailSpamHint =>
      'لم تجده؟ تحقّق من مجلد الرسائل غير المرغوب فيها.';

  @override
  String get verifyEmailDone => 'تم التأكيد';

  @override
  String get verifyEmailNotYet =>
      'لم يتم تأكيد بريدك بعد. افتح الرابط في الرسالة أولًا.';

  @override
  String get verifyEmailSent => 'تم إرسال الرسالة مرة أخرى.';

  @override
  String get resendEmail => 'إعادة إرسال الرسالة';

  @override
  String resendEmailIn(String time) {
    return 'إعادة الإرسال بعد $time';
  }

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
  String passwordHelper(int min, int max) {
    return 'من $min إلى $max حرفًا إنجليزيًا: حرف كبير وصغير ورقم ورمز مثل !@#\$%.';
  }

  @override
  String errorPasswordLong(int count) {
    return 'استخدم $count حرفًا على الأكثر.';
  }

  @override
  String get errorPasswordCharacters =>
      'استخدم حروفًا إنجليزية وأرقامًا ورموزًا ومسافات فقط.';

  @override
  String get errorPasswordMix =>
      'استخدم حرفًا كبيرًا وحرفًا صغيرًا ورقمًا ورمزًا واحدًا على الأقل.';

  @override
  String get errorPasswordCommon =>
      'كلمة المرور هذه شائعة جدًا. اختر كلمة أخرى.';

  @override
  String get errorPasswordRepeated => 'لا تكرر حرفًا واحدًا فقط.';

  @override
  String get errorPasswordSequence =>
      'لا تستخدم تسلسلًا بسيطًا مثل abcdefgh أو 12345678.';

  @override
  String get errorPasswordHasEmail =>
      'لا تضع اسم بريدك الإلكتروني في كلمة المرور.';

  @override
  String get passwordStrengthLabel => 'قوة كلمة المرور';

  @override
  String get passwordStrengthWeak => 'ضعيفة';

  @override
  String get passwordStrengthFair => 'مقبولة';

  @override
  String get passwordStrengthGood => 'جيدة';

  @override
  String get passwordStrengthStrong => 'قوية';

  @override
  String get passwordMixTip => 'يجب أن تحتوي على:';

  @override
  String get passwordMixUppercase => 'حرف كبير A-Z';

  @override
  String get passwordMixLowercase => 'حرف صغير a-z';

  @override
  String get passwordMixNumber => 'رقم 0-9';

  @override
  String get passwordMixSymbol => 'رمز !@#';

  @override
  String passwordLongerTip(int count) {
    return 'نصيحة: $count حرفًا أو أكثر تجعلها أقوى.';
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

  @override
  String get carFormAddTitle => 'إضافة سيارة';

  @override
  String get carFormEditTitle => 'تعديل السيارة';

  @override
  String get carFormIntro => 'يستخدم عدّاد هذه البيانات ليخبرك بموعد كل قطعة.';

  @override
  String get fieldCarName => 'اسم السيارة وطرازها';

  @override
  String get fieldOdometer => 'قراءة العداد الحالية (كم)';

  @override
  String get fieldWeeklyKm => 'متوسط الكيلومترات في الأسبوع (اختياري)';

  @override
  String get weeklyKmHelper =>
      'اتركه فارغًا إن لم تكن تعرفه. التنبيهات تعمل بالكيلومترات، ومعه تظهر أيضًا بتاريخ.';

  @override
  String get odometerReadOnlyHelper => 'يتغير فقط عند حفظ قراءة جديدة.';

  @override
  String get saveCarButton => 'حفظ السيارة';

  @override
  String get saveTooltip => 'حفظ';

  @override
  String get carSaved => 'تم حفظ السيارة';

  @override
  String get errorWholeKm => 'أدخل عددًا صحيحًا من الكيلومترات.';

  @override
  String get errorOdometerRange => 'أدخل من 0 إلى 999,999 كم.';

  @override
  String get errorWeeklyKmRange => 'أدخل من 0 إلى 5,000 كم.';

  @override
  String get myCarsTitle => 'سياراتي';

  @override
  String kmValue(String km) {
    return '$km كم';
  }

  @override
  String get editCarTooltip => 'تعديل السيارة';

  @override
  String get deleteCarTooltip => 'حذف السيارة';

  @override
  String deleteCarTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteCarMessage =>
      'ستُحذف قطعها وقراءاتها وإصلاحاتها أيضًا. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteButton => 'حذف';

  @override
  String get carDeleted => 'تم حذف السيارة';

  @override
  String get carDeleteFailed => 'تعذّر حذف السيارة. حاول مرة أخرى.';

  @override
  String get switchCarTooltip => 'تبديل السيارة';

  @override
  String get manageCars => 'تعديل السيارات';

  @override
  String get selectedCar => 'محددة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get profileSubtitle => 'اسمك وبريدك الإلكتروني';

  @override
  String get editNameTitle => 'اسمك';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سيارة',
      many: '$count سيارة',
      few: '$count سيارات',
      two: 'سيارتان',
      one: 'سيارة واحدة',
      zero: 'لا توجد سيارات',
    );
    return '$_temp0';
  }

  @override
  String get weeklyKmTitle => 'الكيلومترات في الأسبوع';

  @override
  String get notSet => 'غير محدد';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameAr => 'العربية';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsSubtitle => 'تذكيرات قبل موعد القطع';

  @override
  String get notificationsBlocked => 'متوقفة في إعدادات الهاتف';

  @override
  String get notificationsBlockedTitle => 'الإشعارات متوقفة';

  @override
  String get notificationsBlockedMessage =>
      'اسمح بإشعارات عدّاد من إعدادات الهاتف لتصلك التذكيرات.';

  @override
  String get openSettingsButton => 'فتح الإعدادات';

  @override
  String get notificationsDenied => 'ستبقى الإشعارات متوقفة.';

  @override
  String get aboutTitle => 'عن عدّاد';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutDescription =>
      'يتابع صيانة سيارتك بالكيلومترات ويذكّرك قبل موعد كل قطعة.';

  @override
  String get brandTagline => 'عدّاد. كل كيلومتر محسوب.';

  @override
  String get logoutTitle => 'تسجيل الخروج';

  @override
  String get logoutFailed => 'تعذّر تسجيل الخروج. حاول مرة أخرى.';

  @override
  String get saveButton => 'حفظ';

  @override
  String weeklyKmLine(String km) {
    return '$km كم في الأسبوع';
  }

  @override
  String get odometerCaption => 'العدّاد';

  @override
  String get updatedToday => 'تم التحديث اليوم';

  @override
  String get updatedYesterday => 'تم التحديث أمس';

  @override
  String updatedOn(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String estimatedOdometer(String km) {
    return 'حوالي $km كم الآن (تقديري)';
  }

  @override
  String get scanOdometer => 'مسح العدّاد';

  @override
  String get upcomingTitle => 'القادم';

  @override
  String get noRemindersTitle => 'لا توجد تذكيرات بعد';

  @override
  String get noRemindersMessage => 'أضف القطع التي تتابعها من الصيانة.';

  @override
  String get lastRepairTitle => 'آخر إصلاح';

  @override
  String repairDateKm(String date, String km) {
    return '$date · $km كم';
  }

  @override
  String reminderDueInDaysKm(int days, String km) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'مستحق خلال $_temp0 تقريبًا (متبقٍ $km كم)';
  }

  @override
  String reminderKmLeft(String km) {
    return 'متبقٍ $km كم';
  }

  @override
  String reminderDueInDaysTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'مستحق خلال $_temp0 (حد المدة)';
  }

  @override
  String reminderDueNowKm(String km) {
    return 'مستحق الآن (تجاوز $km كم)';
  }

  @override
  String get reminderDueNowTime => 'مستحق الآن (انتهت المدة)';

  @override
  String get homeLoadFailed => 'تعذّر تحميل كل البيانات. تحقّق من الاتصال.';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountWarning =>
      'سيؤدي هذا إلى حذف حسابك نهائيًا، ولا يمكن التراجع عنه.';

  @override
  String get deleteAccountWhat =>
      'سيتم حذف ملفك الشخصي وكل سياراتك مع قطعها وقراءاتها وإصلاحاتها، وفئاتك المخصصة وورشك، ثم يُحذف تسجيل دخولك.';

  @override
  String get deleteAccountPhraseLabel => 'اكتب العبارة للتأكيد';

  @override
  String deleteAccountPhraseHelper(String phrase) {
    return 'اكتب: $phrase';
  }

  @override
  String get errorDeletePhrase => 'اكتب العبارة كما هي تمامًا.';

  @override
  String get deleteAccountButton => 'حذف حسابي';

  @override
  String get deleteAccountWrongPassword =>
      'كلمة المرور غير صحيحة. لم يُحذف أي شيء.';

  @override
  String get deleteAccountOffline =>
      'تعذّر حذف بياناتك. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get deleteAccountLoginFailed =>
      'حُذفت بياناتك، لكن تعذّر حذف تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get deleteAccountDone => 'تم حذف حسابك.';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String changePasswordMessage(String email) {
    return 'سنرسل رابطًا إلى $email. افتحه لتعيين كلمة مرور جديدة.';
  }

  @override
  String get changePasswordSend => 'إرسال الرابط';

  @override
  String changePasswordSent(String email) {
    return 'تم إرسال الرابط إلى $email. تحقّق من بريدك.';
  }

  @override
  String get changePasswordFailed =>
      'تعذّر إرسال الرابط. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String errorTooLong(int count) {
    return 'استخدم $count حرفًا على الأكثر.';
  }

  @override
  String get maintenanceVehicleStatus => 'حالة السيارة';

  @override
  String get maintenanceLoadErrorTitle => 'تعذّر تحميل القطع';

  @override
  String get maintenanceLoadErrorMessage => 'يرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String reminderKmFirst(int days, String daysText, String km) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'مستحق خلال $daysText يوم تقريبًا (متبقٍ $km كم)',
      many: 'مستحق خلال $daysText يومًا تقريبًا (متبقٍ $km كم)',
      few: 'مستحق خلال $daysText أيام تقريبًا (متبقٍ $km كم)',
      two: 'مستحق خلال يومين تقريبًا (متبقٍ $km كم)',
      one: 'مستحق خلال يوم تقريبًا (متبقٍ $km كم)',
      zero: 'مستحق اليوم (متبقٍ $km كم)',
    );
    return '$_temp0';
  }

  @override
  String reminderTimeFirst(int days, String daysText) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'مستحق خلال $daysText يوم (حسب المدة)',
      many: 'مستحق خلال $daysText يومًا (حسب المدة)',
      few: 'مستحق خلال $daysText أيام (حسب المدة)',
      two: 'مستحق خلال يومين (حسب المدة)',
      one: 'مستحق خلال يوم (حسب المدة)',
      zero: 'مستحق اليوم (حسب المدة)',
    );
    return '$_temp0';
  }

  @override
  String reminderDueKm(String km) {
    return 'مستحق الآن (تجاوز $km كم)';
  }

  @override
  String get reminderDueTime => 'مستحق الآن (انتهت المدة)';

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String remindersFilterAll(String count) {
    return 'الكل ($count)';
  }

  @override
  String remindersFilterCategory(String name, String count) {
    return '$name ($count)';
  }

  @override
  String remindersUsedPercent(String percent) {
    return 'تم استهلاك $percent%';
  }

  @override
  String get partDetailsTitle => 'تفاصيل القطعة';

  @override
  String get partDetailsSection => 'التفاصيل';

  @override
  String get partDetailsNotifyAtKm => 'التذكير عند';

  @override
  String get partDetailsNotifyDate => 'تاريخ التذكير';

  @override
  String get partDetailsDueDate => 'تاريخ الاستحقاق';

  @override
  String get partDetailsNotSet => 'غير محدد';

  @override
  String get partDetailsNotFound => 'هذه القطعة لم تعد موجودة';

  @override
  String get partDetailsNotFoundMessage => 'ربما تم حذفها.';

  @override
  String get editPart => 'تعديل';

  @override
  String get partFieldCategory => 'الفئة';

  @override
  String get partFieldIntervalKm => 'الفاصل بالمسافة';

  @override
  String get partFieldIntervalMonths => 'الفاصل الزمني';

  @override
  String get partFieldLastChangeOdometer => 'العداد عند آخر تغيير';

  @override
  String get partFieldLastChangeDate => 'تاريخ آخر تغيير';

  @override
  String get partFieldNotifyPercent => 'التذكير قبل';

  @override
  String valueKm(String km) {
    return '$km كم';
  }

  @override
  String valueMonths(int months, String monthsText) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$monthsText شهر',
      many: '$monthsText شهرًا',
      few: '$monthsText أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String valuePercentOfInterval(String percent) {
    return '$percent% من الفاصل';
  }

  @override
  String get partFormAddTitle => 'إضافة قطعة';

  @override
  String get partFormEditTitle => 'تعديل القطعة';

  @override
  String get partFieldName => 'اسم القطعة';

  @override
  String get partFormIntervalsHelper => 'املأ أحدهما أو كليهما';

  @override
  String partFormOdometerHelper(String km) {
    return 'العداد الحالي: $km كم';
  }

  @override
  String partFormNotifyHelper(String min, String max) {
    return 'نسبة من الفاصل، من $min إلى $max';
  }

  @override
  String get partFormSave => 'حفظ';

  @override
  String get partFormCancel => 'إلغاء';

  @override
  String get unitKm => 'كم';

  @override
  String get unitMonths => 'أشهر';

  @override
  String get unitPercent => '%';

  @override
  String get partErrorNameEmpty => 'أدخل اسم القطعة';

  @override
  String get partErrorCategoryMissing => 'اختر فئة';

  @override
  String get partErrorIntervalMissing =>
      'أدخل فاصلًا بالمسافة أو فاصلًا زمنيًا أو كليهما';

  @override
  String get partErrorNumberInvalid => 'أدخل عددًا صحيحًا أكبر من 0';

  @override
  String get partErrorOdometerMissing => 'أدخل قراءة العداد عند آخر تغيير';

  @override
  String partErrorOdometerAboveCurrent(String km) {
    return 'لا يمكن أن تتجاوز العداد الحالي ($km كم)';
  }

  @override
  String get partErrorDateMissing => 'اختر تاريخ آخر تغيير';

  @override
  String get partErrorDateInFuture => 'لا يمكن أن يكون التاريخ في المستقبل';

  @override
  String partErrorNotifyPercentRange(String min, String max) {
    return 'أدخل رقمًا من $min إلى $max';
  }

  @override
  String get deletePartTooltip => 'حذف القطعة';

  @override
  String deletePartTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deletePartMessage => 'ستتوقف تذكيراتها. لا يمكن التراجع عن ذلك.';

  @override
  String get deletePartConfirm => 'حذف';

  @override
  String get partSavedMessage => 'تم حفظ القطعة';

  @override
  String get partDeletedMessage => 'تم حذف القطعة';

  @override
  String get markChangedButton => 'تم التغيير';

  @override
  String markChangedTitle(String name) {
    return 'هل تم تغيير $name؟';
  }

  @override
  String markChangedMessage(String km, String date) {
    return 'سيصبح آخر تغيير عند $km كم، اليوم ($date). لن يُضاف إصلاح.';
  }

  @override
  String get markedChangedMessage => 'تم تسجيل التغيير';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get categoryDialogAddTitle => 'فئة جديدة';

  @override
  String get categoryDialogRenameTitle => 'إعادة تسمية الفئة';

  @override
  String get categoryFieldName => 'اسم الفئة';

  @override
  String get categoryErrorNameEmpty => 'أدخل اسمًا';

  @override
  String get categoryErrorNameTaken => 'لهذه السيارة فئة بهذا الاسم بالفعل';

  @override
  String get categoryMenuTooltip => 'خيارات الفئة';

  @override
  String get renameCategory => 'إعادة تسمية';

  @override
  String deleteCategoryTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String deleteCategoryMessage(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُحذف $countText قطعة أيضًا. لا يمكن التراجع عن ذلك.',
      many: 'ستُحذف $countText قطعة أيضًا. لا يمكن التراجع عن ذلك.',
      few: 'ستُحذف $countText قطع أيضًا. لا يمكن التراجع عن ذلك.',
      two: 'ستُحذف القطعتان أيضًا. لا يمكن التراجع عن ذلك.',
      one: 'ستُحذف قطعتها أيضًا. لا يمكن التراجع عن ذلك.',
      zero: 'لا تحتوي على قطع. لا يمكن التراجع عن ذلك.',
    );
    return '$_temp0';
  }

  @override
  String get categoryAddedMessage => 'تمت إضافة الفئة';

  @override
  String get categoryDeletedMessage => 'تم حذف الفئة';

  @override
  String get cameraPermissionDenied =>
      'تم رفض إذن الكاميرا. اسمح باستخدام الكاميرا من الإعدادات لالتقاط صورة.';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get typeManually => 'إدخال الرقم يدويًا';

  @override
  String get confirmReadingTitle => 'تأكيد قراءة العداد';

  @override
  String get odometerReadingLabel => 'قراءة العداد';

  @override
  String get readingWarningTitle => 'راجع قراءة العداد';

  @override
  String get readingWarningMessage =>
      'القراءة أعلى بكثير من المتوقع. هل تريد حفظها على أي حال؟';

  @override
  String get saveAnyway => 'حفظ على أي حال';

  @override
  String get readingSaved => 'تم حفظ قراءة العداد.';

  @override
  String get odometerNumberNotFound =>
      'لم نتمكن من اكتشاف رقم العداد. يمكنك تعديله أو إدخاله يدويًا.';

  @override
  String get scanFailed =>
      'تعذرت قراءة الصورة. جرّب صورة أخرى أو أدخل الرقم يدويًا.';

  @override
  String get notificationChannelName => 'تذكيرات الصيانة';

  @override
  String get notificationChannelDescription => 'تنبيهات صيانة السيارة';

  @override
  String get maintenanceReminderTitle => 'تذكير صيانة السيارة';

  @override
  String get maintenanceDueText => 'حان موعد الصيانة';

  @override
  String get maintenanceApproachingText => 'اقترب موعد الصيانة';

  @override
  String get readingReminderTitle => 'حدّث العدّاد';

  @override
  String get readingReminderBody =>
      'مرّ أكثر من شهر منذ آخر تحديث للعدّاد. امسحه لتبقى التذكيرات دقيقة.';

  @override
  String get scanIntro =>
      'التقط صورة واضحة للعداد. تبقى الصورة على هاتفك، ولا يُحفظ إلا الرقم.';

  @override
  String get scanCurrentReading => 'القراءة الحالية';

  @override
  String get manualReadingTitle => 'إدخال القراءة';

  @override
  String get confirmReadingIntro => 'راجع الرقم الذي قرأناه وصحّحه إن لزم.';

  @override
  String get manualReadingIntro => 'اكتب الرقم الظاهر على العداد.';

  @override
  String get saveReadingButton => 'حفظ القراءة';

  @override
  String readingCurrentHelper(String km) {
    return 'الحالية: $km كم';
  }

  @override
  String readingLowerThan(String km) {
    return 'لا يمكن أن تكون أقل من القراءة الحالية ($km كم).';
  }

  @override
  String get shopFormAddTitle => 'إضافة ورشة';

  @override
  String get shopFormEditTitle => 'تعديل الورشة';

  @override
  String get shopFieldName => 'اسم الورشة';

  @override
  String get shopFieldMapsUrl => 'رابط خرائط جوجل (اختياري)';

  @override
  String get shopMapsUrlHelper =>
      'في خرائط جوجل، اضغط مشاركة وانسخ الرابط والصقه هنا.';

  @override
  String get shopFieldWorksOn => 'ما الذي تعمل عليه هذه الورشة؟';

  @override
  String get shopWorksOnLoadError =>
      'تعذّر تحميل فئاتك المخصصة. يمكنك حفظ الورشة رغم ذلك.';

  @override
  String get shopFormSave => 'حفظ الورشة';

  @override
  String get shopSaved => 'تم حفظ الورشة';

  @override
  String get shopErrorNameEmpty => 'أدخل اسم الورشة.';

  @override
  String get shopErrorMapsUrlInvalid => 'أدخل رابطًا كاملًا يبدأ بـ https://';

  @override
  String get deleteShopButton => 'حذف الورشة';

  @override
  String deleteShopTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteShopMessage =>
      'ستبقى الإصلاحات التي تمت في هذه الورشة محفوظة، لكن لن يظهر اسمها. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteShopConfirm => 'حذف';

  @override
  String get shopDeleted => 'تم حذف الورشة';

  @override
  String get unitEgp => 'ج.م.';

  @override
  String get repairFormAddTitle => 'إضافة إصلاح';

  @override
  String get repairFormEditTitle => 'تعديل الإصلاح';

  @override
  String get repairFieldTitle => 'ما الذي تم';

  @override
  String get repairFieldCategory => 'الفئة';

  @override
  String get repairFieldShop => 'الورشة (اختياري)';

  @override
  String get repairNoShop => 'بدون ورشة';

  @override
  String get repairFieldDate => 'التاريخ';

  @override
  String get repairFieldOdometer => 'عداد المسافة';

  @override
  String repairOdometerHelper(String km) {
    return 'السيارة الآن عند $km كم.';
  }

  @override
  String get repairFieldCost => 'التكلفة';

  @override
  String get repairFieldNotes => 'ملاحظات (اختياري)';

  @override
  String get repairFormSave => 'حفظ الإصلاح';

  @override
  String get repairSaved => 'تم حفظ الإصلاح';

  @override
  String get repairErrorTitleEmpty => 'اكتب ما الذي تم.';

  @override
  String get repairErrorCategoryMissing => 'اختر فئة.';

  @override
  String get repairErrorDateMissing => 'اختر التاريخ.';

  @override
  String get repairErrorOdometerMissing => 'أدخل قراءة العداد.';

  @override
  String get repairErrorOdometerInvalid =>
      'أدخل عدد كيلومترات صحيحًا، أرقام فقط.';

  @override
  String get repairErrorCostMissing => 'أدخل التكلفة.';

  @override
  String get repairErrorCostInvalid => 'أدخل مبلغًا مثل 250 أو 1250.50.';

  @override
  String get deleteRepairButton => 'حذف الإصلاح';

  @override
  String deleteRepairTitle(String title) {
    return 'حذف $title؟';
  }

  @override
  String get deleteRepairMessage =>
      'سيُحذف هذا الإصلاح وتكلفته. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteRepairConfirm => 'حذف';

  @override
  String get repairDeleted => 'تم حذف الإصلاح';

  @override
  String get repairsLoadErrorTitle => 'تعذّر تحميل الإصلاحات';

  @override
  String get repairsLoadErrorMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get repairsTotalTitle => 'إجمالي تكلفة الإصلاحات';

  @override
  String get repairsThisYearTitle => 'هذا العام';

  @override
  String repairsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إصلاح',
      many: '$count إصلاحًا',
      few: '$count إصلاحات',
      two: 'إصلاحان',
      one: 'إصلاح واحد',
      zero: 'لا توجد إصلاحات',
    );
    return '$_temp0';
  }

  @override
  String get repairsSearchLabel => 'ابحث بالعنوان أو الورشة';

  @override
  String get repairsMoreFilters => 'فلاتر إضافية';

  @override
  String repairsMoreFiltersCount(String count) {
    return 'فلاتر إضافية ($count)';
  }

  @override
  String get repairsClearFilters => 'مسح الفلاتر';

  @override
  String get repairsNoMatchTitle => 'لا توجد إصلاحات مطابقة';

  @override
  String get repairsNoMatchMessage => 'جرّب بحثًا آخر أو امسح الفلاتر.';

  @override
  String get repairsFilterDateRange => 'الفترة';

  @override
  String repairsDateRangeValue(String from, String to) {
    return '$from – $to';
  }

  @override
  String get repairsFilterMinCost => 'أقل تكلفة';

  @override
  String get repairsFilterMaxCost => 'أعلى تكلفة';

  @override
  String get repairsCostRangeInvalid =>
      'لا يمكن أن تكون أقل تكلفة أكبر من أعلى تكلفة.';

  @override
  String get repairsFilterShop => 'الورشة';

  @override
  String get repairsFilterAnyShop => 'أي ورشة';

  @override
  String get repairsApplyFilters => 'تطبيق';

  @override
  String get repairsResetFilters => 'إعادة ضبط';

  @override
  String get shopOpenMaps => 'الخريطة';

  @override
  String get shopMapsFailed => 'تعذّر فتح رابط الخريطة.';

  @override
  String get shopWorksOnNothing => 'لم تُحدَّد فئات';

  @override
  String get shopWorksOnSeparator => '، ';

  @override
  String get shopsLoadErrorTitle => 'تعذّر تحميل الورش';

  @override
  String get insightsTitle => 'تحليل الإنفاق';

  @override
  String insightsSubtitle(String amount) {
    return '$amount للإصلاحات المعروضة';
  }

  @override
  String get insightsByMonth => 'حسب الشهر';

  @override
  String get insightsByCategory => 'حسب الفئة';

  @override
  String get insightsByShop => 'حسب الورشة';

  @override
  String insightsTotal(String amount) {
    return 'الإجمالي $amount';
  }
}
