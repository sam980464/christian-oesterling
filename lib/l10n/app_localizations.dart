import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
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
    Locale('de'),
    Locale('en'),
  ];

  /// Brand/product name shown as the big header
  ///
  /// In en, this message translates to:
  /// **'MusicMarket'**
  String get appTitle;

  /// Short 3-word subtitle under the title
  ///
  /// In en, this message translates to:
  /// **'simple, fast, convenient'**
  String get tagline;

  /// Short paragraph describing the product
  ///
  /// In en, this message translates to:
  /// **'Your platform for the perfect music match. Connect with playlist curators and influencers.'**
  String get landingDescription;

  /// Bullet point 1
  ///
  /// In en, this message translates to:
  /// **'Offer your songs to playlist curators'**
  String get bulletOfferSongs;

  /// Bullet point 2
  ///
  /// In en, this message translates to:
  /// **'Find playlists for your song'**
  String get bulletFindPlaylists;

  /// Bullet point 3
  ///
  /// In en, this message translates to:
  /// **'Find influencers with audience reach'**
  String get bulletFindInfluencers;

  /// Primary CTA button text
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get ctaStartNow;

  /// Prefix text before signup link
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get footerNewHere;

  /// Clickable signup link text
  ///
  /// In en, this message translates to:
  /// **'Create a free account'**
  String get footerCreateAccount;

  /// Login card title
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Email field hint
  ///
  /// In en, this message translates to:
  /// **'example@mail.com'**
  String get emailHint;

  /// Validation: email required
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// Validation: email invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get emailInvalid;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Validation: password required
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// Validation: password min length
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginCta;

  /// Snackbar after successful login
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccess;

  /// Text before register link
  ///
  /// In en, this message translates to:
  /// **'No account yet? '**
  String get noAccountPrefix;

  /// Clickable register link text
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get registerNow;

  /// Register card title
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// Username field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// Validation: username required
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get usernameRequired;

  /// Validation: username already exists
  ///
  /// In en, this message translates to:
  /// **'This username is already taken'**
  String get usernameAlreadyExists;

  /// Validation: username min length
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameTooShort;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get passwordConfirmLabel;

  /// Validation: confirm password required
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get passwordConfirmRequired;

  /// Validation: passwords mismatch
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Register button text
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerCta;

  /// Dialog title after successful registration
  ///
  /// In en, this message translates to:
  /// **'✅ Success'**
  String get registerSuccessTitle;

  /// Dialog message after successful registration
  ///
  /// In en, this message translates to:
  /// **'Your registration was successful!'**
  String get registerSuccessMessage;

  /// Generic OK button
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Text before login link
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccountPrefix;

  /// Clickable login link
  ///
  /// In en, this message translates to:
  /// **'Log in now'**
  String get loginNow;

  /// Clickable link or button for resetting password
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// Title for forgot password page
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// Helper text on the forgot password page
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a password reset link.'**
  String get forgotPasswordInstructions;

  /// Snackbar message after sending reset email
  ///
  /// In en, this message translates to:
  /// **'A password reset link has been sent to your email.'**
  String get forgotPasswordEmailSent;

  /// Error message if reset fails
  ///
  /// In en, this message translates to:
  /// **'Unable to send reset email. Please try again.'**
  String get forgotPasswordError;

  /// Button text for sending reset password email
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get resetCta;

  /// No description provided for @mine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mine;

  /// No description provided for @playlistOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer Playlists'**
  String get playlistOffer;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @influencerOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer Influencers'**
  String get influencerOffer;

  /// No description provided for @promotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get promotion;

  /// No description provided for @songOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer Songs'**
  String get songOffer;

  /// No description provided for @createPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Create New Playlist'**
  String get createPlaylist;

  /// No description provided for @managePlaylists.
  ///
  /// In en, this message translates to:
  /// **'Manage My Playlists'**
  String get managePlaylists;

  /// No description provided for @addInfluencer.
  ///
  /// In en, this message translates to:
  /// **'Add New Influencer'**
  String get addInfluencer;

  /// No description provided for @manageInfluencers.
  ///
  /// In en, this message translates to:
  /// **'Manage My Influencers'**
  String get manageInfluencers;

  /// No description provided for @addSong.
  ///
  /// In en, this message translates to:
  /// **'Add New Song'**
  String get addSong;

  /// No description provided for @manageSongs.
  ///
  /// In en, this message translates to:
  /// **'Manage My Songs'**
  String get manageSongs;

  /// No description provided for @placeholderBanner.
  ///
  /// In en, this message translates to:
  /// **'Placeholder Advertisement Banner'**
  String get placeholderBanner;

  /// No description provided for @advertisement.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get advertisement;

  /// No description provided for @publisherSection.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get publisherSection;

  /// No description provided for @createAdvertisement.
  ///
  /// In en, this message translates to:
  /// **'Create Advertisement'**
  String get createAdvertisement;

  /// No description provided for @publishAdvertisementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish a new ad in the app'**
  String get publishAdvertisementSubtitle;

  /// No description provided for @publishAdvertisement.
  ///
  /// In en, this message translates to:
  /// **'Publish Advertisement'**
  String get publishAdvertisement;

  /// No description provided for @advertisementPublished.
  ///
  /// In en, this message translates to:
  /// **'Advertisement published!'**
  String get advertisementPublished;

  /// No description provided for @adImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an image.'**
  String get adImageRequired;

  /// No description provided for @adImageDimensionError.
  ///
  /// In en, this message translates to:
  /// **'Image must be {bannerWidth}×{bannerHeight} px (ratio ~{ratio}:1). Your image is {width}×{height} px.'**
  String adImageDimensionError(
    int bannerWidth,
    int bannerHeight,
    String ratio,
    int width,
    int height,
  );

  /// No description provided for @errorSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorSomethingWrong;

  /// No description provided for @musicSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Music Swipe'**
  String get musicSwipeTitle;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose your category'**
  String get chooseCategory;

  /// No description provided for @playlistSwiping.
  ///
  /// In en, this message translates to:
  /// **'Playlist Swiping'**
  String get playlistSwiping;

  /// No description provided for @discoverPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Discover curated playlists'**
  String get discoverPlaylists;

  /// No description provided for @influencerOffers.
  ///
  /// In en, this message translates to:
  /// **'Influencer Offers'**
  String get influencerOffers;

  /// No description provided for @discoverInfluencers.
  ///
  /// In en, this message translates to:
  /// **'Discover influencer collaborations'**
  String get discoverInfluencers;

  /// No description provided for @songOffers.
  ///
  /// In en, this message translates to:
  /// **'Song Offers'**
  String get songOffers;

  /// No description provided for @discoverSongs.
  ///
  /// In en, this message translates to:
  /// **'Discover individual songs'**
  String get discoverSongs;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'available'**
  String get available;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to main menu'**
  String get backToHome;

  /// No description provided for @songsTapped.
  ///
  /// In en, this message translates to:
  /// **'Songs tapped'**
  String get songsTapped;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profilePushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get profilePushNotifications;

  /// No description provided for @profileEmailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get profileEmailNotifications;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email Address'**
  String get profileChangeEmail;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePassword;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get profileContactSupport;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get profileLegal;

  /// No description provided for @profileLegalInformation.
  ///
  /// In en, this message translates to:
  /// **'Legal Information'**
  String get profileLegalInformation;

  /// No description provided for @profileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @changeEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmailTitle;

  /// No description provided for @changeEmailNewEmail.
  ///
  /// In en, this message translates to:
  /// **'New Email'**
  String get changeEmailNewEmail;

  /// No description provided for @changeEmailCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changeEmailCurrentPassword;

  /// No description provided for @changeEmailEnterNew.
  ///
  /// In en, this message translates to:
  /// **'Enter new email'**
  String get changeEmailEnterNew;

  /// No description provided for @changeEmailEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get changeEmailEnterPassword;

  /// No description provided for @changeEmailUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get changeEmailUpdate;

  /// No description provided for @changeEmailCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get changeEmailCancel;

  /// No description provided for @changeEmailSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Check Your New Email'**
  String get changeEmailSuccessTitle;

  /// No description provided for @changeEmailSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'A verification link has been sent to:\n\n{email}\n\nPlease open that email and click the link to complete the change. Your email will not update until you verify it.\n\nAfter verifying, restart the app to see the updated email.'**
  String changeEmailSuccessBody(String email);

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get changePasswordNew;

  /// No description provided for @changePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get changePasswordConfirm;

  /// No description provided for @changePasswordEnterCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get changePasswordEnterCurrent;

  /// No description provided for @changePasswordEnterNew.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get changePasswordEnterNew;

  /// No description provided for @changePasswordConfirmNew.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmNew;

  /// No description provided for @changePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get changePasswordMismatch;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully.'**
  String get changePasswordSuccess;

  /// No description provided for @changePasswordUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get changePasswordUpdate;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete your account?'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get deleteAccountEnterPassword;

  /// No description provided for @deleteAccountPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get deleteAccountPasswordRequired;

  /// No description provided for @deleteAccountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountDelete;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account successfully deleted'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'Error deleting account'**
  String get deleteAccountError;

  /// No description provided for @legalPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal Information'**
  String get legalPageTitle;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @legalCookie.
  ///
  /// In en, this message translates to:
  /// **'Cookie Policy'**
  String get legalCookie;

  /// No description provided for @legalCookieConsent.
  ///
  /// In en, this message translates to:
  /// **'Cookie Consent'**
  String get legalCookieConsent;

  /// No description provided for @legalNotice.
  ///
  /// In en, this message translates to:
  /// **'Legal Notice'**
  String get legalNotice;

  /// No description provided for @legalContentSoon.
  ///
  /// In en, this message translates to:
  /// **'Content coming soon.'**
  String get legalContentSoon;

  /// No description provided for @influencerSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Influencer Swiping'**
  String get influencerSwipeTitle;

  /// No description provided for @swipeProfileOf.
  ///
  /// In en, this message translates to:
  /// **'Profile {current} of {total}'**
  String swipeProfileOf(int current, int total);

  /// No description provided for @noPlaylistsFound.
  ///
  /// In en, this message translates to:
  /// **'No playlists found'**
  String get noPlaylistsFound;

  /// No description provided for @noPlaylistsHint.
  ///
  /// In en, this message translates to:
  /// **'Try different filters or add a new playlist.'**
  String get noPlaylistsHint;

  /// No description provided for @noInfluencersFound.
  ///
  /// In en, this message translates to:
  /// **'No influencers found'**
  String get noInfluencersFound;

  /// No description provided for @linkToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Link to Playlist'**
  String get linkToPlaylist;

  /// No description provided for @playlistDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Playlist Description'**
  String get playlistDescriptionLabel;

  /// No description provided for @influencerBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get influencerBioLabel;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Playlists'**
  String get filterTitle;

  /// No description provided for @filterAllGenres.
  ///
  /// In en, this message translates to:
  /// **'All Genres'**
  String get filterAllGenres;

  /// No description provided for @filterGenreLabel.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get filterGenreLabel;

  /// No description provided for @filterAllPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All Platforms'**
  String get filterAllPlatforms;

  /// No description provided for @filterPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get filterPlatformLabel;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterExchangeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange Available'**
  String get filterExchangeAvailable;

  /// No description provided for @filterNoExchange.
  ///
  /// In en, this message translates to:
  /// **'No Exchange'**
  String get filterNoExchange;

  /// No description provided for @filterExchangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange Willingness'**
  String get filterExchangeLabel;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// No description provided for @receivedMessages.
  ///
  /// In en, this message translates to:
  /// **'📩 Received Messages'**
  String get receivedMessages;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet 👀'**
  String get noMessagesYet;

  /// No description provided for @noMessagesYetFallback.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYetFallback;

  /// No description provided for @labelSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get labelSaves;

  /// No description provided for @labelFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get labelFollowers;

  /// No description provided for @defaultUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get defaultUnknown;

  /// No description provided for @defaultUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get defaultUntitled;

  /// No description provided for @swipeNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get swipeNext;

  /// No description provided for @swipePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get swipePrevious;

  /// No description provided for @chatOwnerButton.
  ///
  /// In en, this message translates to:
  /// **'Received Messages'**
  String get chatOwnerButton;

  /// No description provided for @chatAlreadyUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Already Unlocked'**
  String get chatAlreadyUnlocked;

  /// No description provided for @chatContactButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get chatContactButton;

  /// No description provided for @badgeSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get badgeSeen;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get badgeNew;

  /// No description provided for @myPlaylistsCount.
  ///
  /// In en, this message translates to:
  /// **'My Playlists ({count})'**
  String myPlaylistsCount(int count);

  /// No description provided for @myInfluencersCount.
  ///
  /// In en, this message translates to:
  /// **'My Influencers ({count})'**
  String myInfluencersCount(int count);

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeletePlaylistMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete this playlist?'**
  String get confirmDeletePlaylistMessage;

  /// No description provided for @playlistDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Playlist successfully deleted'**
  String get playlistDeletedSuccess;

  /// No description provided for @deleteErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error deleting: {error}'**
  String deleteErrorMessage(String error);

  /// No description provided for @genresLabel.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genresLabel;

  /// No description provided for @exchangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get exchangeLabel;

  /// No description provided for @createdLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdLabel;

  /// No description provided for @editPlaylistTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Playlist'**
  String get editPlaylistTitle;

  /// No description provided for @titleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleFieldLabel;

  /// No description provided for @savesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Saves'**
  String get savesCountLabel;

  /// No description provided for @genre1SelectHint.
  ///
  /// In en, this message translates to:
  /// **'1. Select Genre'**
  String get genre1SelectHint;

  /// No description provided for @genre1Label.
  ///
  /// In en, this message translates to:
  /// **'Genre 1 *'**
  String get genre1Label;

  /// No description provided for @genre2SelectHint.
  ///
  /// In en, this message translates to:
  /// **'2. Select Genre (optional)'**
  String get genre2SelectHint;

  /// No description provided for @genre2Label.
  ///
  /// In en, this message translates to:
  /// **'Genre 2 (optional)'**
  String get genre2Label;

  /// No description provided for @genre3SelectHint.
  ///
  /// In en, this message translates to:
  /// **'3. Select Genre (optional)'**
  String get genre3SelectHint;

  /// No description provided for @genre3Label.
  ///
  /// In en, this message translates to:
  /// **'Genre 3 (optional)'**
  String get genre3Label;

  /// No description provided for @exchangeInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'I\'m also interested in a song exchange'**
  String get exchangeInterestLabel;

  /// No description provided for @exchangeGenre1SelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select Exchange Genre 1'**
  String get exchangeGenre1SelectHint;

  /// No description provided for @exchangeGenre1Label.
  ///
  /// In en, this message translates to:
  /// **'Exchange Genre 1 *'**
  String get exchangeGenre1Label;

  /// No description provided for @exchangeGenre2SelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select Exchange Genre 2 (optional)'**
  String get exchangeGenre2SelectHint;

  /// No description provided for @exchangeGenre2Label.
  ///
  /// In en, this message translates to:
  /// **'Exchange Genre 2 (optional)'**
  String get exchangeGenre2Label;

  /// No description provided for @exchangeGenre3SelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select Exchange Genre 3 (optional)'**
  String get exchangeGenre3SelectHint;

  /// No description provided for @exchangeGenre3Label.
  ///
  /// In en, this message translates to:
  /// **'Exchange Genre 3 (optional)'**
  String get exchangeGenre3Label;

  /// No description provided for @descriptionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionFieldLabel;

  /// No description provided for @invalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number.'**
  String get invalidNumberError;

  /// No description provided for @playlistUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Playlist updated'**
  String get playlistUpdatedSuccess;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @uploadSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get uploadSuccessTitle;

  /// No description provided for @uploadSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'The image was uploaded and saved.'**
  String get uploadSuccessMessage;

  /// No description provided for @noImageSelectedError.
  ///
  /// In en, this message translates to:
  /// **'No image selected.'**
  String get noImageSelectedError;

  /// No description provided for @uploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String uploadFailedError(String error);

  /// No description provided for @imageTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Image must be under 10MB'**
  String get imageTooLargeError;

  /// No description provided for @editInfluencerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Influencer'**
  String get editInfluencerTitle;

  /// No description provided for @biographyHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter biography'**
  String get biographyHintLabel;

  /// No description provided for @influencerUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Influencer successfully updated'**
  String get influencerUpdatedSuccess;

  /// No description provided for @influencerUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Error updating influencer'**
  String get influencerUpdateError;

  /// No description provided for @influencerDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Influencer deleted'**
  String get influencerDeletedSuccess;

  /// No description provided for @playlistSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Playlist successfully saved!'**
  String get playlistSavedSuccess;

  /// No description provided for @saveErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error saving: {error}'**
  String saveErrorMessage(String error);

  /// No description provided for @playlistTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Playlist Title *'**
  String get playlistTitleFieldLabel;

  /// No description provided for @streamingPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Streaming Platform *'**
  String get streamingPlatformLabel;

  /// No description provided for @selectPlatformError.
  ///
  /// In en, this message translates to:
  /// **'Please select a platform'**
  String get selectPlatformError;

  /// No description provided for @savesCountRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Saves *'**
  String get savesCountRequiredLabel;

  /// No description provided for @requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredFieldError;

  /// No description provided for @minimumOneError.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 1'**
  String get minimumOneError;

  /// No description provided for @playlistLinkOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Link to Playlist (Optional)'**
  String get playlistLinkOptionalLabel;

  /// No description provided for @selectGenreError.
  ///
  /// In en, this message translates to:
  /// **'Please select a genre'**
  String get selectGenreError;

  /// No description provided for @uploadImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImageLabel;

  /// No description provided for @exchangeGenresSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Genre of my exchange song'**
  String get exchangeGenresSectionTitle;

  /// No description provided for @addInfluencerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Influencer'**
  String get addInfluencerTitle;

  /// No description provided for @createPlaylistPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Playlist'**
  String get createPlaylistPageTitle;

  /// No description provided for @influencerTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get influencerTitleLabel;

  /// No description provided for @socialMediaPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Social Media Platform *'**
  String get socialMediaPlatformLabel;

  /// No description provided for @followersRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Followers *'**
  String get followersRequiredLabel;

  /// No description provided for @biographyOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Biography (optional)'**
  String get biographyOptionalLabel;

  /// No description provided for @influencerSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Influencer successfully saved!'**
  String get influencerSavedSuccess;

  /// No description provided for @influencerSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String influencerSaveError(String error);

  /// No description provided for @uploadInfluencerImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload Influencer Image'**
  String get uploadInfluencerImageLabel;

  /// No description provided for @backToMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to Main Menu'**
  String get backToMainMenu;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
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
