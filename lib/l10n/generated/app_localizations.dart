import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('ar'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('pt', 'PT'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
  ];

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @yourMoment.
  ///
  /// In en, this message translates to:
  /// **'Your moment'**
  String get yourMoment;

  /// No description provided for @emptyFeed.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get emptyFeed;

  /// No description provided for @emptyFeedInfo.
  ///
  /// In en, this message translates to:
  /// **'Cars shared by the community will appear here.'**
  String get emptyFeedInfo;

  /// No description provided for @feedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the feed.'**
  String get feedError;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get enterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @shortPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get shortPassword;

  /// No description provided for @mixedPassword.
  ///
  /// In en, this message translates to:
  /// **'Include letters and numbers in your password.'**
  String get mixedPassword;

  /// No description provided for @invalidUsername.
  ///
  /// In en, this message translates to:
  /// **'Use 3–24 characters: Latin letters, numbers, periods or underscores.'**
  String get invalidUsername;

  /// No description provided for @browserSignIn.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in in your browser.'**
  String get browserSignIn;

  /// No description provided for @browserSignup.
  ///
  /// In en, this message translates to:
  /// **'Finish signing up in your browser.'**
  String get browserSignup;

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'Confirmation email sent'**
  String get emailSent;

  /// No description provided for @activateEmail.
  ///
  /// In en, this message translates to:
  /// **'Open the email sent to {email} and follow the link to activate your RareGister account.'**
  String activateEmail(String email);

  /// No description provided for @recoverHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to receive a recovery link.'**
  String get recoverHelp;

  /// No description provided for @recoverySent.
  ///
  /// In en, this message translates to:
  /// **'If the account exists, we’ll send a link. Check your inbox, spam and promotions folders; delivery may take a few minutes.'**
  String get recoverySent;

  /// No description provided for @resetHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password to finish recovering your account.'**
  String get resetHelp;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordUpdated;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @likeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} like} other{{count} likes}}'**
  String likeCount(int count);

  /// No description provided for @viewComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{View {count} comment} other{View {count} comments}}'**
  String viewComments(int count);

  /// No description provided for @hub.
  ///
  /// In en, this message translates to:
  /// **'RareGister hub'**
  String get hub;

  /// No description provided for @hubInfo.
  ///
  /// In en, this message translates to:
  /// **'News, quick guide and app status.'**
  String get hubInfo;

  /// No description provided for @eventInfo.
  ///
  /// In en, this message translates to:
  /// **'Create and discover car meets.'**
  String get eventInfo;

  /// No description provided for @adsBoosts.
  ///
  /// In en, this message translates to:
  /// **'Ads and boosts'**
  String get adsBoosts;

  /// No description provided for @freeNow.
  ///
  /// In en, this message translates to:
  /// **'Currently free.'**
  String get freeNow;

  /// No description provided for @adminInfo.
  ///
  /// In en, this message translates to:
  /// **'App status, shortcuts and moderation.'**
  String get adminInfo;

  /// No description provided for @monthlyInfo.
  ///
  /// In en, this message translates to:
  /// **'Most-liked cars this month and last month.'**
  String get monthlyInfo;

  /// No description provided for @darkOn.
  ///
  /// In en, this message translates to:
  /// **'Dark mode is on.'**
  String get darkOn;

  /// No description provided for @lightOn.
  ///
  /// In en, this message translates to:
  /// **'Light mode is on.'**
  String get lightOn;

  /// No description provided for @approxOnly.
  ///
  /// In en, this message translates to:
  /// **'Only approximate locations are saved.'**
  String get approxOnly;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Optional location is off by default.'**
  String get locationOff;

  /// No description provided for @alertsOn.
  ///
  /// In en, this message translates to:
  /// **'Alerts for likes, comments, followers and messages are on.'**
  String get alertsOn;

  /// No description provided for @alertsOff.
  ///
  /// In en, this message translates to:
  /// **'Alerts are off on this device.'**
  String get alertsOff;

  /// No description provided for @deleteAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Requires an Edge Function or secure backend. See the README.'**
  String get deleteAccountInfo;

  /// No description provided for @classicCar.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get classicCar;

  /// No description provided for @sportsCar.
  ///
  /// In en, this message translates to:
  /// **'Sports car'**
  String get sportsCar;

  /// No description provided for @supercar.
  ///
  /// In en, this message translates to:
  /// **'Supercar'**
  String get supercar;

  /// No description provided for @hypercar.
  ///
  /// In en, this message translates to:
  /// **'Hypercar'**
  String get hypercar;

  /// No description provided for @luxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get luxury;

  /// No description provided for @modified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get modified;

  /// No description provided for @prototype.
  ///
  /// In en, this message translates to:
  /// **'Prototype'**
  String get prototype;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @common.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get common;

  /// No description provided for @uncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get uncommon;

  /// No description provided for @rare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get rare;

  /// No description provided for @veryRare.
  ///
  /// In en, this message translates to:
  /// **'Very rare'**
  String get veryRare;

  /// No description provided for @legendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get legendary;

  /// No description provided for @newLike.
  ///
  /// In en, this message translates to:
  /// **'New like'**
  String get newLike;

  /// No description provided for @newComment.
  ///
  /// In en, this message translates to:
  /// **'New comment'**
  String get newComment;

  /// No description provided for @newFollower.
  ///
  /// In en, this message translates to:
  /// **'New follower'**
  String get newFollower;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @likedPost.
  ///
  /// In en, this message translates to:
  /// **'{actor} liked your post.'**
  String likedPost(String actor);

  /// No description provided for @commentedPost.
  ///
  /// In en, this message translates to:
  /// **'{actor} commented on your post.'**
  String commentedPost(String actor);

  /// No description provided for @startedFollowing.
  ///
  /// In en, this message translates to:
  /// **'{actor} started following you.'**
  String startedFollowing(String actor);

  /// No description provided for @make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get make;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @rarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get rarity;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @optionalYear.
  ///
  /// In en, this message translates to:
  /// **'Year (optional)'**
  String get optionalYear;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @optionalCity.
  ///
  /// In en, this message translates to:
  /// **'City (optional)'**
  String get optionalCity;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State or region'**
  String get state;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @sightingDate.
  ///
  /// In en, this message translates to:
  /// **'Date spotted'**
  String get sightingDate;

  /// No description provided for @approxLocation.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get approxLocation;

  /// No description provided for @recover.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get recover;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @alreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyAccount;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get createProfile;

  /// No description provided for @confirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get confirmEmail;

  /// No description provided for @backLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backLogin;

  /// No description provided for @editEmail.
  ///
  /// In en, this message translates to:
  /// **'Correct email address'**
  String get editEmail;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @monthlyHighlights.
  ///
  /// In en, this message translates to:
  /// **'Monthly highlights'**
  String get monthlyHighlights;

  /// No description provided for @ads.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get ads;

  /// No description provided for @adminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get adminPanel;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear image cache'**
  String get clearCache;

  /// No description provided for @deviceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Device notifications'**
  String get deviceAlerts;

  /// No description provided for @locationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Location privacy'**
  String get locationPrivacy;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get systemLanguage;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your preference.'**
  String get saveFailed;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get publish;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved posts'**
  String get saved;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkMode;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgot;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @continueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueApple;

  /// No description provided for @garage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your rare car garage'**
  String get garage;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Rare cars, real sightings'**
  String get tagline;

  /// No description provided for @intro.
  ///
  /// In en, this message translates to:
  /// **'Log sightings, discover rare cars and share the ones worth remembering.'**
  String get intro;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @readAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get readAll;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noAlerts;

  /// No description provided for @alertError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get alertError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'it',
        'ja',
        'ko',
        'nl',
        'pl',
        'pt',
        'ru',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
