import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// The app's name. A brand name: the same in both languages.
  ///
  /// In en, this message translates to:
  /// **'MyCar'**
  String get appTitle;

  /// Name of the language the switch changes to, written in that language.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get otherLanguageName;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get navMaintenance;

  /// Bottom navigation tab: repairs and shops.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// Bottom navigation tab: settings.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// Tab inside Services.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get tabRepairs;

  /// Tab inside Services.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get tabShops;

  /// Green status chip.
  ///
  /// In en, this message translates to:
  /// **'Not yet due'**
  String get statusNotYetDue;

  /// Orange status chip.
  ///
  /// In en, this message translates to:
  /// **'Approaching'**
  String get statusApproaching;

  /// Red status chip.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get statusDue;

  /// Grey status chip: a category with no parts.
  ///
  /// In en, this message translates to:
  /// **'No parts yet'**
  String get statusNoParts;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Oil & Filter'**
  String get categoryOilFilter;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get categoryTyres;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Braking System'**
  String get categoryBrakes;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Motor Service'**
  String get categoryMotorService;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get categorySuspension;

  /// Built-in category.
  ///
  /// In en, this message translates to:
  /// **'Electrical & A/C'**
  String get categoryElectricalAc;

  /// Repair category for repairs that fit no category.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// Empty state when the user has no car.
  ///
  /// In en, this message translates to:
  /// **'Add your first car'**
  String get emptyCarTitle;

  /// Empty state when the user has no car.
  ///
  /// In en, this message translates to:
  /// **'Enter its name and current odometer.'**
  String get emptyCarMessage;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get addCar;

  /// Empty state of a category.
  ///
  /// In en, this message translates to:
  /// **'No parts yet'**
  String get emptyPartsTitle;

  /// Empty state of the Maintenance tab.
  ///
  /// In en, this message translates to:
  /// **'Add the parts you track in each category.'**
  String get emptyPartsMessage;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPart;

  /// Empty state of the Repairs tab.
  ///
  /// In en, this message translates to:
  /// **'No repairs yet'**
  String get emptyRepairsTitle;

  /// Empty state of the Repairs tab.
  ///
  /// In en, this message translates to:
  /// **'Log a repair to see what you spend on this car.'**
  String get emptyRepairsMessage;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Add repair'**
  String get addRepair;

  /// Empty state of the Shops tab.
  ///
  /// In en, this message translates to:
  /// **'No shops yet'**
  String get emptyShopsTitle;

  /// Empty state of the Shops tab.
  ///
  /// In en, this message translates to:
  /// **'Save the workshops you use, with a Maps link.'**
  String get emptyShopsMessage;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Add shop'**
  String get addShop;

  /// Text button at the end of a section card header.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Setting: dark, light or follow the phone.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Appearance option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Appearance option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Appearance option: follow the phone's setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Debug builds only: screen showing every shared widget.
  ///
  /// In en, this message translates to:
  /// **'Widget gallery'**
  String get galleryTitle;

  /// Debug builds only: gallery section.
  ///
  /// In en, this message translates to:
  /// **'Status chips'**
  String get galleryStatusChips;

  /// Debug builds only: gallery section.
  ///
  /// In en, this message translates to:
  /// **'Category icons'**
  String get galleryCategoryIcons;

  /// Debug builds only: gallery section.
  ///
  /// In en, this message translates to:
  /// **'Empty state'**
  String get galleryEmptyState;

  /// No description provided for @scanOdometerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan odometer'**
  String get scanOdometerTitle;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Allow camera access in Settings to take a photo.'**
  String get cameraPermissionDenied;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @typeManually.
  ///
  /// In en, this message translates to:
  /// **'Type it manually'**
  String get typeManually;

  /// No description provided for @confirmReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm odometer reading'**
  String get confirmReadingTitle;

  /// No description provided for @odometerReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading'**
  String get odometerReadingLabel;

  /// No description provided for @confirmReadingButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm reading'**
  String get confirmReadingButton;

  /// No description provided for @readingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of kilometres.'**
  String get readingInvalid;

  /// No description provided for @readingLowerError.
  ///
  /// In en, this message translates to:
  /// **'The reading cannot be lower than the car\'s current odometer.'**
  String get readingLowerError;

  /// No description provided for @readingWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Check this reading'**
  String get readingWarningTitle;

  /// No description provided for @readingWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This reading is much higher than expected. Do you want to save it anyway?'**
  String get readingWarningMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @readingSaved.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading saved.'**
  String get readingSaved;

  /// No description provided for @odometerNumberNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not detect the odometer number. You can correct it or type it manually.'**
  String get odometerNumberNotFound;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this photo. Try another photo or enter the number manually.'**
  String get scanFailed;

  /// No description provided for @sendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send test notification'**
  String get sendTestNotification;

  /// No description provided for @pendingNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending notifications'**
  String get pendingNotificationsTitle;

  /// No description provided for @noPendingNotifications.
  ///
  /// In en, this message translates to:
  /// **'No pending notifications.'**
  String get noPendingNotifications;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reminders'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Car maintenance notifications'**
  String get notificationChannelDescription;

  /// No description provided for @testNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Test notifications'**
  String get testNotificationTitle;

  /// No description provided for @testNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Maintenance notifications are working.'**
  String get testNotificationBody;

  /// No description provided for @maintenanceReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Car maintenance reminder'**
  String get maintenanceReminderTitle;

  /// No description provided for @maintenanceDueText.
  ///
  /// In en, this message translates to:
  /// **'maintenance is due'**
  String get maintenanceDueText;

  /// No description provided for @maintenanceApproachingText.
  ///
  /// In en, this message translates to:
  /// **'maintenance is approaching'**
  String get maintenanceApproachingText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
