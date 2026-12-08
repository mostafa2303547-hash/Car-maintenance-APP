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
  String get scanOdometerTitle => 'مسح عداد الكيلومترات';

  @override
  String get cameraPermissionDenied =>
      'تم رفض إذن الكاميرا. اسمح باستخدام الكاميرا من الإعدادات لالتقاط صورة.';

  @override
  String get openSettings => 'فتح الإعدادات';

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
  String get confirmReadingButton => 'تأكيد القراءة';

  @override
  String get readingInvalid => 'أدخل رقمًا صحيحًا لعدد الكيلومترات.';

  @override
  String get readingLowerError =>
      'لا يمكن أن تكون القراءة أقل من قراءة العداد الحالية للسيارة.';

  @override
  String get readingWarningTitle => 'راجع قراءة العداد';

  @override
  String get readingWarningMessage =>
      'القراءة أعلى بكثير من المتوقع. هل تريد حفظها على أي حال؟';

  @override
  String get cancel => 'إلغاء';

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
  String get sendTestNotification => 'إرسال إشعار تجريبي';

  @override
  String get pendingNotificationsTitle => 'الإشعارات المجدولة';

  @override
  String get noPendingNotifications => 'لا توجد إشعارات مجدولة.';

  @override
  String get close => 'إغلاق';

  @override
  String get notificationChannelName => 'تذكيرات الصيانة';

  @override
  String get notificationChannelDescription => 'تنبيهات صيانة السيارة';

  @override
  String get testNotificationTitle => 'اختبار الإشعارات';

  @override
  String get testNotificationBody => 'إشعارات الصيانة تعمل بنجاح.';

  @override
  String get maintenanceReminderTitle => 'تذكير صيانة السيارة';

  @override
  String get maintenanceDueText => 'حان موعد الصيانة';

  @override
  String get maintenanceApproachingText => 'اقترب موعد الصيانة';
}
