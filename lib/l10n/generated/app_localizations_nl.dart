// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get nearby => 'In de buurt';

  @override
  String get yourMoment => 'Jouw moment';

  @override
  String get emptyFeed => 'Nog geen berichten';

  @override
  String get emptyFeedInfo =>
      'Hier verschijnen auto\'s die de community deelt.';

  @override
  String get feedError => 'Het overzicht kon niet worden geladen.';

  @override
  String get enterEmail => 'Vul je e-mailadres in.';

  @override
  String get invalidEmail => 'Vul een geldig e-mailadres in.';

  @override
  String get shortPassword => 'Gebruik minstens 8 tekens.';

  @override
  String get mixedPassword => 'Gebruik letters en cijfers in je wachtwoord.';

  @override
  String get invalidUsername =>
      'Gebruik 3–24 tekens: Latijnse letters, cijfers, punten of underscores.';

  @override
  String get browserSignIn => 'Rond het inloggen af in je browser.';

  @override
  String get browserSignup => 'Rond de registratie af in je browser.';

  @override
  String get emailSent => 'Bevestigingsmail verzonden';

  @override
  String activateEmail(String email) {
    return 'Open het bericht aan $email en volg de link om je RareGister-account te activeren.';
  }

  @override
  String get recoverHelp => 'Voer je e-mailadres in voor een herstellink.';

  @override
  String get recoverySent =>
      'Als het account bestaat, sturen we een link. Controleer over enkele minuten ook je spam en reclame.';

  @override
  String get resetHelp =>
      'Voer een nieuw wachtwoord in om je account te herstellen.';

  @override
  String get passwordUpdated => 'Wachtwoord bijgewerkt.';

  @override
  String get hidePassword => 'Wachtwoord verbergen';

  @override
  String get showPassword => 'Wachtwoord tonen';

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
      other: '$countString reacties bekijken',
      one: '$countString reactie bekijken',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'RareGister-centrum';

  @override
  String get hubInfo => 'Nieuws, snelstartgids en appstatus.';

  @override
  String get eventInfo => 'Organiseer en ontdek autobijeenkomsten.';

  @override
  String get adsBoosts => 'Advertenties en promoties';

  @override
  String get freeNow => 'Momenteel gratis.';

  @override
  String get adminInfo => 'Appstatus, snelkoppelingen en moderatie.';

  @override
  String get monthlyInfo => 'De populairste auto\'s van deze en vorige maand.';

  @override
  String get darkOn => 'Donkere modus actief.';

  @override
  String get lightOn => 'Lichte modus actief.';

  @override
  String get approxOnly => 'Alleen geschatte locaties worden opgeslagen.';

  @override
  String get locationOff => 'Optionele locatie staat standaard uit.';

  @override
  String get alertsOn =>
      'Meldingen voor likes, reacties, volgers en berichten staan aan.';

  @override
  String get alertsOff => 'Meldingen staan uit op dit apparaat.';

  @override
  String get deleteAccountInfo =>
      'Vereist een Edge Function of beveiligde backend. Zie README.';

  @override
  String get classicCar => 'Klassieker';

  @override
  String get sportsCar => 'Sportwagen';

  @override
  String get supercar => 'Supercar';

  @override
  String get hypercar => 'Hypercar';

  @override
  String get luxury => 'Luxe';

  @override
  String get modified => 'Getuned';

  @override
  String get prototype => 'Prototype';

  @override
  String get other => 'Overig';

  @override
  String get common => 'Veelvoorkomend';

  @override
  String get uncommon => 'Ongewoon';

  @override
  String get rare => 'Zeldzaam';

  @override
  String get veryRare => 'Zeer zeldzaam';

  @override
  String get legendary => 'Legendarisch';

  @override
  String get newLike => 'Nieuwe like';

  @override
  String get newComment => 'Nieuwe reactie';

  @override
  String get newFollower => 'Nieuwe volger';

  @override
  String get newMessage => 'Nieuw bericht';

  @override
  String likedPost(String actor) {
    return '$actor vindt je bericht leuk.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor heeft op je bericht gereageerd.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor volgt je nu.';
  }

  @override
  String get make => 'Merk';

  @override
  String get model => 'Model';

  @override
  String get category => 'Categorie';

  @override
  String get rarity => 'Zeldzaamheid';

  @override
  String get description => 'Beschrijving';

  @override
  String get optionalYear => 'Bouwjaar (optioneel)';

  @override
  String get city => 'Stad';

  @override
  String get optionalCity => 'Stad (optioneel)';

  @override
  String get state => 'Staat of regio';

  @override
  String get bio => 'Biografie';

  @override
  String get name => 'Naam';

  @override
  String get message => 'Bericht';

  @override
  String get messages => 'Berichten';

  @override
  String get followers => 'Volgers';

  @override
  String get following => 'Volgend';

  @override
  String get badges => 'Badges';

  @override
  String get posts => 'Berichten';

  @override
  String get post => 'Bericht';

  @override
  String get saveChanges => 'Wijzigingen opslaan';

  @override
  String get remove => 'Verwijderen';

  @override
  String get delete => 'Verwijderen';

  @override
  String get edit => 'Bewerken';

  @override
  String get cancel => 'Annuleren';

  @override
  String get reply => 'Beantwoorden';

  @override
  String get report => 'Melden';

  @override
  String get share => 'Delen';

  @override
  String get send => 'Verzenden';

  @override
  String get camera => 'Camera';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Foto’s';

  @override
  String get video => 'Video';

  @override
  String get file => 'Bestand';

  @override
  String get sightingDate => 'Datum waarneming';

  @override
  String get approxLocation => 'Geschatte locatie';

  @override
  String get recover => 'Wachtwoord herstellen';

  @override
  String get newPassword => 'Nieuw wachtwoord';

  @override
  String get savePassword => 'Wachtwoord opslaan';

  @override
  String get sendLink => 'Link verzenden';

  @override
  String get alreadyAccount => 'Ik heb al een account';

  @override
  String get createProfile => 'Maak je profiel';

  @override
  String get confirmEmail => 'Bevestig je e-mailadres';

  @override
  String get backLogin => 'Terug naar inloggen';

  @override
  String get editEmail => 'E-mailadres corrigeren';

  @override
  String get highlights => 'Uitgelicht';

  @override
  String get monthlyHighlights => 'Hoogtepunten deze maand';

  @override
  String get ads => 'Advertenties';

  @override
  String get adminPanel => 'Beheerpaneel';

  @override
  String get clearCache => 'Afbeeldingencache wissen';

  @override
  String get deviceAlerts => 'Apparaatmeldingen';

  @override
  String get locationPrivacy => 'Locatieprivacy';

  @override
  String get language => 'Taal';

  @override
  String get systemLanguage => 'Apparaattaal gebruiken';

  @override
  String get confirm => 'Bevestigen';

  @override
  String get saveFailed => 'Opslaan van de voorkeur is mislukt.';

  @override
  String get feed => 'Overzicht';

  @override
  String get explore => 'Ontdekken';

  @override
  String get publish => 'Plaatsen';

  @override
  String get map => 'Kaart';

  @override
  String get profile => 'Profiel';

  @override
  String get settings => 'Instellingen';

  @override
  String get editProfile => 'Profiel bewerken';

  @override
  String get saved => 'Opgeslagen berichten';

  @override
  String get events => 'Evenementen';

  @override
  String get darkMode => 'Donker thema';

  @override
  String get terms => 'Gebruiksvoorwaarden';

  @override
  String get privacy => 'Privacybeleid';

  @override
  String get logout => 'Uitloggen';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get signIn => 'Inloggen';

  @override
  String get createAccount => 'Account maken';

  @override
  String get password => 'Wachtwoord';

  @override
  String get email => 'E-mailadres';

  @override
  String get username => 'Gebruikersnaam';

  @override
  String get displayName => 'Weergavenaam';

  @override
  String get forgot => 'Wachtwoord vergeten?';

  @override
  String get or => 'of';

  @override
  String get back => 'Terug';

  @override
  String get continueGoogle => 'Doorgaan met Google';

  @override
  String get continueApple => 'Doorgaan met Apple';

  @override
  String get garage => 'Open je garage met zeldzame auto\'s';

  @override
  String get tagline => 'Zeldzame auto\'s, echte waarnemingen';

  @override
  String get intro =>
      'Leg waarnemingen vast, ontdek zeldzame auto\'s en deel onvergetelijke exemplaren.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get notifications => 'Meldingen';

  @override
  String get readAll => 'Alles als gelezen markeren';

  @override
  String get noAlerts => 'Nog geen meldingen.';

  @override
  String get alertError => 'Meldingen laden is mislukt.';
}
