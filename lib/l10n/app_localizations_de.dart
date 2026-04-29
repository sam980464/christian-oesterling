// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'MusicMarket';

  @override
  String get tagline => 'einfach, schnell, bequem';

  @override
  String get landingDescription =>
      'Deine Plattform für den perfekten Music-Match. Verbinde dich mit Playlistern und Influencern.';

  @override
  String get bulletOfferSongs => 'Biete deine Songs Playlisern an';

  @override
  String get bulletFindPlaylists => 'Suche Playlists für deinen Song';

  @override
  String get bulletFindInfluencers => 'Suche Influencer mit Reichweite';

  @override
  String get ctaStartNow => 'Jetzt starten';

  @override
  String get footerNewHere => 'Neu hier?';

  @override
  String get footerCreateAccount => 'Kostenloses Konto erstellen';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get emailHint => 'beispiel@mail.com';

  @override
  String get emailRequired => 'Bitte E-Mail eingeben';

  @override
  String get emailInvalid => 'Ungültige E-Mail-Adresse';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get passwordRequired => 'Bitte Passwort eingeben';

  @override
  String get passwordTooShort => 'Passwort muss mindestens 6 Zeichen haben';

  @override
  String get loginCta => 'Anmelden';

  @override
  String get loginSuccess => 'Anmeldung erfolgreich!';

  @override
  String get noAccountPrefix => 'Noch kein Konto? ';

  @override
  String get registerNow => 'Jetzt registrieren';

  @override
  String get registerTitle => 'Registrieren';

  @override
  String get usernameLabel => 'Benutzername';

  @override
  String get usernameRequired => 'Bitte Benutzernamen eingeben';

  @override
  String get usernameAlreadyExists => 'Benutzername ist bereits vergeben';

  @override
  String get usernameTooShort => 'Benutzername muss mindestens 3 Zeichen haben';

  @override
  String get passwordConfirmLabel => 'Passwort bestätigen';

  @override
  String get passwordConfirmRequired => 'Bitte Passwort bestätigen';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get registerCta => 'Registrieren';

  @override
  String get registerSuccessTitle => '✅ Erfolgreich';

  @override
  String get registerSuccessMessage => 'Deine Registrierung war erfolgreich!';

  @override
  String get ok => 'OK';

  @override
  String get alreadyHaveAccountPrefix => 'Bereits ein Konto? ';

  @override
  String get loginNow => 'Jetzt anmelden';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get forgotPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get forgotPasswordInstructions =>
      'Bitte gib deine E-Mail-Adresse ein, um einen Link zum Zurücksetzen des Passworts zu erhalten.';

  @override
  String get forgotPasswordEmailSent =>
      'Ein Link zum Zurücksetzen wurde an deine E-Mail gesendet.';

  @override
  String get forgotPasswordError =>
      'E-Mail konnte nicht gesendet werden. Bitte versuche es erneut.';

  @override
  String get resetCta => 'Link senden';

  @override
  String get mine => 'Meins';

  @override
  String get playlistOffer => 'Playlisten anbieten';

  @override
  String get offers => 'Angebote';

  @override
  String get influencerOffer => 'Influencer anbieten';

  @override
  String get promotion => 'Promotion';

  @override
  String get songOffer => 'Songs anbieten';

  @override
  String get createPlaylist => 'Neue Playlist erstellen';

  @override
  String get managePlaylists => 'Meine Playlisten verwalten';

  @override
  String get addInfluencer => 'Neuen Influencer hinzufügen';

  @override
  String get manageInfluencers => 'Meine Influencer verwalten';

  @override
  String get addSong => 'Neuen Song anbieten';

  @override
  String get manageSongs => 'Meine Songs verwalten';

  @override
  String get placeholderBanner => 'Platzhalter Werbebanner';

  @override
  String get advertisement => 'Werbung';

  @override
  String get publisherSection => 'Publisher';

  @override
  String get createAdvertisement => 'Werbung erstellen';

  @override
  String get publishAdvertisementSubtitle =>
      'Neue Werbung in der App veröffentlichen';

  @override
  String get publishAdvertisement => 'Werbung veröffentlichen';

  @override
  String get advertisementPublished => 'Werbung veröffentlicht!';

  @override
  String get adImageRequired => 'Bitte ein Bild auswählen.';

  @override
  String adImageDimensionError(
    int bannerWidth,
    int bannerHeight,
    String ratio,
    int width,
    int height,
  ) {
    return 'Bild muss $bannerWidth×$bannerHeight px groß sein (Verhältnis ~$ratio:1). Dein Bild ist $width×$height px.';
  }

  @override
  String get errorSomethingWrong => 'Etwas ist schiefgelaufen';

  @override
  String get musicSwipeTitle => 'Music Swipe';

  @override
  String get chooseCategory => 'Wähle deine Kategorie';

  @override
  String get playlistSwiping => 'Playlist Swiping';

  @override
  String get discoverPlaylists => 'Entdecke kuratierte Playlists';

  @override
  String get influencerOffers => 'Influencer Angebote';

  @override
  String get discoverInfluencers => 'Entdecke Influencer Kooperationen';

  @override
  String get songOffers => 'Song Angebote';

  @override
  String get discoverSongs => 'Entdecke einzelne Songs';

  @override
  String get available => 'verfügbar';

  @override
  String get comingSoon => 'Kommt bald';

  @override
  String get backToHome => 'Zurück zum Hauptmenü';

  @override
  String get songsTapped => 'Songs geklickt';

  @override
  String get profileNotifications => 'Benachrichtigungen';

  @override
  String get profilePushNotifications => 'Push-Benachrichtigungen';

  @override
  String get profileEmailNotifications => 'E-Mail-Benachrichtigungen';

  @override
  String get profileAccount => 'Konto';

  @override
  String get profileChangeEmail => 'E-Mail-Adresse ändern';

  @override
  String get profileChangePassword => 'Passwort ändern';

  @override
  String get profileDeleteAccount => 'Mein Konto löschen';

  @override
  String get profileContactSupport => 'Support kontaktieren';

  @override
  String get profileLogout => 'Abmelden';

  @override
  String get profileLegal => 'Rechtliches';

  @override
  String get profileLegalInformation => 'Rechtliche Informationen';

  @override
  String get profileUsername => 'Benutzername';

  @override
  String get changeEmailTitle => 'E-Mail ändern';

  @override
  String get changeEmailNewEmail => 'Neue E-Mail';

  @override
  String get changeEmailCurrentPassword => 'Aktuelles Passwort';

  @override
  String get changeEmailEnterNew => 'Neue E-Mail eingeben';

  @override
  String get changeEmailEnterPassword => 'Passwort eingeben';

  @override
  String get changeEmailUpdate => 'Aktualisieren';

  @override
  String get changeEmailCancel => 'Abbrechen';

  @override
  String get changeEmailSuccessTitle => 'Neue E-Mail prüfen';

  @override
  String changeEmailSuccessBody(String email) {
    return 'Ein Bestätigungslink wurde gesendet an:\n\n$email\n\nBitte öffne die E-Mail und klicke auf den Link. Die E-Mail-Adresse wird erst nach Bestätigung geändert.\n\nNach der Bestätigung bitte die App neu starten.';
  }

  @override
  String get changePasswordTitle => 'Passwort ändern';

  @override
  String get changePasswordCurrent => 'Aktuelles Passwort';

  @override
  String get changePasswordNew => 'Neues Passwort';

  @override
  String get changePasswordConfirm => 'Neues Passwort bestätigen';

  @override
  String get changePasswordEnterCurrent => 'Aktuelles Passwort eingeben';

  @override
  String get changePasswordEnterNew => 'Neues Passwort eingeben';

  @override
  String get changePasswordConfirmNew => 'Neues Passwort bestätigen';

  @override
  String get changePasswordMismatch => 'Passwörter stimmen nicht überein';

  @override
  String get changePasswordSuccess => 'Passwort erfolgreich aktualisiert.';

  @override
  String get changePasswordUpdate => 'Aktualisieren';

  @override
  String get deleteAccountTitle => 'Konto löschen';

  @override
  String get deleteAccountConfirm =>
      'Bist du sicher, dass du dein Konto dauerhaft löschen möchtest?';

  @override
  String get deleteAccountEnterPassword => 'Passwort zur Bestätigung eingeben';

  @override
  String get deleteAccountPasswordRequired => 'Bitte Passwort eingeben';

  @override
  String get deleteAccountDelete => 'Löschen';

  @override
  String get deleteAccountSuccess => 'Konto erfolgreich gelöscht';

  @override
  String get deleteAccountError => 'Fehler beim Löschen des Kontos';

  @override
  String get legalPageTitle => 'Rechtliche Informationen';

  @override
  String get legalTerms => 'Allgemeine Geschäftsbedingungen';

  @override
  String get legalPrivacy => 'Datenschutzerklärung';

  @override
  String get legalCookie => 'Cookie-Richtlinie';

  @override
  String get legalCookieConsent => 'Cookie-Einwilligung';

  @override
  String get legalNotice => 'Impressum';

  @override
  String get legalContentSoon => 'Inhalt folgt in Kürze.';

  @override
  String get influencerSwipeTitle => 'Influencer Swiping';

  @override
  String swipeProfileOf(int current, int total) {
    return 'Profil $current von $total';
  }

  @override
  String get noPlaylistsFound => 'Keine Playlists gefunden';

  @override
  String get noPlaylistsHint =>
      'Versuche andere Filter oder füge eine neue Playlist hinzu.';

  @override
  String get noInfluencersFound => 'Keine Influencer gefunden';

  @override
  String get linkToPlaylist => 'Link zur Playlist';

  @override
  String get playlistDescriptionLabel => 'Beschreibung der Wiedergabeliste';

  @override
  String get influencerBioLabel => 'Biografie';

  @override
  String get filterTitle => 'Filter Playlists';

  @override
  String get filterAllGenres => 'Alle Genres';

  @override
  String get filterGenreLabel => 'Genre';

  @override
  String get filterAllPlatforms => 'Alle Plattformen';

  @override
  String get filterPlatformLabel => 'Plattform';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterExchangeAvailable => 'Tausch Verfügbar';

  @override
  String get filterNoExchange => 'Kein Tausch';

  @override
  String get filterExchangeLabel => 'Tauschbereitschaft';

  @override
  String get filterReset => 'Zurücksetzen';

  @override
  String get filterDone => 'Fertig';

  @override
  String get receivedMessages => '📩 Empfangene Nachrichten';

  @override
  String get noMessagesYet => 'Noch keine Nachrichten 👀';

  @override
  String get noMessagesYetFallback => 'Noch keine Nachrichten';

  @override
  String get labelSaves => 'Saves';

  @override
  String get labelFollowers => 'Follower';

  @override
  String get defaultUnknown => 'Unbekannt';

  @override
  String get defaultUntitled => 'Unbenannt';

  @override
  String get swipeNext => 'Nächstes';

  @override
  String get swipePrevious => 'Vorheriges';

  @override
  String get chatOwnerButton => 'Empfangene Nachrichten';

  @override
  String get chatAlreadyUnlocked => 'Bereits freigeschaltet';

  @override
  String get chatContactButton => 'Kontaktieren';

  @override
  String get badgeSeen => 'Gesehen';

  @override
  String get badgeNew => 'Neu';

  @override
  String myPlaylistsCount(int count) {
    return 'Meine Playlists ($count)';
  }

  @override
  String myInfluencersCount(int count) {
    return 'Meine Influencer ($count)';
  }

  @override
  String get confirmDeleteTitle => 'Bestätigung';

  @override
  String get confirmDeletePlaylistMessage =>
      'Willst du diese Playlist wirklich löschen?';

  @override
  String get playlistDeletedSuccess => 'Playlist erfolgreich gelöscht';

  @override
  String deleteErrorMessage(String error) {
    return 'Fehler beim Löschen: $error';
  }

  @override
  String get genresLabel => 'Genres';

  @override
  String get exchangeLabel => 'Songtausch';

  @override
  String get createdLabel => 'Erstellt';

  @override
  String get editPlaylistTitle => 'Playlist bearbeiten';

  @override
  String get titleFieldLabel => 'Titel';

  @override
  String get savesCountLabel => 'Anzahl Saves';

  @override
  String get genre1SelectHint => '1. Genre auswählen';

  @override
  String get genre1Label => 'Genre 1 *';

  @override
  String get genre2SelectHint => '2. Genre auswählen (optional)';

  @override
  String get genre2Label => 'Genre 2 (optional)';

  @override
  String get genre3SelectHint => '3. Genre auswählen (optional)';

  @override
  String get genre3Label => 'Genre 3 (optional)';

  @override
  String get exchangeInterestLabel =>
      'Ich bin auch an einem Songtausch interessiert';

  @override
  String get exchangeGenre1SelectHint => 'Tausch Genre 1 auswählen';

  @override
  String get exchangeGenre1Label => 'Tausch Genre 1 *';

  @override
  String get exchangeGenre2SelectHint => 'Tausch Genre 2 (optional)';

  @override
  String get exchangeGenre2Label => 'Tausch Genre 2 (optional)';

  @override
  String get exchangeGenre3SelectHint => 'Tausch Genre 3 (optional)';

  @override
  String get exchangeGenre3Label => 'Tausch Genre 3 (optional)';

  @override
  String get descriptionFieldLabel => 'Beschreibung';

  @override
  String get invalidNumberError => 'Bitte gib eine gültige Zahl ein.';

  @override
  String get playlistUpdatedSuccess => 'Playlist aktualisiert';

  @override
  String get saveButton => 'Speichern';

  @override
  String get uploadSuccessTitle => 'Erfolgreich';

  @override
  String get uploadSuccessMessage =>
      'Das Bild wurde hochgeladen und gespeichert.';

  @override
  String get noImageSelectedError => 'Kein Bild ausgewählt.';

  @override
  String uploadFailedError(String error) {
    return 'Upload fehlgeschlagen: $error';
  }

  @override
  String get imageTooLargeError => 'Bild muss kleiner als 10MB sein';

  @override
  String get editInfluencerTitle => 'Influencer bearbeiten';

  @override
  String get biographyHintLabel => 'Biografie eingeben';

  @override
  String get influencerUpdatedSuccess =>
      'Influencer wurde erfolgreich aktualisiert';

  @override
  String get influencerUpdateError =>
      'Fehler beim Aktualisieren des Influencers';

  @override
  String get influencerDeletedSuccess => 'Influencer gelöscht';

  @override
  String get playlistSavedSuccess => 'Playlist erfolgreich gespeichert!';

  @override
  String saveErrorMessage(String error) {
    return 'Fehler beim Speichern: $error';
  }

  @override
  String get playlistTitleFieldLabel => 'Titel deiner Playlist *';

  @override
  String get streamingPlatformLabel => 'Streaming Plattform *';

  @override
  String get selectPlatformError => 'Bitte Plattform auswählen';

  @override
  String get savesCountRequiredLabel => 'Anzahl Saves *';

  @override
  String get requiredFieldError => 'Pflichtfeld';

  @override
  String get minimumOneError => 'Muss mindestens 1 sein';

  @override
  String get playlistLinkOptionalLabel => 'Link zur Playlist (Optional)';

  @override
  String get selectGenreError => 'Bitte Genre auswählen';

  @override
  String get uploadImageLabel => 'Bild hochladen';

  @override
  String get exchangeGenresSectionTitle => 'Musikrichtung meines Tauschsongs';

  @override
  String get addInfluencerTitle => 'Influencer hinzufügen';

  @override
  String get createPlaylistPageTitle => 'Neue Playlist erstellen';

  @override
  String get influencerTitleLabel => 'Titel *';

  @override
  String get socialMediaPlatformLabel => 'Social-Media-Plattform *';

  @override
  String get followersRequiredLabel => 'Follower *';

  @override
  String get biographyOptionalLabel => 'Biographie (optional)';

  @override
  String get influencerSavedSuccess => 'Influencer erfolgreich gespeichert!';

  @override
  String influencerSaveError(String error) {
    return 'Fehler: $error';
  }

  @override
  String get uploadInfluencerImageLabel => 'Influencer Bild hochladen';

  @override
  String get backToMainMenu => 'Zurück zum Hauptmenü';
}
