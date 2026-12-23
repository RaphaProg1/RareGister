// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get nearby => 'À proximité';

  @override
  String get yourMoment => 'Votre moment';

  @override
  String get emptyFeed => 'Aucune publication pour le moment';

  @override
  String get emptyFeedInfo =>
      'Les voitures partagées par la communauté apparaîtront ici.';

  @override
  String get feedError => 'Impossible de charger le fil.';

  @override
  String get enterEmail => 'Saisissez votre adresse e-mail.';

  @override
  String get invalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get shortPassword => 'Utilisez au moins 8 caractères.';

  @override
  String get mixedPassword =>
      'Utilisez des lettres et des chiffres dans votre mot de passe.';

  @override
  String get invalidUsername =>
      'Utilisez 3 à 24 caractères : lettres latines, chiffres, points ou tirets bas.';

  @override
  String get browserSignIn => 'Terminez la connexion dans votre navigateur.';

  @override
  String get browserSignup => 'Terminez l’inscription dans votre navigateur.';

  @override
  String get emailSent => 'E-mail de confirmation envoyé';

  @override
  String activateEmail(String email) {
    return 'Ouvrez le message envoyé à $email et suivez le lien pour activer votre compte RareGister.';
  }

  @override
  String get recoverHelp =>
      'Saisissez votre adresse e-mail pour recevoir un lien de récupération.';

  @override
  String get recoverySent =>
      'Si le compte existe, nous enverrons un lien. Vérifiez vos messages, spams et promotions dans quelques minutes.';

  @override
  String get resetHelp =>
      'Saisissez un nouveau mot de passe pour récupérer votre compte.';

  @override
  String get passwordUpdated => 'Mot de passe mis à jour.';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString mentions J’aime';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $countString commentaires',
      one: 'Voir $countString commentaire',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Espace RareGister';

  @override
  String get hubInfo => 'Actualités, guide rapide et état de l’application.';

  @override
  String get eventInfo => 'Créez et découvrez des rassemblements automobiles.';

  @override
  String get adsBoosts => 'Annonces et promotions';

  @override
  String get freeNow => 'Gratuit pour le moment.';

  @override
  String get adminInfo => 'État, raccourcis et modération.';

  @override
  String get monthlyInfo =>
      'Les voitures les plus aimées ce mois-ci et le mois dernier.';

  @override
  String get darkOn => 'Mode sombre activé.';

  @override
  String get lightOn => 'Mode clair activé.';

  @override
  String get approxOnly =>
      'Seules les positions approximatives sont enregistrées.';

  @override
  String get locationOff =>
      'La localisation facultative est désactivée par défaut.';

  @override
  String get alertsOn =>
      'Alertes activées pour les mentions J’aime, commentaires, abonnés et messages.';

  @override
  String get alertsOff => 'Alertes désactivées sur cet appareil.';

  @override
  String get deleteAccountInfo =>
      'Nécessite une Edge Function ou un serveur sécurisé. Voir le README.';

  @override
  String get classicCar => 'Voiture de collection';

  @override
  String get sportsCar => 'Sportive';

  @override
  String get supercar => 'Supercar';

  @override
  String get hypercar => 'Hypercar';

  @override
  String get luxury => 'Luxe';

  @override
  String get modified => 'Préparée';

  @override
  String get prototype => 'Prototype';

  @override
  String get other => 'Autre';

  @override
  String get common => 'Courant';

  @override
  String get uncommon => 'Peu courant';

  @override
  String get rare => 'Rare';

  @override
  String get veryRare => 'Très rare';

  @override
  String get legendary => 'Légendaire';

  @override
  String get newLike => 'Nouveau J’aime';

  @override
  String get newComment => 'Nouveau commentaire';

  @override
  String get newFollower => 'Nouvel abonné';

  @override
  String get newMessage => 'Nouveau message';

  @override
  String likedPost(String actor) {
    return '$actor aime votre publication.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor a commenté votre publication.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor vous suit désormais.';
  }

  @override
  String get make => 'Marque';

  @override
  String get model => 'Modèle';

  @override
  String get category => 'Catégorie';

  @override
  String get rarity => 'Rareté';

  @override
  String get description => 'Description';

  @override
  String get optionalYear => 'Année (facultatif)';

  @override
  String get city => 'Ville';

  @override
  String get optionalCity => 'Ville (facultatif)';

  @override
  String get state => 'État ou région';

  @override
  String get bio => 'Biographie';

  @override
  String get name => 'Nom';

  @override
  String get message => 'Message';

  @override
  String get messages => 'Messages';

  @override
  String get followers => 'Abonnés';

  @override
  String get following => 'Abonnements';

  @override
  String get badges => 'Badges';

  @override
  String get posts => 'Publications';

  @override
  String get post => 'Publication';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get remove => 'Retirer';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get cancel => 'Annuler';

  @override
  String get reply => 'Répondre';

  @override
  String get report => 'Signaler';

  @override
  String get share => 'Partager';

  @override
  String get send => 'Envoyer';

  @override
  String get camera => 'Appareil photo';

  @override
  String get photo => 'Photo';

  @override
  String get photos => 'Photos';

  @override
  String get video => 'Vidéo';

  @override
  String get file => 'Fichier';

  @override
  String get sightingDate => 'Date de l’observation';

  @override
  String get approxLocation => 'Position approximative';

  @override
  String get recover => 'Réinitialiser le mot de passe';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get savePassword => 'Enregistrer le mot de passe';

  @override
  String get sendLink => 'Envoyer le lien';

  @override
  String get alreadyAccount => 'J’ai déjà un compte';

  @override
  String get createProfile => 'Créez votre profil';

  @override
  String get confirmEmail => 'Confirmez votre adresse e-mail';

  @override
  String get backLogin => 'Revenir à la connexion';

  @override
  String get editEmail => 'Corriger l’adresse e-mail';

  @override
  String get highlights => 'À la une';

  @override
  String get monthlyHighlights => 'À la une ce mois-ci';

  @override
  String get ads => 'Annonces';

  @override
  String get adminPanel => 'Administration';

  @override
  String get clearCache => 'Vider le cache des images';

  @override
  String get deviceAlerts => 'Notifications de l’appareil';

  @override
  String get locationPrivacy => 'Confidentialité de la position';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Utiliser la langue de l’appareil';

  @override
  String get confirm => 'Confirmer';

  @override
  String get saveFailed => 'Impossible d’enregistrer la préférence.';

  @override
  String get feed => 'Fil';

  @override
  String get explore => 'Explorer';

  @override
  String get publish => 'Publier';

  @override
  String get map => 'Carte';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Réglages';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get saved => 'Publications enregistrées';

  @override
  String get events => 'Événements';

  @override
  String get darkMode => 'Thème sombre';

  @override
  String get terms => 'Conditions d’utilisation';

  @override
  String get privacy => 'Politique de confidentialité';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get password => 'Mot de passe';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get username => 'Nom d’utilisateur';

  @override
  String get displayName => 'Nom affiché';

  @override
  String get forgot => 'Mot de passe oublié ?';

  @override
  String get or => 'ou';

  @override
  String get back => 'Retour';

  @override
  String get continueGoogle => 'Continuer avec Google';

  @override
  String get continueApple => 'Continuer avec Apple';

  @override
  String get garage => 'Retrouvez votre garage de voitures rares';

  @override
  String get tagline => 'Voitures rares, rencontres réelles';

  @override
  String get intro =>
      'Notez vos rencontres, découvrez des voitures rares et partagez celles qui vous marquent.';

  @override
  String get retry => 'Réessayer';

  @override
  String get notifications => 'Notifications';

  @override
  String get readAll => 'Tout marquer comme lu';

  @override
  String get noAlerts => 'Aucune notification pour le moment.';

  @override
  String get alertError => 'Impossible de charger les notifications.';
}
