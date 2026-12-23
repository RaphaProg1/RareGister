// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get nearby => 'W pobliżu';

  @override
  String get yourMoment => 'Twoja chwila';

  @override
  String get emptyFeed => 'Brak postów';

  @override
  String get emptyFeedInfo =>
      'Tutaj pojawią się auta udostępnione przez społeczność.';

  @override
  String get feedError => 'Nie udało się wczytać aktualności.';

  @override
  String get enterEmail => 'Podaj adres e-mail.';

  @override
  String get invalidEmail => 'Podaj poprawny adres e-mail.';

  @override
  String get shortPassword => 'Użyj co najmniej 8 znaków.';

  @override
  String get mixedPassword => 'Hasło musi zawierać litery i cyfry.';

  @override
  String get invalidUsername =>
      'Użyj 3–24 znaków: liter łacińskich, cyfr, kropek lub podkreśleń.';

  @override
  String get browserSignIn => 'Dokończ logowanie w przeglądarce.';

  @override
  String get browserSignup => 'Dokończ rejestrację w przeglądarce.';

  @override
  String get emailSent => 'Wysłano wiadomość potwierdzającą';

  @override
  String activateEmail(String email) {
    return 'Otwórz wiadomość wysłaną na $email i kliknij link, aby aktywować konto RareGister.';
  }

  @override
  String get recoverHelp =>
      'Podaj adres e-mail konta, aby otrzymać link do odzyskiwania.';

  @override
  String get recoverySent =>
      'Jeśli konto istnieje, wyślemy link. Sprawdź za kilka minut skrzynkę odbiorczą, spam i oferty.';

  @override
  String get resetHelp => 'Podaj nowe hasło, aby zakończyć odzyskiwanie konta.';

  @override
  String get passwordUpdated => 'Hasło zostało zmienione.';

  @override
  String get hidePassword => 'Ukryj hasło';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString polubień',
      few: '$countString polubienia',
      one: '$countString polubienie',
    );
    return '$_temp0';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Zobacz komentarze ($countString)';
  }

  @override
  String get hub => 'Centrum RareGister';

  @override
  String get hubInfo => 'Nowości, krótki przewodnik i stan aplikacji.';

  @override
  String get eventInfo => 'Twórz i odkrywaj zloty samochodowe.';

  @override
  String get adsBoosts => 'Reklamy i promocje';

  @override
  String get freeNow => 'Obecnie bezpłatne.';

  @override
  String get adminInfo => 'Stan aplikacji, skróty i moderacja.';

  @override
  String get monthlyInfo =>
      'Najpopularniejsze auta tego i poprzedniego miesiąca.';

  @override
  String get darkOn => 'Tryb ciemny jest aktywny.';

  @override
  String get lightOn => 'Tryb jasny jest aktywny.';

  @override
  String get approxOnly => 'Zapisywana jest tylko przybliżona lokalizacja.';

  @override
  String get locationOff => 'Opcjonalna lokalizacja jest domyślnie wyłączona.';

  @override
  String get alertsOn =>
      'Powiadomienia o polubieniach, komentarzach, obserwujących i wiadomościach są włączone.';

  @override
  String get alertsOff => 'Powiadomienia są wyłączone na tym urządzeniu.';

  @override
  String get deleteAccountInfo =>
      'Wymaga Edge Function lub bezpiecznego serwera. Zobacz README.';

  @override
  String get classicCar => 'Klasyk';

  @override
  String get sportsCar => 'Samochód sportowy';

  @override
  String get supercar => 'Supersamochód';

  @override
  String get hypercar => 'Hipersamochód';

  @override
  String get luxury => 'Luksusowy';

  @override
  String get modified => 'Modyfikowany';

  @override
  String get prototype => 'Prototyp';

  @override
  String get other => 'Inny';

  @override
  String get common => 'Pospolity';

  @override
  String get uncommon => 'Nietypowy';

  @override
  String get rare => 'Rzadki';

  @override
  String get veryRare => 'Bardzo rzadki';

  @override
  String get legendary => 'Legendarny';

  @override
  String get newLike => 'Nowe polubienie';

  @override
  String get newComment => 'Nowy komentarz';

  @override
  String get newFollower => 'Nowy obserwujący';

  @override
  String get newMessage => 'Nowa wiadomość';

  @override
  String likedPost(String actor) {
    return '$actor lubi Twój post.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor komentuje Twój post.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor teraz Cię obserwuje.';
  }

  @override
  String get make => 'Marka';

  @override
  String get model => 'Model';

  @override
  String get category => 'Kategoria';

  @override
  String get rarity => 'Rzadkość';

  @override
  String get description => 'Opis';

  @override
  String get optionalYear => 'Rok (opcjonalnie)';

  @override
  String get city => 'Miasto';

  @override
  String get optionalCity => 'Miasto (opcjonalnie)';

  @override
  String get state => 'Stan lub region';

  @override
  String get bio => 'Biogram';

  @override
  String get name => 'Nazwa';

  @override
  String get message => 'Wiadomość';

  @override
  String get messages => 'Wiadomości';

  @override
  String get followers => 'Obserwujący';

  @override
  String get following => 'Obserwowani';

  @override
  String get badges => 'Odznaki';

  @override
  String get posts => 'Posty';

  @override
  String get post => 'Post';

  @override
  String get saveChanges => 'Zapisz zmiany';

  @override
  String get remove => 'Usuń';

  @override
  String get delete => 'Usuń';

  @override
  String get edit => 'Edytuj';

  @override
  String get cancel => 'Anuluj';

  @override
  String get reply => 'Odpowiedz';

  @override
  String get report => 'Zgłoś';

  @override
  String get share => 'Udostępnij';

  @override
  String get send => 'Wyślij';

  @override
  String get camera => 'Aparat';

  @override
  String get photo => 'Zdjęcie';

  @override
  String get photos => 'Zdjęcia';

  @override
  String get video => 'Film';

  @override
  String get file => 'Plik';

  @override
  String get sightingDate => 'Data dostrzeżenia';

  @override
  String get approxLocation => 'Przybliżona lokalizacja';

  @override
  String get recover => 'Zresetuj hasło';

  @override
  String get newPassword => 'Nowe hasło';

  @override
  String get savePassword => 'Zapisz hasło';

  @override
  String get sendLink => 'Wyślij link';

  @override
  String get alreadyAccount => 'Mam już konto';

  @override
  String get createProfile => 'Utwórz profil';

  @override
  String get confirmEmail => 'Potwierdź adres e-mail';

  @override
  String get backLogin => 'Wróć do logowania';

  @override
  String get editEmail => 'Popraw adres e-mail';

  @override
  String get highlights => 'Wyróżnione';

  @override
  String get monthlyHighlights => 'Wyróżnienia miesiąca';

  @override
  String get ads => 'Reklamy';

  @override
  String get adminPanel => 'Panel administracyjny';

  @override
  String get clearCache => 'Wyczyść pamięć podręczną obrazów';

  @override
  String get deviceAlerts => 'Powiadomienia urządzenia';

  @override
  String get locationPrivacy => 'Prywatność lokalizacji';

  @override
  String get language => 'Język';

  @override
  String get systemLanguage => 'Użyj języka urządzenia';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get saveFailed => 'Nie udało się zapisać ustawienia.';

  @override
  String get feed => 'Aktualności';

  @override
  String get explore => 'Odkrywaj';

  @override
  String get publish => 'Opublikuj';

  @override
  String get map => 'Mapa';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Ustawienia';

  @override
  String get editProfile => 'Edytuj profil';

  @override
  String get saved => 'Zapisane posty';

  @override
  String get events => 'Wydarzenia';

  @override
  String get darkMode => 'Ciemny motyw';

  @override
  String get terms => 'Warunki użytkowania';

  @override
  String get privacy => 'Polityka prywatności';

  @override
  String get logout => 'Wyloguj się';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get createAccount => 'Utwórz konto';

  @override
  String get password => 'Hasło';

  @override
  String get email => 'Adres e-mail';

  @override
  String get username => 'Nazwa użytkownika';

  @override
  String get displayName => 'Nazwa wyświetlana';

  @override
  String get forgot => 'Nie pamiętasz hasła?';

  @override
  String get or => 'lub';

  @override
  String get back => 'Wstecz';

  @override
  String get continueGoogle => 'Kontynuuj z Google';

  @override
  String get continueApple => 'Kontynuuj z Apple';

  @override
  String get garage => 'Zaloguj się do garażu rzadkich aut';

  @override
  String get tagline => 'Rzadkie auta, prawdziwe spotkania';

  @override
  String get intro =>
      'Zapisuj spotkania, odkrywaj rzadkie auta i dziel się tymi, które warto zapamiętać.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get notifications => 'Powiadomienia';

  @override
  String get readAll => 'Oznacz wszystkie jako przeczytane';

  @override
  String get noAlerts => 'Nie masz jeszcze powiadomień.';

  @override
  String get alertError => 'Nie udało się wczytać powiadomień.';
}
