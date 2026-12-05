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
  String reminderKmLeft(String km) {
    return 'متبقٍ $km كم';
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
}
