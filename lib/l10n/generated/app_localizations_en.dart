// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get nearby => 'Nearby';

  @override
  String get yourMoment => 'Your moment';

  @override
  String get emptyFeed => 'No posts yet';

  @override
  String get emptyFeedInfo => 'Cars shared by the community will appear here.';

  @override
  String get feedError => 'Could not load the feed.';

  @override
  String get enterEmail => 'Enter your email address.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get shortPassword => 'Use at least 8 characters.';

  @override
  String get mixedPassword => 'Include letters and numbers in your password.';

  @override
  String get invalidUsername =>
      'Use 3–24 characters: Latin letters, numbers, periods or underscores.';

  @override
  String get browserSignIn => 'Finish signing in in your browser.';

  @override
  String get browserSignup => 'Finish signing up in your browser.';

  @override
  String get emailSent => 'Confirmation email sent';

  @override
  String activateEmail(String email) {
    return 'Open the email sent to $email and follow the link to activate your RareGister account.';
  }

  @override
  String get recoverHelp =>
      'Enter your account email to receive a recovery link.';

  @override
  String get recoverySent =>
      'If the account exists, we’ll send a link. Check your inbox, spam and promotions folders; delivery may take a few minutes.';

  @override
  String get resetHelp =>
      'Enter a new password to finish recovering your account.';

  @override
  String get passwordUpdated => 'Password updated.';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString likes',
      one: '$countString like',
    );
    return '$_temp0';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View $countString comments',
      one: 'View $countString comment',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'RareGister hub';

  @override
  String get hubInfo => 'News, quick guide and app status.';

  @override
  String get eventInfo => 'Create and discover car meets.';

  @override
  String get adsBoosts => 'Ads and boosts';

  @override
  String get freeNow => 'Currently free.';

  @override
  String get adminInfo => 'App status, shortcuts and moderation.';

  @override
  String get monthlyInfo => 'Most-liked cars this month and last month.';

  @override
  String get darkOn => 'Dark mode is on.';

  @override
  String get lightOn => 'Light mode is on.';

  @override
  String get approxOnly => 'Only approximate locations are saved.';

  @override
  String get locationOff => 'Optional location is off by default.';

  @override
  String get alertsOn =>
      'Alerts for likes, comments, followers and messages are on.';

  @override
  String get alertsOff => 'Alerts are off on this device.';

  @override
  String get deleteAccountInfo =>
      'Requires an Edge Function or secure backend. See the README.';

  @override
  String get classicCar => 'Classic';

  @override
  String get sportsCar => 'Sports car';

  @override
  String get supercar => 'Supercar';

  @override
  String get hypercar => 'Hypercar';

  @override
  String get luxury => 'Luxury';

  @override
  String get modified => 'Modified';

  @override
  String get prototype => 'Prototype';

  @override
  String get other => 'Other';

  @override
  String get common => 'Common';

  @override
  String get uncommon => 'Uncommon';

  @override
  String get rare => 'Rare';

  @override
  String get veryRare => 'Very rare';

  @override
  String get legendary => 'Legendary';

  @override
  String get newLike => 'New like';

  @override
  String get newComment => 'New comment';

  @override
  String get newFollower => 'New follower';

  @override
  String get newMessage => 'New message';

  @override
  String likedPost(String actor) {
    return '$actor liked your post.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor commented on your post.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor started following you.';
  }

  @override
  String get make => 'Make';

  @override
  String get model => 'Model';

  @override
  String get category => 'Category';

  @override
  String get rarity => 'Rarity';

  @override
  String get description => 'Description';

  @override
  String get optionalYear => 'Year (optional)';

  @override
  String get city => 'City';

  @override
  String get optionalCity => 'City (optional)';

  @override
  String get state => 'State or region';

  @override
  String get bio => 'Bio';

  @override
  String get name => 'Name';

  @override
  String get message => 'Message';

  @override
  String get messages => 'Messages';

  @override
  String get followers => 'Followers';

  @override
  String get following => 'Following';

  @override
  String get badges => 'Badges';

  @override
  String get posts => 'Posts';

  @override
  String get post => 'Post';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get remove => 'Remove';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get reply => 'Reply';

  @override
  String get report => 'Report';

  @override
  String get share => 'Share';

  @override
  String get send => 'Send';

  @override
  String get camera => 'Camera';

  @override
  String get photo => 'Photo';

  @override
  String get photos => 'Photos';

  @override
  String get video => 'Video';

  @override
  String get file => 'File';

  @override
  String get sightingDate => 'Date spotted';

  @override
  String get approxLocation => 'Approximate location';

  @override
  String get recover => 'Reset password';

  @override
  String get newPassword => 'New password';

  @override
  String get savePassword => 'Save password';

  @override
  String get sendLink => 'Send link';

  @override
  String get alreadyAccount => 'I already have an account';

  @override
  String get createProfile => 'Create your profile';

  @override
  String get confirmEmail => 'Confirm your email';

  @override
  String get backLogin => 'Back to sign in';

  @override
  String get editEmail => 'Correct email address';

  @override
  String get highlights => 'Highlights';

  @override
  String get monthlyHighlights => 'Monthly highlights';

  @override
  String get ads => 'Ads';

  @override
  String get adminPanel => 'Admin panel';

  @override
  String get clearCache => 'Clear image cache';

  @override
  String get deviceAlerts => 'Device notifications';

  @override
  String get locationPrivacy => 'Location privacy';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Use device language';

  @override
  String get confirm => 'Confirm';

  @override
  String get saveFailed => 'Could not save your preference.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Explore';

  @override
  String get publish => 'Post';

  @override
  String get map => 'Map';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get saved => 'Saved posts';

  @override
  String get events => 'Events';

  @override
  String get darkMode => 'Dark theme';

  @override
  String get terms => 'Terms of use';

  @override
  String get privacy => 'Privacy policy';

  @override
  String get logout => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get password => 'Password';

  @override
  String get email => 'Email';

  @override
  String get username => 'Username';

  @override
  String get displayName => 'Display name';

  @override
  String get forgot => 'Forgot password?';

  @override
  String get or => 'or';

  @override
  String get back => 'Back';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get continueApple => 'Continue with Apple';

  @override
  String get garage => 'Sign in to your rare car garage';

  @override
  String get tagline => 'Rare cars, real sightings';

  @override
  String get intro =>
      'Log sightings, discover rare cars and share the ones worth remembering.';

  @override
  String get retry => 'Try again';

  @override
  String get notifications => 'Notifications';

  @override
  String get readAll => 'Mark all as read';

  @override
  String get noAlerts => 'No notifications yet.';

  @override
  String get alertError => 'Could not load notifications.';
}
