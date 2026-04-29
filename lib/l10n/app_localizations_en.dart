// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MusicMarket';

  @override
  String get tagline => 'simple, fast, convenient';

  @override
  String get landingDescription =>
      'Your platform for the perfect music match. Connect with playlist curators and influencers.';

  @override
  String get bulletOfferSongs => 'Offer your songs to playlist curators';

  @override
  String get bulletFindPlaylists => 'Find playlists for your song';

  @override
  String get bulletFindInfluencers => 'Find influencers with audience reach';

  @override
  String get ctaStartNow => 'Get started';

  @override
  String get footerNewHere => 'New here?';

  @override
  String get footerCreateAccount => 'Create a free account';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'example@mail.com';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get loginCta => 'Sign in';

  @override
  String get loginSuccess => 'Login successful!';

  @override
  String get noAccountPrefix => 'No account yet? ';

  @override
  String get registerNow => 'Register now';

  @override
  String get registerTitle => 'Register';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameRequired => 'Please enter a username';

  @override
  String get usernameAlreadyExists => 'This username is already taken';

  @override
  String get usernameTooShort => 'Username must be at least 3 characters';

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get passwordConfirmRequired => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get registerCta => 'Register';

  @override
  String get registerSuccessTitle => '✅ Success';

  @override
  String get registerSuccessMessage => 'Your registration was successful!';

  @override
  String get ok => 'OK';

  @override
  String get alreadyHaveAccountPrefix => 'Already have an account? ';

  @override
  String get loginNow => 'Log in now';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordInstructions =>
      'Enter your email address to receive a password reset link.';

  @override
  String get forgotPasswordEmailSent =>
      'A password reset link has been sent to your email.';

  @override
  String get forgotPasswordError =>
      'Unable to send reset email. Please try again.';

  @override
  String get resetCta => 'Send reset link';

  @override
  String get mine => 'Mine';

  @override
  String get playlistOffer => 'Offer Playlists';

  @override
  String get offers => 'Offers';

  @override
  String get influencerOffer => 'Offer Influencers';

  @override
  String get promotion => 'Promotion';

  @override
  String get songOffer => 'Offer Songs';

  @override
  String get createPlaylist => 'Create New Playlist';

  @override
  String get managePlaylists => 'Manage My Playlists';

  @override
  String get addInfluencer => 'Add New Influencer';

  @override
  String get manageInfluencers => 'Manage My Influencers';

  @override
  String get addSong => 'Add New Song';

  @override
  String get manageSongs => 'Manage My Songs';

  @override
  String get placeholderBanner => 'Placeholder Advertisement Banner';

  @override
  String get advertisement => 'Advertisement';

  @override
  String get publisherSection => 'Publisher';

  @override
  String get createAdvertisement => 'Create Advertisement';

  @override
  String get publishAdvertisementSubtitle => 'Publish a new ad in the app';

  @override
  String get publishAdvertisement => 'Publish Advertisement';

  @override
  String get advertisementPublished => 'Advertisement published!';

  @override
  String get adImageRequired => 'Please select an image.';

  @override
  String adImageDimensionError(
    int bannerWidth,
    int bannerHeight,
    String ratio,
    int width,
    int height,
  ) {
    return 'Image must be $bannerWidth×$bannerHeight px (ratio ~$ratio:1). Your image is $width×$height px.';
  }

  @override
  String get errorSomethingWrong => 'Something went wrong';

  @override
  String get musicSwipeTitle => 'Music Swipe';

  @override
  String get chooseCategory => 'Choose your category';

  @override
  String get playlistSwiping => 'Playlist Swiping';

  @override
  String get discoverPlaylists => 'Discover curated playlists';

  @override
  String get influencerOffers => 'Influencer Offers';

  @override
  String get discoverInfluencers => 'Discover influencer collaborations';

  @override
  String get songOffers => 'Song Offers';

  @override
  String get discoverSongs => 'Discover individual songs';

  @override
  String get available => 'available';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get backToHome => 'Back to main menu';

  @override
  String get songsTapped => 'Songs tapped';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profilePushNotifications => 'Push Notifications';

  @override
  String get profileEmailNotifications => 'Email Notifications';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileChangeEmail => 'Change Email Address';

  @override
  String get profileChangePassword => 'Change Password';

  @override
  String get profileDeleteAccount => 'Delete My Account';

  @override
  String get profileContactSupport => 'Contact Support';

  @override
  String get profileLogout => 'Logout';

  @override
  String get profileLegal => 'Legal';

  @override
  String get profileLegalInformation => 'Legal Information';

  @override
  String get profileUsername => 'Username';

  @override
  String get changeEmailTitle => 'Change Email';

  @override
  String get changeEmailNewEmail => 'New Email';

  @override
  String get changeEmailCurrentPassword => 'Current Password';

  @override
  String get changeEmailEnterNew => 'Enter new email';

  @override
  String get changeEmailEnterPassword => 'Enter password';

  @override
  String get changeEmailUpdate => 'Update';

  @override
  String get changeEmailCancel => 'Cancel';

  @override
  String get changeEmailSuccessTitle => 'Check Your New Email';

  @override
  String changeEmailSuccessBody(String email) {
    return 'A verification link has been sent to:\n\n$email\n\nPlease open that email and click the link to complete the change. Your email will not update until you verify it.\n\nAfter verifying, restart the app to see the updated email.';
  }

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordCurrent => 'Current Password';

  @override
  String get changePasswordNew => 'New Password';

  @override
  String get changePasswordConfirm => 'Confirm New Password';

  @override
  String get changePasswordEnterCurrent => 'Enter current password';

  @override
  String get changePasswordEnterNew => 'Enter new password';

  @override
  String get changePasswordConfirmNew => 'Confirm new password';

  @override
  String get changePasswordMismatch => 'Passwords do not match';

  @override
  String get changePasswordSuccess => 'Password updated successfully.';

  @override
  String get changePasswordUpdate => 'Update';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountConfirm =>
      'Are you sure you want to permanently delete your account?';

  @override
  String get deleteAccountEnterPassword => 'Enter your password to confirm';

  @override
  String get deleteAccountPasswordRequired => 'Please enter your password';

  @override
  String get deleteAccountDelete => 'Delete';

  @override
  String get deleteAccountSuccess => 'Account successfully deleted';

  @override
  String get deleteAccountError => 'Error deleting account';

  @override
  String get legalPageTitle => 'Legal Information';

  @override
  String get legalTerms => 'Terms and Conditions';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get legalCookie => 'Cookie Policy';

  @override
  String get legalCookieConsent => 'Cookie Consent';

  @override
  String get legalNotice => 'Legal Notice';

  @override
  String get legalContentSoon => 'Content coming soon.';

  @override
  String get influencerSwipeTitle => 'Influencer Swiping';

  @override
  String swipeProfileOf(int current, int total) {
    return 'Profile $current of $total';
  }

  @override
  String get noPlaylistsFound => 'No playlists found';

  @override
  String get noPlaylistsHint => 'Try different filters or add a new playlist.';

  @override
  String get noInfluencersFound => 'No influencers found';

  @override
  String get linkToPlaylist => 'Link to Playlist';

  @override
  String get playlistDescriptionLabel => 'Playlist Description';

  @override
  String get influencerBioLabel => 'Biography';

  @override
  String get filterTitle => 'Filter Playlists';

  @override
  String get filterAllGenres => 'All Genres';

  @override
  String get filterGenreLabel => 'Genre';

  @override
  String get filterAllPlatforms => 'All Platforms';

  @override
  String get filterPlatformLabel => 'Platform';

  @override
  String get filterAll => 'All';

  @override
  String get filterExchangeAvailable => 'Exchange Available';

  @override
  String get filterNoExchange => 'No Exchange';

  @override
  String get filterExchangeLabel => 'Exchange Willingness';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterDone => 'Done';

  @override
  String get receivedMessages => '📩 Received Messages';

  @override
  String get noMessagesYet => 'No messages yet 👀';

  @override
  String get noMessagesYetFallback => 'No messages yet';

  @override
  String get labelSaves => 'Saves';

  @override
  String get labelFollowers => 'Followers';

  @override
  String get defaultUnknown => 'Unknown';

  @override
  String get defaultUntitled => 'Untitled';

  @override
  String get swipeNext => 'Next';

  @override
  String get swipePrevious => 'Previous';

  @override
  String get chatOwnerButton => 'Received Messages';

  @override
  String get chatAlreadyUnlocked => 'Already Unlocked';

  @override
  String get chatContactButton => 'Contact';

  @override
  String get badgeSeen => 'Seen';

  @override
  String get badgeNew => 'New';

  @override
  String myPlaylistsCount(int count) {
    return 'My Playlists ($count)';
  }

  @override
  String myInfluencersCount(int count) {
    return 'My Influencers ($count)';
  }

  @override
  String get confirmDeleteTitle => 'Confirm';

  @override
  String get confirmDeletePlaylistMessage =>
      'Do you really want to delete this playlist?';

  @override
  String get playlistDeletedSuccess => 'Playlist successfully deleted';

  @override
  String deleteErrorMessage(String error) {
    return 'Error deleting: $error';
  }

  @override
  String get genresLabel => 'Genres';

  @override
  String get exchangeLabel => 'Exchange';

  @override
  String get createdLabel => 'Created';

  @override
  String get editPlaylistTitle => 'Edit Playlist';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get savesCountLabel => 'Number of Saves';

  @override
  String get genre1SelectHint => '1. Select Genre';

  @override
  String get genre1Label => 'Genre 1 *';

  @override
  String get genre2SelectHint => '2. Select Genre (optional)';

  @override
  String get genre2Label => 'Genre 2 (optional)';

  @override
  String get genre3SelectHint => '3. Select Genre (optional)';

  @override
  String get genre3Label => 'Genre 3 (optional)';

  @override
  String get exchangeInterestLabel => 'I\'m also interested in a song exchange';

  @override
  String get exchangeGenre1SelectHint => 'Select Exchange Genre 1';

  @override
  String get exchangeGenre1Label => 'Exchange Genre 1 *';

  @override
  String get exchangeGenre2SelectHint => 'Select Exchange Genre 2 (optional)';

  @override
  String get exchangeGenre2Label => 'Exchange Genre 2 (optional)';

  @override
  String get exchangeGenre3SelectHint => 'Select Exchange Genre 3 (optional)';

  @override
  String get exchangeGenre3Label => 'Exchange Genre 3 (optional)';

  @override
  String get descriptionFieldLabel => 'Description';

  @override
  String get invalidNumberError => 'Please enter a valid number.';

  @override
  String get playlistUpdatedSuccess => 'Playlist updated';

  @override
  String get saveButton => 'Save';

  @override
  String get uploadSuccessTitle => 'Success';

  @override
  String get uploadSuccessMessage => 'The image was uploaded and saved.';

  @override
  String get noImageSelectedError => 'No image selected.';

  @override
  String uploadFailedError(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get imageTooLargeError => 'Image must be under 10MB';

  @override
  String get editInfluencerTitle => 'Edit Influencer';

  @override
  String get biographyHintLabel => 'Enter biography';

  @override
  String get influencerUpdatedSuccess => 'Influencer successfully updated';

  @override
  String get influencerUpdateError => 'Error updating influencer';

  @override
  String get influencerDeletedSuccess => 'Influencer deleted';

  @override
  String get playlistSavedSuccess => 'Playlist successfully saved!';

  @override
  String saveErrorMessage(String error) {
    return 'Error saving: $error';
  }

  @override
  String get playlistTitleFieldLabel => 'Playlist Title *';

  @override
  String get streamingPlatformLabel => 'Streaming Platform *';

  @override
  String get selectPlatformError => 'Please select a platform';

  @override
  String get savesCountRequiredLabel => 'Number of Saves *';

  @override
  String get requiredFieldError => 'Required field';

  @override
  String get minimumOneError => 'Must be at least 1';

  @override
  String get playlistLinkOptionalLabel => 'Link to Playlist (Optional)';

  @override
  String get selectGenreError => 'Please select a genre';

  @override
  String get uploadImageLabel => 'Upload Image';

  @override
  String get exchangeGenresSectionTitle => 'Genre of my exchange song';

  @override
  String get addInfluencerTitle => 'Add Influencer';

  @override
  String get createPlaylistPageTitle => 'Create New Playlist';

  @override
  String get influencerTitleLabel => 'Title *';

  @override
  String get socialMediaPlatformLabel => 'Social Media Platform *';

  @override
  String get followersRequiredLabel => 'Followers *';

  @override
  String get biographyOptionalLabel => 'Biography (optional)';

  @override
  String get influencerSavedSuccess => 'Influencer successfully saved!';

  @override
  String influencerSaveError(String error) {
    return 'Error: $error';
  }

  @override
  String get uploadInfluencerImageLabel => 'Upload Influencer Image';

  @override
  String get backToMainMenu => 'Back to Main Menu';
}
