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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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

  /// Maintenance tab: heading above the category grid.
  ///
  /// In en, this message translates to:
  /// **'Vehicle status'**
  String get maintenanceVehicleStatus;

  /// Maintenance tab: the parts or categories could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your parts'**
  String get maintenanceLoadErrorTitle;

  /// Maintenance tab: under the load error title.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get maintenanceLoadErrorMessage;

  /// Reminder text when the km limit comes first. days: whole days left (chooses the plural form); daysText: the same number, formatted; km: km left, formatted.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today ({km} km left)} =1{Due in about 1 day ({km} km left)} other{Due in about {daysText} days ({km} km left)}}'**
  String reminderKmFirst(int days, String daysText, String km);

  /// Reminder text when the car has no weekly km, so no date can be predicted. km: formatted.
  ///
  /// In en, this message translates to:
  /// **'{km} km left'**
  String reminderKmLeft(String km);

  /// Reminder text when the time limit comes first. days: whole days left (chooses the plural form); daysText: the same number, formatted.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today (time limit)} =1{Due in 1 day (time limit)} other{Due in {daysText} days (time limit)}}'**
  String reminderTimeFirst(int days, String daysText);

  /// Reminder text of a part past its km limit. km: km over, formatted.
  ///
  /// In en, this message translates to:
  /// **'Due now ({km} km over)'**
  String reminderDueKm(String km);

  /// Reminder text of a part past its time limit.
  ///
  /// In en, this message translates to:
  /// **'Due now (time limit passed)'**
  String get reminderDueTime;

  /// Maintenance tab section and the See all screen: the parts, most urgent first.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// Filter chip showing every part. count: number of parts, formatted.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String remindersFilterAll(String count);

  /// Filter chip of one category, e.g. 'Braking System (1)'. name: category name; count: its parts, formatted.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String remindersFilterCategory(String name, String count);

  /// Screen reader label of a reminder's progress bar. percent: formatted whole number.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String remindersUsedPercent(String percent);

  /// App bar title of the part details screen.
  ///
  /// In en, this message translates to:
  /// **'Part details'**
  String get partDetailsTitle;

  /// Part details: title of the card listing the part's values.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get partDetailsSection;

  /// Part details: odometer at which the part becomes Approaching.
  ///
  /// In en, this message translates to:
  /// **'Reminder at'**
  String get partDetailsNotifyAtKm;

  /// Part details: date of the reminder notification.
  ///
  /// In en, this message translates to:
  /// **'Reminder date'**
  String get partDetailsNotifyDate;

  /// Part details: date the part is due (km or time limit, whichever is first).
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get partDetailsDueDate;

  /// Part details: shown for a value the part does not have.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get partDetailsNotSet;

  /// Part details: the part was deleted while the screen was open.
  ///
  /// In en, this message translates to:
  /// **'This part no longer exists'**
  String get partDetailsNotFound;

  /// Part details: under partDetailsNotFound.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get partDetailsNotFoundMessage;

  /// Button on part details: opens the part form.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editPart;

  /// Part field label (details screen and part form).
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get partFieldCategory;

  /// Part field label: change every N km.
  ///
  /// In en, this message translates to:
  /// **'Distance interval'**
  String get partFieldIntervalKm;

  /// Part field label: change every N months.
  ///
  /// In en, this message translates to:
  /// **'Time interval'**
  String get partFieldIntervalMonths;

  /// Part field label: odometer when the part was last changed.
  ///
  /// In en, this message translates to:
  /// **'Last change odometer'**
  String get partFieldLastChangeOdometer;

  /// Part field label: date the part was last changed.
  ///
  /// In en, this message translates to:
  /// **'Last change date'**
  String get partFieldLastChangeDate;

  /// Part field label: remind this percent of the interval before the part is due.
  ///
  /// In en, this message translates to:
  /// **'Remind me before'**
  String get partFieldNotifyPercent;

  /// A distance. km: formatted number.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String valueKm(String km);

  /// A number of months. months: chooses the plural form; monthsText: the same number, formatted.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month} other{{monthsText} months}}'**
  String valueMonths(int months, String monthsText);

  /// Part details: the notify percent. percent: formatted number.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the interval'**
  String valuePercentOfInterval(String percent);

  /// App bar title of the part form when adding a part.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get partFormAddTitle;

  /// App bar title of the part form when editing a part.
  ///
  /// In en, this message translates to:
  /// **'Edit part'**
  String get partFormEditTitle;

  /// Part form field label: the user's own name for the part.
  ///
  /// In en, this message translates to:
  /// **'Part name'**
  String get partFieldName;

  /// Part form: helper under the two interval fields.
  ///
  /// In en, this message translates to:
  /// **'Fill in one or both'**
  String get partFormIntervalsHelper;

  /// Part form: helper under the last change odometer. km: the car's current odometer, formatted.
  ///
  /// In en, this message translates to:
  /// **'Current odometer: {km} km'**
  String partFormOdometerHelper(String km);

  /// Part form: helper under 'Remind me before'. min, max: formatted numbers.
  ///
  /// In en, this message translates to:
  /// **'Percent of the interval, from {min} to {max}'**
  String partFormNotifyHelper(String min, String max);

  /// Part form: save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get partFormSave;

  /// Delete part dialog: keeps the part.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get partFormCancel;

  /// Suffix of a km field.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// Suffix of a months field.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get unitMonths;

  /// Suffix of a percent field.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get unitPercent;

  /// Part form error: the name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the part\'s name'**
  String get partErrorNameEmpty;

  /// Part form error: no category is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get partErrorCategoryMissing;

  /// Part form error: neither interval is set.
  ///
  /// In en, this message translates to:
  /// **'Enter a distance interval, a time interval, or both'**
  String get partErrorIntervalMissing;

  /// Part form error: a number field holds 0 or something else than a whole number.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number above 0'**
  String get partErrorNumberInvalid;

  /// Part form error: the last change odometer is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the odometer at the last change'**
  String get partErrorOdometerMissing;

  /// Part form error: the last change odometer is above the car's current odometer. km: the current odometer, formatted.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be above the current odometer ({km} km)'**
  String partErrorOdometerAboveCurrent(String km);

  /// Part form error: no last change date.
  ///
  /// In en, this message translates to:
  /// **'Choose the date of the last change'**
  String get partErrorDateMissing;

  /// Part form error: the last change date is after today.
  ///
  /// In en, this message translates to:
  /// **'The date can\'t be in the future'**
  String get partErrorDateInFuture;

  /// Part form error: 'Remind me before' is out of range. min, max: formatted numbers.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}'**
  String partErrorNotifyPercentRange(String min, String max);

  /// Part form: tooltip of the delete icon in the app bar.
  ///
  /// In en, this message translates to:
  /// **'Delete part'**
  String get deletePartTooltip;

  /// Delete part dialog title. name: the part's name.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deletePartTitle(String name);

  /// Delete part dialog message.
  ///
  /// In en, this message translates to:
  /// **'Its reminders will stop. This can\'t be undone.'**
  String get deletePartMessage;

  /// Delete part dialog: deletes the part.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePartConfirm;

  /// Snackbar after a part is saved.
  ///
  /// In en, this message translates to:
  /// **'Part saved'**
  String get partSavedMessage;

  /// Snackbar after a part is deleted.
  ///
  /// In en, this message translates to:
  /// **'Part deleted'**
  String get partDeletedMessage;

  /// Part details button (and its dialog's confirm button): the part was just changed.
  ///
  /// In en, this message translates to:
  /// **'Mark as changed'**
  String get markChangedButton;

  /// Mark as changed dialog title. name: the part's name.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as changed?'**
  String markChangedTitle(String name);

  /// Mark as changed dialog message. km: the car's current odometer, formatted; date: today, formatted.
  ///
  /// In en, this message translates to:
  /// **'The last change becomes {km} km, today ({date}). No repair is added.'**
  String markChangedMessage(String km, String date);

  /// Snackbar after a part is marked as changed.
  ///
  /// In en, this message translates to:
  /// **'Marked as changed'**
  String get markedChangedMessage;

  /// Maintenance tab: button under the category grid that adds a custom category.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// Title of the dialog that adds a custom category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryDialogAddTitle;

  /// Title of the dialog that renames a custom category.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get categoryDialogRenameTitle;

  /// Label of the custom category name field.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryFieldName;

  /// Category dialog error: the name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get categoryErrorNameEmpty;

  /// Category dialog error: another custom category of the car has this name.
  ///
  /// In en, this message translates to:
  /// **'This car already has a category with this name'**
  String get categoryErrorNameTaken;

  /// Tooltip of the menu button on a custom category card.
  ///
  /// In en, this message translates to:
  /// **'Category options'**
  String get categoryMenuTooltip;

  /// Custom category menu item: renames the category.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameCategory;

  /// Delete category dialog title. name: the category's name.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCategoryTitle(String name);

  /// Delete category dialog message. count: the category's parts (chooses the plural form); countText: the same number, formatted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{It has no parts. This can\'t be undone.} =1{Its part will be deleted too. This can\'t be undone.} other{Its {countText} parts will be deleted too. This can\'t be undone.}}'**
  String deleteCategoryMessage(int count, String countText);

  /// Snackbar after a custom category is added.
  ///
  /// In en, this message translates to:
  /// **'Category added'**
  String get categoryAddedMessage;

  /// Snackbar after a custom category is deleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeletedMessage;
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
