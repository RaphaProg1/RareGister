// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get nearby => 'In der Nähe';

  @override
  String get yourMoment => 'Dein Moment';

  @override
  String get emptyFeed => 'Noch keine Beiträge';

  @override
  String get emptyFeedInfo =>
      'Hier erscheinen die von der Community geteilten Autos.';

  @override
  String get feedError => 'Der Feed konnte nicht geladen werden.';

  @override
  String get enterEmail => 'Gib deine E-Mail-Adresse ein.';

  @override
  String get invalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get shortPassword => 'Verwende mindestens 8 Zeichen.';

  @override
  String get mixedPassword => 'Verwende Buchstaben und Zahlen im Passwort.';

  @override
  String get invalidUsername =>
      'Verwende 3–24 Zeichen: lateinische Buchstaben, Zahlen, Punkte oder Unterstriche.';

  @override
  String get browserSignIn => 'Schließe die Anmeldung im Browser ab.';

  @override
  String get browserSignup => 'Schließe die Registrierung im Browser ab.';

  @override
  String get emailSent => 'Bestätigungs-E-Mail gesendet';

  @override
  String activateEmail(String email) {
    return 'Öffne die E-Mail an $email und folge dem Link, um dein RareGister-Konto zu aktivieren.';
  }

  @override
  String get recoverHelp =>
      'Gib deine E-Mail-Adresse ein, um einen Wiederherstellungslink zu erhalten.';

  @override
  String get recoverySent =>
      'Falls das Konto existiert, senden wir einen Link. Prüfe nach einigen Minuten auch Spam und Werbung.';

  @override
  String get resetHelp =>
      'Gib ein neues Passwort ein, um dein Konto wiederherzustellen.';

  @override
  String get passwordUpdated => 'Passwort aktualisiert.';

  @override
  String get hidePassword => 'Passwort ausblenden';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Likes';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Kommentare ansehen',
      one: '$countString Kommentar ansehen',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'RareGister-Zentrale';

  @override
  String get hubInfo => 'Neuigkeiten, Kurzanleitung und App-Status.';

  @override
  String get eventInfo => 'Autotreffen erstellen und entdecken.';

  @override
  String get adsBoosts => 'Anzeigen und Hervorhebungen';

  @override
  String get freeNow => 'Derzeit kostenlos.';

  @override
  String get adminInfo => 'Status, Verknüpfungen und Moderation.';

  @override
  String get monthlyInfo => 'Die beliebtesten Autos dieses und letzten Monats.';

  @override
  String get darkOn => 'Dunkelmodus aktiv.';

  @override
  String get lightOn => 'Hellmodus aktiv.';

  @override
  String get approxOnly => 'Nur ungefähre Standorte werden gespeichert.';

  @override
  String get locationOff => 'Optionale Standortangabe standardmäßig aus.';

  @override
  String get alertsOn =>
      'Meldungen für Likes, Kommentare, Follower und Nachrichten sind aktiv.';

  @override
  String get alertsOff => 'Meldungen auf diesem Gerät deaktiviert.';

  @override
  String get deleteAccountInfo =>
      'Erfordert eine Edge Function oder ein sicheres Backend. Siehe README.';

  @override
  String get classicCar => 'Oldtimer';

  @override
  String get sportsCar => 'Sportwagen';

  @override
  String get supercar => 'Supersportwagen';

  @override
  String get hypercar => 'Hypersportwagen';

  @override
  String get luxury => 'Luxusklasse';

  @override
  String get modified => 'Getunt';

  @override
  String get prototype => 'Prototyp';

  @override
  String get other => 'Sonstige';

  @override
  String get common => 'Häufig';

  @override
  String get uncommon => 'Ungewöhnlich';

  @override
  String get rare => 'Selten';

  @override
  String get veryRare => 'Sehr selten';

  @override
  String get legendary => 'Legendär';

  @override
  String get newLike => 'Neue Gefällt-mir-Angabe';

  @override
  String get newComment => 'Neuer Kommentar';

  @override
  String get newFollower => 'Neuer Follower';

  @override
  String get newMessage => 'Neue Nachricht';

  @override
  String likedPost(String actor) {
    return '$actor gefällt dein Beitrag.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor hat deinen Beitrag kommentiert.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor folgt dir jetzt.';
  }

  @override
  String get make => 'Marke';

  @override
  String get model => 'Modell';

  @override
  String get category => 'Kategorie';

  @override
  String get rarity => 'Seltenheit';

  @override
  String get description => 'Beschreibung';

  @override
  String get optionalYear => 'Baujahr (optional)';

  @override
  String get city => 'Stadt';

  @override
  String get optionalCity => 'Stadt (optional)';

  @override
  String get state => 'Bundesland oder Region';

  @override
  String get bio => 'Biografie';

  @override
  String get name => 'Name';

  @override
  String get message => 'Nachricht';

  @override
  String get messages => 'Nachrichten';

  @override
  String get followers => 'Follower';

  @override
  String get following => 'Gefolgt';

  @override
  String get badges => 'Abzeichen';

  @override
  String get posts => 'Beiträge';

  @override
  String get post => 'Beitrag';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get remove => 'Entfernen';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get reply => 'Antworten';

  @override
  String get report => 'Melden';

  @override
  String get share => 'Teilen';

  @override
  String get send => 'Senden';

  @override
  String get camera => 'Kamera';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Fotos';

  @override
  String get video => 'Video';

  @override
  String get file => 'Datei';

  @override
  String get sightingDate => 'Sichtungsdatum';

  @override
  String get approxLocation => 'Ungefährer Standort';

  @override
  String get recover => 'Passwort zurücksetzen';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get savePassword => 'Passwort speichern';

  @override
  String get sendLink => 'Link senden';

  @override
  String get alreadyAccount => 'Ich habe bereits ein Konto';

  @override
  String get createProfile => 'Erstelle dein Profil';

  @override
  String get confirmEmail => 'E-Mail bestätigen';

  @override
  String get backLogin => 'Zurück zur Anmeldung';

  @override
  String get editEmail => 'E-Mail-Adresse korrigieren';

  @override
  String get highlights => 'Highlights';

  @override
  String get monthlyHighlights => 'Highlights des Monats';

  @override
  String get ads => 'Anzeigen';

  @override
  String get adminPanel => 'Verwaltung';

  @override
  String get clearCache => 'Bildcache leeren';

  @override
  String get deviceAlerts => 'Gerätebenachrichtigungen';

  @override
  String get locationPrivacy => 'Standortdatenschutz';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Gerätesprache verwenden';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get saveFailed => 'Einstellung konnte nicht gespeichert werden.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Entdecken';

  @override
  String get publish => 'Posten';

  @override
  String get map => 'Karte';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Einstellungen';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get saved => 'Gespeicherte Beiträge';

  @override
  String get events => 'Veranstaltungen';

  @override
  String get darkMode => 'Dunkles Design';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get privacy => 'Datenschutzerklärung';

  @override
  String get logout => 'Abmelden';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get password => 'Passwort';

  @override
  String get email => 'E-Mail';

  @override
  String get username => 'Benutzername';

  @override
  String get displayName => 'Anzeigename';

  @override
  String get forgot => 'Passwort vergessen?';

  @override
  String get or => 'oder';

  @override
  String get back => 'Zurück';

  @override
  String get continueGoogle => 'Mit Google fortfahren';

  @override
  String get continueApple => 'Mit Apple fortfahren';

  @override
  String get garage => 'Zu deiner Garage für seltene Autos';

  @override
  String get tagline => 'Seltene Autos, echte Sichtungen';

  @override
  String get intro =>
      'Halte Sichtungen fest, entdecke seltene Autos und teile unvergessliche Fahrzeuge.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get readAll => 'Alle als gelesen markieren';

  @override
  String get noAlerts => 'Noch keine Benachrichtigungen.';

  @override
  String get alertError => 'Benachrichtigungen konnten nicht geladen werden.';
}
