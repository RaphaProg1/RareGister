// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get nearby => 'Cerca de ti';

  @override
  String get yourMoment => 'Tu momento';

  @override
  String get emptyFeed => 'Todavía no hay publicaciones';

  @override
  String get emptyFeedInfo =>
      'Aquí aparecerán los coches que comparta la comunidad.';

  @override
  String get feedError => 'No se pudieron cargar las publicaciones.';

  @override
  String get enterEmail => 'Introduce tu correo electrónico.';

  @override
  String get invalidEmail => 'Introduce un correo válido.';

  @override
  String get shortPassword => 'Usa al menos 8 caracteres.';

  @override
  String get mixedPassword => 'Incluye letras y números en tu contraseña.';

  @override
  String get invalidUsername =>
      'Usa entre 3 y 24 caracteres: letras latinas, números, puntos o guiones bajos.';

  @override
  String get browserSignIn => 'Termina de iniciar sesión en el navegador.';

  @override
  String get browserSignup => 'Completa el registro en el navegador.';

  @override
  String get emailSent => 'Correo de confirmación enviado';

  @override
  String activateEmail(String email) {
    return 'Abre el mensaje enviado a $email y sigue el enlace para activar tu cuenta RareGister.';
  }

  @override
  String get recoverHelp =>
      'Introduce tu correo para recibir un enlace de recuperación.';

  @override
  String get recoverySent =>
      'Si la cuenta existe, enviaremos un enlace. Revisa tu bandeja de entrada, spam y promociones; puede tardar unos minutos.';

  @override
  String get resetHelp =>
      'Introduce una contraseña nueva para recuperar tu cuenta.';

  @override
  String get passwordUpdated => 'Contraseña actualizada.';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Me gusta';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $countString comentarios',
      one: 'Ver $countString comentario',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Centro RareGister';

  @override
  String get hubInfo => 'Novedades, guía rápida y estado de la app.';

  @override
  String get eventInfo => 'Crea y descubre encuentros de coches.';

  @override
  String get adsBoosts => 'Anuncios y promociones';

  @override
  String get freeNow => 'Gratis por ahora.';

  @override
  String get adminInfo => 'Estado, accesos directos y moderación.';

  @override
  String get monthlyInfo =>
      'Los coches con más Me gusta de este mes y el anterior.';

  @override
  String get darkOn => 'Modo oscuro activo.';

  @override
  String get lightOn => 'Modo claro activo.';

  @override
  String get approxOnly => 'Solo se guardan ubicaciones aproximadas.';

  @override
  String get locationOff =>
      'La ubicación opcional está desactivada por defecto.';

  @override
  String get alertsOn =>
      'Avisos activos para Me gusta, comentarios, seguidores y mensajes.';

  @override
  String get alertsOff => 'Avisos desactivados en este dispositivo.';

  @override
  String get deleteAccountInfo =>
      'Requiere una Edge Function o un servidor seguro. Consulta el README.';

  @override
  String get classicCar => 'Clásico';

  @override
  String get sportsCar => 'Deportivo';

  @override
  String get supercar => 'Superdeportivo';

  @override
  String get hypercar => 'Hiperdeportivo';

  @override
  String get luxury => 'Lujo';

  @override
  String get modified => 'Modificado';

  @override
  String get prototype => 'Prototipo';

  @override
  String get other => 'Otro';

  @override
  String get common => 'Común';

  @override
  String get uncommon => 'Poco común';

  @override
  String get rare => 'Raro';

  @override
  String get veryRare => 'Muy raro';

  @override
  String get legendary => 'Legendario';

  @override
  String get newLike => 'Nuevo Me gusta';

  @override
  String get newComment => 'Nuevo comentario';

  @override
  String get newFollower => 'Nuevo seguidor';

  @override
  String get newMessage => 'Nuevo mensaje';

  @override
  String likedPost(String actor) {
    return 'A $actor le gustó tu publicación.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor comentó tu publicación.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor ha empezado a seguirte.';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get category => 'Categoría';

  @override
  String get rarity => 'Rareza';

  @override
  String get description => 'Descripción';

  @override
  String get optionalYear => 'Año (opcional)';

  @override
  String get city => 'Ciudad';

  @override
  String get optionalCity => 'Ciudad (opcional)';

  @override
  String get state => 'Estado o región';

  @override
  String get bio => 'Biografía';

  @override
  String get name => 'Nombre';

  @override
  String get message => 'Mensaje';

  @override
  String get messages => 'Mensajes';

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'Siguiendo';

  @override
  String get badges => 'Insignias';

  @override
  String get posts => 'Publicaciones';

  @override
  String get post => 'Publicación';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get remove => 'Quitar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reply => 'Responder';

  @override
  String get report => 'Denunciar';

  @override
  String get share => 'Compartir';

  @override
  String get send => 'Enviar';

  @override
  String get camera => 'Cámara';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Fotos';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Archivo';

  @override
  String get sightingDate => 'Fecha del avistamiento';

  @override
  String get approxLocation => 'Ubicación aproximada';

  @override
  String get recover => 'Restablecer contraseña';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get savePassword => 'Guardar contraseña';

  @override
  String get sendLink => 'Enviar enlace';

  @override
  String get alreadyAccount => 'Ya tengo una cuenta';

  @override
  String get createProfile => 'Crea tu perfil';

  @override
  String get confirmEmail => 'Confirma tu correo';

  @override
  String get backLogin => 'Volver al inicio de sesión';

  @override
  String get editEmail => 'Corregir correo';

  @override
  String get highlights => 'Destacados';

  @override
  String get monthlyHighlights => 'Destacados del mes';

  @override
  String get ads => 'Anuncios';

  @override
  String get adminPanel => 'Panel de administración';

  @override
  String get clearCache => 'Borrar caché de imágenes';

  @override
  String get deviceAlerts => 'Notificaciones del dispositivo';

  @override
  String get locationPrivacy => 'Privacidad de ubicación';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Usar el idioma del dispositivo';

  @override
  String get confirm => 'Confirmar';

  @override
  String get saveFailed => 'No se pudo guardar la preferencia.';

  @override
  String get feed => 'Inicio';

  @override
  String get explore => 'Explorar';

  @override
  String get publish => 'Publicar';

  @override
  String get map => 'Mapa';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Ajustes';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get saved => 'Publicaciones guardadas';

  @override
  String get events => 'Eventos';

  @override
  String get darkMode => 'Tema oscuro';

  @override
  String get terms => 'Condiciones de uso';

  @override
  String get privacy => 'Política de privacidad';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get password => 'Contraseña';

  @override
  String get email => 'Correo electrónico';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get displayName => 'Nombre visible';

  @override
  String get forgot => '¿Olvidaste tu contraseña?';

  @override
  String get or => 'o';

  @override
  String get back => 'Volver';

  @override
  String get continueGoogle => 'Continuar con Google';

  @override
  String get continueApple => 'Continuar con Apple';

  @override
  String get garage => 'Entra en tu garaje de rarezas';

  @override
  String get tagline => 'Coches raros, avistamientos reales';

  @override
  String get intro =>
      'Registra avistamientos, descubre rarezas y comparte coches inolvidables.';

  @override
  String get retry => 'Reintentar';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get readAll => 'Marcar todas como leídas';

  @override
  String get noAlerts => 'Aún no tienes notificaciones.';

  @override
  String get alertError => 'No se pudieron cargar las notificaciones.';
}
