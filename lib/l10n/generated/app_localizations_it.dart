// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get nearby => 'Nelle vicinanze';

  @override
  String get yourMoment => 'Il tuo momento';

  @override
  String get emptyFeed => 'Ancora nessun post';

  @override
  String get emptyFeedInfo =>
      'Qui appariranno le auto condivise dalla comunità.';

  @override
  String get feedError => 'Impossibile caricare il feed.';

  @override
  String get enterEmail => 'Inserisci la tua email.';

  @override
  String get invalidEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get shortPassword => 'Usa almeno 8 caratteri.';

  @override
  String get mixedPassword => 'Includi lettere e numeri nella password.';

  @override
  String get invalidUsername =>
      'Usa 3–24 caratteri: lettere latine, numeri, punti o trattini bassi.';

  @override
  String get browserSignIn => 'Completa l’accesso nel browser.';

  @override
  String get browserSignup => 'Completa la registrazione nel browser.';

  @override
  String get emailSent => 'Email di conferma inviata';

  @override
  String activateEmail(String email) {
    return 'Apri l’email inviata a $email e segui il link per attivare il tuo account RareGister.';
  }

  @override
  String get recoverHelp =>
      'Inserisci la tua email per ricevere un link di recupero.';

  @override
  String get recoverySent =>
      'Se l’account esiste, riceverai un link. Controlla posta in arrivo, spam e promozioni tra qualche minuto.';

  @override
  String get resetHelp =>
      'Inserisci una nuova password per recuperare il tuo account.';

  @override
  String get passwordUpdated => 'Password aggiornata.';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get showPassword => 'Mostra password';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Mi piace';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vedi $countString commenti',
      one: 'Vedi $countString commento',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Centro RareGister';

  @override
  String get hubInfo => 'Novità, guida rapida e stato dell’app.';

  @override
  String get eventInfo => 'Crea e scopri raduni automobilistici.';

  @override
  String get adsBoosts => 'Annunci e promozioni';

  @override
  String get freeNow => 'Per ora gratuito.';

  @override
  String get adminInfo => 'Stato, scorciatoie e moderazione.';

  @override
  String get monthlyInfo =>
      'Le auto più apprezzate questo mese e il mese scorso.';

  @override
  String get darkOn => 'Modalità scura attiva.';

  @override
  String get lightOn => 'Modalità chiara attiva.';

  @override
  String get approxOnly => 'Vengono salvate solo posizioni approssimative.';

  @override
  String get locationOff =>
      'La posizione facoltativa è disattivata per impostazione predefinita.';

  @override
  String get alertsOn =>
      'Avvisi attivi per Mi piace, commenti, follower e messaggi.';

  @override
  String get alertsOff => 'Avvisi disattivati su questo dispositivo.';

  @override
  String get deleteAccountInfo =>
      'Richiede una Edge Function o un backend sicuro. Vedi README.';

  @override
  String get classicCar => 'Auto d’epoca';

  @override
  String get sportsCar => 'Sportiva';

  @override
  String get supercar => 'Supercar';

  @override
  String get hypercar => 'Hypercar';

  @override
  String get luxury => 'Lusso';

  @override
  String get modified => 'Elaborata';

  @override
  String get prototype => 'Prototipo';

  @override
  String get other => 'Altro';

  @override
  String get common => 'Comune';

  @override
  String get uncommon => 'Non comune';

  @override
  String get rare => 'Raro';

  @override
  String get veryRare => 'Molto raro';

  @override
  String get legendary => 'Leggendario';

  @override
  String get newLike => 'Nuovo Mi piace';

  @override
  String get newComment => 'Nuovo commento';

  @override
  String get newFollower => 'Nuovo follower';

  @override
  String get newMessage => 'Nuovo messaggio';

  @override
  String likedPost(String actor) {
    return 'A $actor piace il tuo post.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor ha commentato il tuo post.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor ha iniziato a seguirti.';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modello';

  @override
  String get category => 'Categoria';

  @override
  String get rarity => 'Rarità';

  @override
  String get description => 'Descrizione';

  @override
  String get optionalYear => 'Anno (facoltativo)';

  @override
  String get city => 'Città';

  @override
  String get optionalCity => 'Città (facoltativa)';

  @override
  String get state => 'Stato o regione';

  @override
  String get bio => 'Biografia';

  @override
  String get name => 'Nome';

  @override
  String get message => 'Messaggio';

  @override
  String get messages => 'Messaggi';

  @override
  String get followers => 'Follower';

  @override
  String get following => 'Seguiti';

  @override
  String get badges => 'Distintivi';

  @override
  String get posts => 'Post';

  @override
  String get post => 'Post';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get remove => 'Rimuovi';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get cancel => 'Annulla';

  @override
  String get reply => 'Rispondi';

  @override
  String get report => 'Segnala';

  @override
  String get share => 'Condividi';

  @override
  String get send => 'Invia';

  @override
  String get camera => 'Fotocamera';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Foto';

  @override
  String get video => 'Video';

  @override
  String get file => 'File';

  @override
  String get sightingDate => 'Data dell’avvistamento';

  @override
  String get approxLocation => 'Posizione approssimativa';

  @override
  String get recover => 'Reimposta password';

  @override
  String get newPassword => 'Nuova password';

  @override
  String get savePassword => 'Salva password';

  @override
  String get sendLink => 'Invia link';

  @override
  String get alreadyAccount => 'Ho già un account';

  @override
  String get createProfile => 'Crea il tuo profilo';

  @override
  String get confirmEmail => 'Conferma la tua email';

  @override
  String get backLogin => 'Torna all’accesso';

  @override
  String get editEmail => 'Correggi email';

  @override
  String get highlights => 'In evidenza';

  @override
  String get monthlyHighlights => 'In evidenza questo mese';

  @override
  String get ads => 'Annunci';

  @override
  String get adminPanel => 'Amministrazione';

  @override
  String get clearCache => 'Svuota cache immagini';

  @override
  String get deviceAlerts => 'Notifiche del dispositivo';

  @override
  String get locationPrivacy => 'Privacy della posizione';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Usa la lingua del dispositivo';

  @override
  String get confirm => 'Conferma';

  @override
  String get saveFailed => 'Impossibile salvare la preferenza.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Esplora';

  @override
  String get publish => 'Pubblica';

  @override
  String get map => 'Mappa';

  @override
  String get profile => 'Profilo';

  @override
  String get settings => 'Impostazioni';

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get saved => 'Post salvati';

  @override
  String get events => 'Eventi';

  @override
  String get darkMode => 'Tema scuro';

  @override
  String get terms => 'Condizioni d’uso';

  @override
  String get privacy => 'Informativa sulla privacy';

  @override
  String get logout => 'Esci';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get signIn => 'Accedi';

  @override
  String get createAccount => 'Crea un account';

  @override
  String get password => 'Password';

  @override
  String get email => 'Email';

  @override
  String get username => 'Nome utente';

  @override
  String get displayName => 'Nome visualizzato';

  @override
  String get forgot => 'Password dimenticata?';

  @override
  String get or => 'o';

  @override
  String get back => 'Indietro';

  @override
  String get continueGoogle => 'Continua con Google';

  @override
  String get continueApple => 'Continua con Apple';

  @override
  String get garage => 'Accedi al tuo garage di rarità';

  @override
  String get tagline => 'Auto rare, avvistamenti reali';

  @override
  String get intro =>
      'Registra gli avvistamenti, scopri rarità e condividi le auto indimenticabili.';

  @override
  String get retry => 'Riprova';

  @override
  String get notifications => 'Notifiche';

  @override
  String get readAll => 'Segna tutte come lette';

  @override
  String get noAlerts => 'Nessuna notifica per ora.';

  @override
  String get alertError => 'Impossibile caricare le notifiche.';
}
