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
  String get scanOdometerTitle => 'Scan odometer';

  @override
  String get cameraPermissionDenied =>
      'Camera permission was denied. Allow camera access in Settings to take a photo.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get typeManually => 'Type it manually';

  @override
  String get confirmReadingTitle => 'Confirm odometer reading';

  @override
  String get odometerReadingLabel => 'Odometer reading';

  @override
  String get confirmReadingButton => 'Confirm reading';

  @override
  String get readingInvalid => 'Enter a valid number of kilometres.';

  @override
  String get readingLowerError =>
      'The reading cannot be lower than the car\'s current odometer.';

  @override
  String get readingWarningTitle => 'Check this reading';

  @override
  String get readingWarningMessage =>
      'This reading is much higher than expected. Do you want to save it anyway?';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get readingSaved => 'Odometer reading saved.';

  @override
  String get odometerNumberNotFound =>
      'We could not detect the odometer number. You can correct it or type it manually.';

  @override
  String get scanFailed =>
      'Could not read this photo. Try another photo or enter the number manually.';

  @override
  String get sendTestNotification => 'Send test notification';

  @override
  String get pendingNotificationsTitle => 'Pending notifications';

  @override
  String get noPendingNotifications => 'No pending notifications.';

  @override
  String get close => 'Close';

  @override
  String get notificationChannelName => 'Maintenance reminders';

  @override
  String get notificationChannelDescription => 'Car maintenance notifications';

  @override
  String get testNotificationTitle => 'Test notifications';

  @override
  String get testNotificationBody => 'Maintenance notifications are working.';

  @override
  String get maintenanceReminderTitle => 'Car maintenance reminder';

  @override
  String get maintenanceDueText => 'maintenance is due';

  @override
  String get maintenanceApproachingText => 'maintenance is approaching';
}
