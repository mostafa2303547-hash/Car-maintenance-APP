// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyCar';

  @override
  String get otherLanguageName => 'العربية';

  @override
  String get navHome => 'Home';

  @override
  String get navMaintenance => 'Maintenance';

  @override
  String get navServices => 'Services';

  @override
  String get navMore => 'More';

  @override
  String get tabRepairs => 'Repairs';

  @override
  String get tabShops => 'Shops';

  @override
  String get statusNotYetDue => 'Not yet due';

  @override
  String get statusApproaching => 'Approaching';

  @override
  String get statusDue => 'Due';

  @override
  String get statusNoParts => 'No parts yet';

  @override
  String get categoryOilFilter => 'Oil & Filter';

  @override
  String get categoryTyres => 'Tyres';

  @override
  String get categoryBrakes => 'Braking System';

  @override
  String get categoryMotorService => 'Motor Service';

  @override
  String get categorySuspension => 'Suspension';

  @override
  String get categoryElectricalAc => 'Electrical & A/C';

  @override
  String get categoryOther => 'Other';

  @override
  String get emptyCarTitle => 'Add your first car';

  @override
  String get emptyCarMessage => 'Enter its name and current odometer.';

  @override
  String get addCar => 'Add car';

  @override
  String get emptyPartsTitle => 'No parts yet';

  @override
  String get emptyPartsMessage => 'Add the parts you track in each category.';

  @override
  String get addPart => 'Add part';

  @override
  String get emptyRepairsTitle => 'No repairs yet';

  @override
  String get emptyRepairsMessage =>
      'Log a repair to see what you spend on this car.';

  @override
  String get addRepair => 'Add repair';

  @override
  String get emptyShopsTitle => 'No shops yet';

  @override
  String get emptyShopsMessage =>
      'Save the workshops you use, with a Maps link.';

  @override
  String get addShop => 'Add shop';

  @override
  String get seeAll => 'See all';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get galleryTitle => 'Widget gallery';

  @override
  String get galleryStatusChips => 'Status chips';

  @override
  String get galleryCategoryIcons => 'Category icons';

  @override
  String get galleryEmptyState => 'Empty state';

  @override
  String get maintenanceVehicleStatus => 'Vehicle status';

  @override
  String get maintenanceLoadErrorTitle => 'Couldn\'t load your parts';

  @override
  String get maintenanceLoadErrorMessage => 'Please try again later.';

  @override
  String reminderKmFirst(int days, String daysText, String km) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in about $daysText days ($km km left)',
      one: 'Due in about 1 day ($km km left)',
      zero: 'Due today ($km km left)',
    );
    return '$_temp0';
  }

  @override
  String reminderKmLeft(String km) {
    return '$km km left';
  }

  @override
  String reminderTimeFirst(int days, String daysText) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $daysText days (time limit)',
      one: 'Due in 1 day (time limit)',
      zero: 'Due today (time limit)',
    );
    return '$_temp0';
  }

  @override
  String reminderDueKm(String km) {
    return 'Due now ($km km over)';
  }

  @override
  String get reminderDueTime => 'Due now (time limit passed)';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String remindersFilterAll(String count) {
    return 'All ($count)';
  }

  @override
  String remindersFilterCategory(String name, String count) {
    return '$name ($count)';
  }

  @override
  String remindersUsedPercent(String percent) {
    return '$percent% used';
  }

  @override
  String get partDetailsTitle => 'Part details';

  @override
  String get partDetailsSection => 'Details';

  @override
  String get partDetailsNotifyAtKm => 'Reminder at';

  @override
  String get partDetailsNotifyDate => 'Reminder date';

  @override
  String get partDetailsDueDate => 'Due date';

  @override
  String get partDetailsNotSet => 'Not set';

  @override
  String get partDetailsNotFound => 'This part no longer exists';

  @override
  String get partDetailsNotFoundMessage => 'It may have been deleted.';

  @override
  String get editPart => 'Edit';

  @override
  String get partFieldCategory => 'Category';

  @override
  String get partFieldIntervalKm => 'Distance interval';

  @override
  String get partFieldIntervalMonths => 'Time interval';

  @override
  String get partFieldLastChangeOdometer => 'Last change odometer';

  @override
  String get partFieldLastChangeDate => 'Last change date';

  @override
  String get partFieldNotifyPercent => 'Remind me before';

  @override
  String valueKm(String km) {
    return '$km km';
  }

  @override
  String valueMonths(int months, String monthsText) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$monthsText months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String valuePercentOfInterval(String percent) {
    return '$percent% of the interval';
  }

  @override
  String get partFormAddTitle => 'Add part';

  @override
  String get partFormEditTitle => 'Edit part';

  @override
  String get partFieldName => 'Part name';

  @override
  String get partFormIntervalsHelper => 'Fill in one or both';

  @override
  String partFormOdometerHelper(String km) {
    return 'Current odometer: $km km';
  }

  @override
  String partFormNotifyHelper(String min, String max) {
    return 'Percent of the interval, from $min to $max';
  }

  @override
  String get partFormSave => 'Save';

  @override
  String get partFormCancel => 'Cancel';

  @override
  String get unitKm => 'km';

  @override
  String get unitMonths => 'months';

  @override
  String get unitPercent => '%';

  @override
  String get partErrorNameEmpty => 'Enter the part\'s name';

  @override
  String get partErrorCategoryMissing => 'Choose a category';

  @override
  String get partErrorIntervalMissing =>
      'Enter a distance interval, a time interval, or both';

  @override
  String get partErrorNumberInvalid => 'Enter a whole number above 0';

  @override
  String get partErrorOdometerMissing =>
      'Enter the odometer at the last change';

  @override
  String partErrorOdometerAboveCurrent(String km) {
    return 'Can\'t be above the current odometer ($km km)';
  }

  @override
  String get partErrorDateMissing => 'Choose the date of the last change';

  @override
  String get partErrorDateInFuture => 'The date can\'t be in the future';

  @override
  String partErrorNotifyPercentRange(String min, String max) {
    return 'Enter a number from $min to $max';
  }

  @override
  String get deletePartTooltip => 'Delete part';

  @override
  String deletePartTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deletePartMessage =>
      'Its reminders will stop. This can\'t be undone.';

  @override
  String get deletePartConfirm => 'Delete';

  @override
  String get partSavedMessage => 'Part saved';

  @override
  String get partDeletedMessage => 'Part deleted';

  @override
  String get markChangedButton => 'Mark as changed';

  @override
  String markChangedTitle(String name) {
    return 'Mark $name as changed?';
  }

  @override
  String markChangedMessage(String km, String date) {
    return 'The last change becomes $km km, today ($date). No repair is added.';
  }

  @override
  String get markedChangedMessage => 'Marked as changed';

  @override
  String get addCategory => 'Add category';

  @override
  String get categoryDialogAddTitle => 'New category';

  @override
  String get categoryDialogRenameTitle => 'Rename category';

  @override
  String get categoryFieldName => 'Category name';

  @override
  String get categoryErrorNameEmpty => 'Enter a name';

  @override
  String get categoryErrorNameTaken =>
      'This car already has a category with this name';

  @override
  String get categoryMenuTooltip => 'Category options';

  @override
  String get renameCategory => 'Rename';

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteCategoryMessage(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $countText parts will be deleted too. This can\'t be undone.',
      one: 'Its part will be deleted too. This can\'t be undone.',
      zero: 'It has no parts. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get categoryAddedMessage => 'Category added';

  @override
  String get categoryDeletedMessage => 'Category deleted';
}
