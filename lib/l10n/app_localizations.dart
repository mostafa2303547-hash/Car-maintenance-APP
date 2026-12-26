import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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

  /// Title of the screen shown until the account's email is verified.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// Verify email screen: where the link was sent.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it, then come back and tap I\'ve verified.'**
  String verifyEmailMessage(String email);

  /// Verify email screen hint.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Check your spam folder.'**
  String get verifyEmailSpamHint;

  /// Verify email screen button: checks the email is verified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get verifyEmailDone;

  /// Verify email screen: the check found the email still unverified.
  ///
  /// In en, this message translates to:
  /// **'Your email isn\'t verified yet. Open the link in the email first.'**
  String get verifyEmailNotYet;

  /// Verify email screen: the verification email was resent.
  ///
  /// In en, this message translates to:
  /// **'Email sent again.'**
  String get verifyEmailSent;

  /// Verify email screen: sends the verification email again.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// Verify email screen: resend is waiting. time is like 0:42.
  ///
  /// In en, this message translates to:
  /// **'Resend email in {time}'**
  String resendEmailIn(String time);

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

  /// Form field error.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorFieldRequired;

  /// Form field error.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorEmailInvalid;

  /// Form field error: the password is too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String errorPasswordShort(int count);

  /// Form field error on Confirm password.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get errorPasswordsDontMatch;

  /// Login error.
  ///
  /// In en, this message translates to:
  /// **'This email address is not valid.'**
  String get authErrorInvalidEmail;

  /// Login error: never says which one is wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authErrorWrongCredentials;

  /// Sign up error.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authErrorEmailInUse;

  /// Sign up error.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Try a longer one.'**
  String get authErrorWeakPassword;

  /// Login error.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check it and try again.'**
  String get authErrorNetwork;

  /// Login error.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authErrorTooManyRequests;

  /// Error before a sensitive action such as deleting the account.
  ///
  /// In en, this message translates to:
  /// **'For your security, log in again and retry.'**
  String get authErrorRequiresRecentLogin;

  /// Any other login error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get authErrorUnknown;

  /// The brand name shown as the logo on the splash and Login screens. Read out by screen readers.
  ///
  /// In en, this message translates to:
  /// **'3addad'**
  String get brandName;

  /// Login screen title.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// Login screen, under the title.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your car\'s maintenance.'**
  String get loginSubtitle;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get fieldName;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// Hint inside the empty Email field. Keep it as an example address.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get fieldConfirmPassword;

  /// Helper text under the Password field on Sign up: what a password may contain.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} English characters with A-Z, a-z, 0-9 and a symbol like !@#\$%.'**
  String passwordHelper(int min, int max);

  /// Form field error: the password is too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most {count} characters.'**
  String errorPasswordLong(int count);

  /// Form field error on Sign up: the password has Arabic or other non-English characters.
  ///
  /// In en, this message translates to:
  /// **'Use English letters, numbers, symbols and spaces only.'**
  String get errorPasswordCharacters;

  /// Form field error on Sign up: the password is missing one of the four required kinds of character.
  ///
  /// In en, this message translates to:
  /// **'Use at least one uppercase letter, lowercase letter, number and symbol.'**
  String get errorPasswordMix;

  /// Form field error on Sign up: the password is on the list of common leaked passwords.
  ///
  /// In en, this message translates to:
  /// **'This password is too common. Choose another one.'**
  String get errorPasswordCommon;

  /// Form field error on Sign up: the password is one character repeated, like aaaaaaaa.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use one character repeated.'**
  String get errorPasswordRepeated;

  /// Form field error on Sign up: the password is a straight run of letters or digits.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use a simple sequence like abcdefgh or 12345678.'**
  String get errorPasswordSequence;

  /// Form field error on Sign up: the password contains the part of the email before the @.
  ///
  /// In en, this message translates to:
  /// **'Don\'t put your email name in the password.'**
  String get errorPasswordHasEmail;

  /// Label of the strength meter under the Password field on Sign up.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get passwordStrengthLabel;

  /// Strength meter level.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// Strength meter level.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// Strength meter level.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordStrengthGood;

  /// Strength meter level.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// Above the checklist of required character kinds under the strength meter. All four are required.
  ///
  /// In en, this message translates to:
  /// **'Must include:'**
  String get passwordMixTip;

  /// Required character kind in the checklist under the strength meter.
  ///
  /// In en, this message translates to:
  /// **'Uppercase A-Z'**
  String get passwordMixUppercase;

  /// Required character kind in the checklist under the strength meter.
  ///
  /// In en, this message translates to:
  /// **'Lowercase a-z'**
  String get passwordMixLowercase;

  /// Required character kind in the checklist under the strength meter.
  ///
  /// In en, this message translates to:
  /// **'Number 0-9'**
  String get passwordMixNumber;

  /// Required character kind in the checklist under the strength meter. Spaces count too.
  ///
  /// In en, this message translates to:
  /// **'Symbol !@#'**
  String get passwordMixSymbol;

  /// Tip under the strength meter while the password is shorter than the strong length.
  ///
  /// In en, this message translates to:
  /// **'Tip: {count} or more characters makes it stronger.'**
  String passwordLongerTip(int count);

  /// Tooltip of the eye button in a password field.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip of the eye button in a password field.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// Link on the Login screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// Login screen, before the Create account link.
  ///
  /// In en, this message translates to:
  /// **'New to 3addad?'**
  String get noAccountPrompt;

  /// Link on the Login screen.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountLink;

  /// Sign up screen title.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// Sign up screen, under the title.
  ///
  /// In en, this message translates to:
  /// **'Then add your first car.'**
  String get signUpSubtitle;

  /// Button on the Sign up screen.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpButton;

  /// Sign up screen, before the Log in link.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// Link on the Sign up screen.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginLink;

  /// Forgot password screen title.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotPasswordTitle;

  /// Forgot password screen, under the title.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to set a new password.'**
  String get forgotPasswordMessage;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkButton;

  /// Toast after asking for a reset link, whether or not the account exists.
  ///
  /// In en, this message translates to:
  /// **'Link sent. Check your email.'**
  String get resetLinkSent;

  /// Forgot password screen, after a link was sent.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get the email? Check your spam folder.'**
  String get resetSpamHint;

  /// Disabled button while the user waits before asking for another link.
  ///
  /// In en, this message translates to:
  /// **'Resend link in {time}'**
  String resendLinkIn(String time);

  /// Button: sends the reset link again.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get resendLink;

  /// Car form title when adding a car.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get carFormAddTitle;

  /// Car form title when editing a car.
  ///
  /// In en, this message translates to:
  /// **'Edit car'**
  String get carFormEditTitle;

  /// Car form, under the title.
  ///
  /// In en, this message translates to:
  /// **'3addad uses these to tell you when each part is due.'**
  String get carFormIntro;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Car name and model'**
  String get fieldCarName;

  /// Text field label.
  ///
  /// In en, this message translates to:
  /// **'Current odometer (km)'**
  String get fieldOdometer;

  /// Text field label. Optional.
  ///
  /// In en, this message translates to:
  /// **'Average km per week (optional)'**
  String get fieldWeeklyKm;

  /// Helper under Average km per week.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if you don\'t know. Reminders still work by km; with it, they also show a date.'**
  String get weeklyKmHelper;

  /// Helper under the read-only odometer when editing a car.
  ///
  /// In en, this message translates to:
  /// **'Changes only when you save a new reading.'**
  String get odometerReadOnlyHelper;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save car'**
  String get saveCarButton;

  /// Tooltip of the iOS check button in a form's top bar.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveTooltip;

  /// Toast after saving a car.
  ///
  /// In en, this message translates to:
  /// **'Car saved'**
  String get carSaved;

  /// Form field error.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of km.'**
  String get errorWholeKm;

  /// Form field error on the odometer.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 999,999 km.'**
  String get errorOdometerRange;

  /// Form field error on Average km per week.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 5,000 km.'**
  String get errorWeeklyKmRange;

  /// Car list and car switcher title.
  ///
  /// In en, this message translates to:
  /// **'My cars'**
  String get myCarsTitle;

  /// A distance. km is already formatted, for example 52,340.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// Tooltip of the edit button on a car row.
  ///
  /// In en, this message translates to:
  /// **'Edit car'**
  String get editCarTooltip;

  /// Tooltip of the delete button on a car row.
  ///
  /// In en, this message translates to:
  /// **'Delete car'**
  String get deleteCarTooltip;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCarTitle(String name);

  /// Confirm dialog body when deleting a car.
  ///
  /// In en, this message translates to:
  /// **'Its parts, readings and repairs are deleted too. This can\'t be undone.'**
  String get deleteCarMessage;

  /// Destructive button in a confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// Toast after deleting a car.
  ///
  /// In en, this message translates to:
  /// **'Car deleted'**
  String get carDeleted;

  /// Error after a failed delete.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the car. Try again.'**
  String get carDeleteFailed;

  /// Tooltip of the car switcher button.
  ///
  /// In en, this message translates to:
  /// **'Switch car'**
  String get switchCarTooltip;

  /// Car switcher: opens My cars to edit or delete cars.
  ///
  /// In en, this message translates to:
  /// **'Edit cars'**
  String get manageCars;

  /// Screen reader label of the check on the selected car.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedCar;

  /// Title of the More tab's screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// More: under the user's name.
  ///
  /// In en, this message translates to:
  /// **'Your name and email'**
  String get profileSubtitle;

  /// Dialog title for changing the profile name.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get editNameTitle;

  /// More: number of cars under My cars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cars} =1{1 car} other{{count} cars}}'**
  String carsCount(int count);

  /// More: the selected car's average km per week.
  ///
  /// In en, this message translates to:
  /// **'Km per week'**
  String get weeklyKmTitle;

  /// A setting the user has not filled in.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// More: language setting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Language option, always written in English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// Language option, always written in Arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageNameAr;

  /// More: notifications switch.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// More: under Notifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders before parts are due'**
  String get notificationsSubtitle;

  /// More: under Notifications when the phone blocks them.
  ///
  /// In en, this message translates to:
  /// **'Off in your phone\'s settings'**
  String get notificationsBlocked;

  /// Dialog title when the phone blocks notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsBlockedTitle;

  /// Dialog body when the phone blocks notifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for 3addad in your phone\'s settings to get reminders.'**
  String get notificationsBlockedMessage;

  /// Button: opens the app's page in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettingsButton;

  /// Toast after the user refuses the notification prompt.
  ///
  /// In en, this message translates to:
  /// **'Notifications stay off.'**
  String get notificationsDenied;

  /// More: About row.
  ///
  /// In en, this message translates to:
  /// **'About 3addad'**
  String get aboutTitle;

  /// About dialog: the app version under the logo.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// About dialog body.
  ///
  /// In en, this message translates to:
  /// **'Tracks your car\'s maintenance by kilometres and reminds you before each part is due.'**
  String get aboutDescription;

  /// The 3addad tagline under the logo on the splash screen and in About.
  ///
  /// In en, this message translates to:
  /// **'Every kilometre, counted.'**
  String get brandTagline;

  /// More: log out row.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutTitle;

  /// Error after a failed logout.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log out. Try again.'**
  String get logoutFailed;

  /// Button in a small edit dialog.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// Home: the selected car's km per week, under its name.
  ///
  /// In en, this message translates to:
  /// **'{km} km a week'**
  String weeklyKmLine(String km);

  /// Home: small caption on the odometer card.
  ///
  /// In en, this message translates to:
  /// **'ODOMETER'**
  String get odometerCaption;

  /// Home: the last odometer reading was today.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get updatedToday;

  /// Home: the last odometer reading was yesterday.
  ///
  /// In en, this message translates to:
  /// **'Updated yesterday'**
  String get updatedYesterday;

  /// Home: date of the last odometer reading.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// Home: where the odometer probably is now, from km per week. km is already formatted and rounded to 100.
  ///
  /// In en, this message translates to:
  /// **'About {km} km now (estimated)'**
  String estimatedOdometer(String km);

  /// Home: button that opens the odometer camera.
  ///
  /// In en, this message translates to:
  /// **'Scan odometer'**
  String get scanOdometer;

  /// Home: card with the most urgent part reminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingTitle;

  /// Home: the car has no parts to remind about.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noRemindersTitle;

  /// Home: how to get reminders.
  ///
  /// In en, this message translates to:
  /// **'Add the parts you track in Maintenance.'**
  String get noRemindersMessage;

  /// Home: card with the car's newest repair.
  ///
  /// In en, this message translates to:
  /// **'Last repair'**
  String get lastRepairTitle;

  /// Home: a repair's date and odometer.
  ///
  /// In en, this message translates to:
  /// **'{date} · {km} km'**
  String repairDateKm(String date, String km);

  /// Reminder text when the km limit comes first.
  ///
  /// In en, this message translates to:
  /// **'Due in about {days, plural, =1{1 day} other{{days} days}} ({km} km left)'**
  String reminderDueInDaysKm(int days, String km);

  /// Reminder text when the km limit comes first and km per week is not set.
  ///
  /// In en, this message translates to:
  /// **'{km} km left'**
  String reminderKmLeft(String km);

  /// Reminder text when the time limit comes first.
  ///
  /// In en, this message translates to:
  /// **'Due in {days, plural, =1{1 day} other{{days} days}} (time limit)'**
  String reminderDueInDaysTime(int days);

  /// Reminder text when the km limit has passed.
  ///
  /// In en, this message translates to:
  /// **'Due now ({km} km over)'**
  String reminderDueNowKm(String km);

  /// Reminder text when the time limit has passed.
  ///
  /// In en, this message translates to:
  /// **'Due now (time limit passed)'**
  String get reminderDueNowTime;

  /// Home: a stream failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load everything. Check your connection.'**
  String get homeLoadFailed;

  /// More row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// Delete account screen.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account for good. It can\'t be undone.'**
  String get deleteAccountWarning;

  /// Delete account screen: what is deleted.
  ///
  /// In en, this message translates to:
  /// **'Your profile, all your cars with their parts, readings and repairs, your custom categories and your shops are deleted, then your login is removed.'**
  String get deleteAccountWhat;

  /// Delete account: field label.
  ///
  /// In en, this message translates to:
  /// **'Type the phrase to confirm'**
  String get deleteAccountPhraseLabel;

  /// Delete account: the phrase to type.
  ///
  /// In en, this message translates to:
  /// **'Type: {phrase}'**
  String deleteAccountPhraseHelper(String phrase);

  /// Delete account: the phrase does not match.
  ///
  /// In en, this message translates to:
  /// **'Type the phrase exactly as shown.'**
  String get errorDeletePhrase;

  /// Delete account: the red button.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// Delete account error.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Nothing was deleted.'**
  String get deleteAccountWrongPassword;

  /// Delete account error: no connection.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your data. Check your internet and try again.'**
  String get deleteAccountOffline;

  /// Delete account error.
  ///
  /// In en, this message translates to:
  /// **'Your data was deleted, but the login couldn\'t be removed. Try again.'**
  String get deleteAccountLoginFailed;

  /// Toast after deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteAccountDone;

  /// More row and dialog title.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// Change password dialog.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a link to {email}. Open it to set a new password.'**
  String changePasswordMessage(String email);

  /// Change password dialog button.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get changePasswordSend;

  /// Toast after sending the change password link.
  ///
  /// In en, this message translates to:
  /// **'Link sent to {email}. Check your email.'**
  String changePasswordSent(String email);

  /// Toast when the change password link failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the link. Check your internet and try again.'**
  String get changePasswordFailed;

  /// Form field error: the text is too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most {count} characters.'**
  String errorTooLong(int count);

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

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Allow camera access in Settings to take a photo.'**
  String get cameraPermissionDenied;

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

  /// Notification title, monthly while no car's odometer has been updated for a month.
  ///
  /// In en, this message translates to:
  /// **'Update your odometer'**
  String get readingReminderTitle;

  /// Notification text under readingReminderTitle. It repeats every month, so it says 'over a month'.
  ///
  /// In en, this message translates to:
  /// **'It\'s been over a month since you updated your odometer. Scan it to keep your reminders accurate.'**
  String get readingReminderBody;

  /// Scan: the line under the title.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the odometer. The photo stays on your phone; only the number is saved.'**
  String get scanIntro;

  /// Scan: caption above the car's current odometer.
  ///
  /// In en, this message translates to:
  /// **'Current reading'**
  String get scanCurrentReading;

  /// Confirm screen title when there is no photo (Type it manually).
  ///
  /// In en, this message translates to:
  /// **'Enter reading'**
  String get manualReadingTitle;

  /// Confirm screen: the line under the title, with a photo.
  ///
  /// In en, this message translates to:
  /// **'Check the number we read and correct it if needed.'**
  String get confirmReadingIntro;

  /// Confirm screen: the line under the title, without a photo.
  ///
  /// In en, this message translates to:
  /// **'Type the number on your odometer.'**
  String get manualReadingIntro;

  /// Confirm screen: the main button.
  ///
  /// In en, this message translates to:
  /// **'Save reading'**
  String get saveReadingButton;

  /// Confirm screen: helper under the reading field.
  ///
  /// In en, this message translates to:
  /// **'Current: {km} km'**
  String readingCurrentHelper(String km);

  /// Confirm screen: the reading is lower than the car's odometer.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be lower than the current reading ({km} km).'**
  String readingLowerThan(String km);

  /// Shop form title when adding.
  ///
  /// In en, this message translates to:
  /// **'Add shop'**
  String get shopFormAddTitle;

  /// Shop form title when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit shop'**
  String get shopFormEditTitle;

  /// Shop form: name field.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopFieldName;

  /// Shop form: Maps link field.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link (optional)'**
  String get shopFieldMapsUrl;

  /// Shop form: help under the Maps link field.
  ///
  /// In en, this message translates to:
  /// **'In Google Maps, tap Share, copy the link and paste it here.'**
  String get shopMapsUrlHelper;

  /// Shop form: title of the category tick boxes.
  ///
  /// In en, this message translates to:
  /// **'What does this shop work on?'**
  String get shopFieldWorksOn;

  /// Shop form: the custom categories failed to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your custom categories. You can still save the shop.'**
  String get shopWorksOnLoadError;

  /// Shop form: save button.
  ///
  /// In en, this message translates to:
  /// **'Save shop'**
  String get shopFormSave;

  /// Toast after saving a shop.
  ///
  /// In en, this message translates to:
  /// **'Shop saved'**
  String get shopSaved;

  /// Shop form error: empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter the shop\'s name.'**
  String get shopErrorNameEmpty;

  /// Shop form error: the Maps link is not a link.
  ///
  /// In en, this message translates to:
  /// **'Enter a full link that starts with https://'**
  String get shopErrorMapsUrlInvalid;

  /// Shop form: delete row.
  ///
  /// In en, this message translates to:
  /// **'Delete shop'**
  String get deleteShopButton;

  /// Delete shop dialog title. name: the shop's name.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteShopTitle(String name);

  /// Delete shop dialog message.
  ///
  /// In en, this message translates to:
  /// **'Repairs done at this shop stay saved, but won\'t show its name. This can\'t be undone.'**
  String get deleteShopMessage;

  /// Delete shop dialog: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteShopConfirm;

  /// Toast after deleting a shop.
  ///
  /// In en, this message translates to:
  /// **'Shop deleted'**
  String get shopDeleted;

  /// Unit after a cost field: Egyptian pounds.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get unitEgp;

  /// Repair form title when adding.
  ///
  /// In en, this message translates to:
  /// **'Add repair'**
  String get repairFormAddTitle;

  /// Repair form title when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit repair'**
  String get repairFormEditTitle;

  /// Repair form: title field, e.g. Brake pads.
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get repairFieldTitle;

  /// Repair form: category picker.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get repairFieldCategory;

  /// Repair form: shop picker.
  ///
  /// In en, this message translates to:
  /// **'Shop (optional)'**
  String get repairFieldShop;

  /// Repair form: shop picker option for no shop.
  ///
  /// In en, this message translates to:
  /// **'No shop'**
  String get repairNoShop;

  /// Repair form: date picker.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get repairFieldDate;

  /// Repair form: odometer when the repair was done.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get repairFieldOdometer;

  /// Repair form: help under the odometer. km: the car's current odometer, formatted.
  ///
  /// In en, this message translates to:
  /// **'The car is at {km} km now.'**
  String repairOdometerHelper(String km);

  /// Repair form: cost field.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get repairFieldCost;

  /// Repair form: notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get repairFieldNotes;

  /// Repair form: save button.
  ///
  /// In en, this message translates to:
  /// **'Save repair'**
  String get repairFormSave;

  /// Toast after saving a repair.
  ///
  /// In en, this message translates to:
  /// **'Repair saved'**
  String get repairSaved;

  /// Repair form error: empty title.
  ///
  /// In en, this message translates to:
  /// **'Write what was done.'**
  String get repairErrorTitleEmpty;

  /// Repair form error: no category.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get repairErrorCategoryMissing;

  /// Repair form error: no date.
  ///
  /// In en, this message translates to:
  /// **'Choose the date.'**
  String get repairErrorDateMissing;

  /// Repair form error: no odometer.
  ///
  /// In en, this message translates to:
  /// **'Enter the odometer.'**
  String get repairErrorOdometerMissing;

  /// Repair form error: the odometer is not a whole number.
  ///
  /// In en, this message translates to:
  /// **'Enter whole kilometres, digits only.'**
  String get repairErrorOdometerInvalid;

  /// Repair form error: no cost.
  ///
  /// In en, this message translates to:
  /// **'Enter the cost.'**
  String get repairErrorCostMissing;

  /// Repair form error: the cost is not an amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 250 or 1250.50.'**
  String get repairErrorCostInvalid;

  /// Repair form: delete row.
  ///
  /// In en, this message translates to:
  /// **'Delete repair'**
  String get deleteRepairButton;

  /// Delete repair dialog title. title: the repair's title.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String deleteRepairTitle(String title);

  /// Delete repair dialog message.
  ///
  /// In en, this message translates to:
  /// **'This repair and its cost are removed. This can\'t be undone.'**
  String get deleteRepairMessage;

  /// Delete repair dialog: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteRepairConfirm;

  /// Toast after deleting a repair.
  ///
  /// In en, this message translates to:
  /// **'Repair deleted'**
  String get repairDeleted;

  /// Repairs: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load repairs'**
  String get repairsLoadErrorTitle;

  /// Repairs: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get repairsLoadErrorMessage;

  /// Repairs tab: card with the total cost of the repairs shown.
  ///
  /// In en, this message translates to:
  /// **'Total repair cost'**
  String get repairsTotalTitle;

  /// Repairs tab: card with this year's cost of the repairs shown.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get repairsThisYearTitle;

  /// Repairs tab: number of repairs under a total.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No repairs} =1{1 repair} other{{count} repairs}}'**
  String repairsCount(int count);

  /// Repairs tab: search field.
  ///
  /// In en, this message translates to:
  /// **'Search by title or shop'**
  String get repairsSearchLabel;

  /// Repairs tab: button and sheet title for date, cost and shop filters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get repairsMoreFilters;

  /// Repairs tab: More filters button when some are set. count: how many, formatted.
  ///
  /// In en, this message translates to:
  /// **'More filters ({count})'**
  String repairsMoreFiltersCount(String count);

  /// Repairs tab: clears the search and every filter.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get repairsClearFilters;

  /// Repairs tab: the search and filters match nothing.
  ///
  /// In en, this message translates to:
  /// **'No matching repairs'**
  String get repairsNoMatchTitle;

  /// Repairs tab: the search and filters match nothing.
  ///
  /// In en, this message translates to:
  /// **'Try another search or clear the filters.'**
  String get repairsNoMatchMessage;

  /// More filters: date range field.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get repairsFilterDateRange;

  /// More filters: chosen date range. from, to: formatted dates.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String repairsDateRangeValue(String from, String to);

  /// More filters: lowest cost.
  ///
  /// In en, this message translates to:
  /// **'Min cost'**
  String get repairsFilterMinCost;

  /// More filters: highest cost.
  ///
  /// In en, this message translates to:
  /// **'Max cost'**
  String get repairsFilterMaxCost;

  /// More filters error: the cost range is reversed.
  ///
  /// In en, this message translates to:
  /// **'Min can\'t be above max.'**
  String get repairsCostRangeInvalid;

  /// More filters: shop field.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get repairsFilterShop;

  /// More filters: no shop filter.
  ///
  /// In en, this message translates to:
  /// **'Any shop'**
  String get repairsFilterAnyShop;

  /// More filters: apply button.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get repairsApplyFilters;

  /// More filters: clears the date, cost and shop filters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get repairsResetFilters;

  /// Shops tab: button that opens the shop's Google Maps link.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get shopOpenMaps;

  /// Toast when the Maps link can't be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the Maps link.'**
  String get shopMapsFailed;

  /// Shops tab: a shop with no ticked categories.
  ///
  /// In en, this message translates to:
  /// **'No categories chosen'**
  String get shopWorksOnNothing;

  /// Separator between category names on a shop card.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get shopWorksOnSeparator;

  /// Shops tab: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load shops'**
  String get shopsLoadErrorTitle;

  /// Repairs tab: expandable card with spending charts.
  ///
  /// In en, this message translates to:
  /// **'Spending insights'**
  String get insightsTitle;

  /// Spending insights subtitle. amount: total of the filtered repairs, formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} for the repairs shown'**
  String insightsSubtitle(String amount);

  /// Spending insights: chart by month.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get insightsByMonth;

  /// Spending insights: chart by category.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get insightsByCategory;

  /// Spending insights: chart by shop.
  ///
  /// In en, this message translates to:
  /// **'By shop'**
  String get insightsByShop;

  /// Spending insights: a chart's total. amount: formatted EGP.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}'**
  String insightsTotal(String amount);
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
