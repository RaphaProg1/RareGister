// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get nearby => 'Perto de você';

  @override
  String get yourMoment => 'Seu momento';

  @override
  String get emptyFeed => 'Nada por aqui ainda';

  @override
  String get emptyFeedInfo =>
      'Quando usuários publicarem carros, eles aparecerão aqui.';

  @override
  String get feedError => 'Não foi possível carregar o feed.';

  @override
  String get enterEmail => 'Informe seu e-mail.';

  @override
  String get invalidEmail => 'Use um e-mail válido.';

  @override
  String get shortPassword => 'A senha precisa ter pelo menos 8 caracteres.';

  @override
  String get mixedPassword => 'Use letras e números na senha.';

  @override
  String get invalidUsername =>
      'Use 3 a 24 caracteres: letras, números, ponto ou underline.';

  @override
  String get browserSignIn => 'Conclua o login no navegador.';

  @override
  String get browserSignup => 'Conclua o cadastro no navegador.';

  @override
  String get emailSent => 'Enviamos um e-mail de confirmação';

  @override
  String activateEmail(String email) {
    return 'Abra a caixa de entrada de $email e toque no link para ativar sua conta RareGister.';
  }

  @override
  String get recoverHelp =>
      'Informe o e-mail da sua conta para receber o link de recuperação.';

  @override
  String get recoverySent =>
      'Se o e-mail existir, enviaremos o link. Confira entrada, spam e promoções; o Gmail pode atrasar alguns minutos.';

  @override
  String get resetHelp =>
      'Digite uma nova senha para concluir a recuperação da conta.';

  @override
  String get passwordUpdated => 'Senha atualizada.';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString curtidas',
      one: '$countString curtida',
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
      other: 'Ver $countString comentários',
      one: 'Ver $countString comentário',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Central RareGister';

  @override
  String get hubInfo => 'Novidades, guia rápido e status do app.';

  @override
  String get eventInfo => 'Criar e descobrir encontros automotivos.';

  @override
  String get adsBoosts => 'Anúncios e turbinamentos';

  @override
  String get freeNow => 'Gratuito por enquanto.';

  @override
  String get adminInfo => 'Status, atalhos e moderação do app.';

  @override
  String get monthlyInfo => 'Carros mais curtidos agora e no mês passado.';

  @override
  String get darkOn => 'Modo escuro ativo.';

  @override
  String get lightOn => 'Modo claro ativo.';

  @override
  String get approxOnly => 'O app salva apenas pontos aproximados.';

  @override
  String get locationOff => 'Localização opcional desativada por padrão.';

  @override
  String get alertsOn =>
      'Alertas ligados para curtidas, comentários, seguidores e mensagens.';

  @override
  String get alertsOff => 'Alertas desligados neste aparelho.';

  @override
  String get deleteAccountInfo =>
      'Requer Edge Function ou backend seguro. Veja o README.';

  @override
  String get classicCar => 'Clássico';

  @override
  String get sportsCar => 'Esportivo';

  @override
  String get supercar => 'Supercarro';

  @override
  String get hypercar => 'Hipercarro';

  @override
  String get luxury => 'Luxo';

  @override
  String get modified => 'Modificado';

  @override
  String get prototype => 'Protótipo';

  @override
  String get other => 'Outro';

  @override
  String get common => 'Comum';

  @override
  String get uncommon => 'Incomum';

  @override
  String get rare => 'Raro';

  @override
  String get veryRare => 'Muito raro';

  @override
  String get legendary => 'Lendário';

  @override
  String get newLike => 'Nova curtida';

  @override
  String get newComment => 'Novo comentário';

  @override
  String get newFollower => 'Novo seguidor';

  @override
  String get newMessage => 'Nova mensagem';

  @override
  String likedPost(String actor) {
    return '$actor curtiu sua publicação.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor comentou na sua publicação.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor começou a seguir você.';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get category => 'Categoria';

  @override
  String get rarity => 'Raridade';

  @override
  String get description => 'Descrição';

  @override
  String get optionalYear => 'Ano opcional';

  @override
  String get city => 'Cidade';

  @override
  String get optionalCity => 'Cidade opcional';

  @override
  String get state => 'Estado';

  @override
  String get bio => 'Biografia';

  @override
  String get name => 'Nome';

  @override
  String get message => 'Mensagem';

  @override
  String get messages => 'Mensagens';

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'Seguindo';

  @override
  String get badges => 'Selos';

  @override
  String get posts => 'Publicações';

  @override
  String get post => 'Publicação';

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get remove => 'Remover';

  @override
  String get delete => 'Apagar';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reply => 'Responder';

  @override
  String get report => 'Denunciar';

  @override
  String get share => 'Compartilhar';

  @override
  String get send => 'Enviar';

  @override
  String get camera => 'Câmera';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Fotos';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Arquivo';

  @override
  String get sightingDate => 'Data do avistamento';

  @override
  String get approxLocation => 'Localização aproximada';

  @override
  String get recover => 'Recuperar senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get savePassword => 'Salvar senha';

  @override
  String get sendLink => 'Enviar link';

  @override
  String get alreadyAccount => 'Já tenho conta';

  @override
  String get createProfile => 'Crie seu perfil';

  @override
  String get confirmEmail => 'Confirme seu e-mail';

  @override
  String get backLogin => 'Voltar para o login';

  @override
  String get editEmail => 'Corrigir e-mail';

  @override
  String get highlights => 'Destaques';

  @override
  String get monthlyHighlights => 'Destaques do mês';

  @override
  String get ads => 'Anúncios';

  @override
  String get adminPanel => 'Painel de admin';

  @override
  String get clearCache => 'Limpar cache de imagens';

  @override
  String get deviceAlerts => 'Notificações do aparelho';

  @override
  String get locationPrivacy => 'Privacidade de localização';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Usar idioma do aparelho';

  @override
  String get confirm => 'Confirmar';

  @override
  String get saveFailed => 'Não foi possível salvar.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Explorar';

  @override
  String get publish => 'Publicar';

  @override
  String get map => 'Mapa';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get saved => 'Publicações salvas';

  @override
  String get events => 'Eventos';

  @override
  String get darkMode => 'Tema escuro';

  @override
  String get terms => 'Termos de uso';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get logout => 'Sair da conta';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get signIn => 'Entrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get password => 'Senha';

  @override
  String get email => 'E-mail';

  @override
  String get username => 'Nome de usuário';

  @override
  String get displayName => 'Nome de exibição';

  @override
  String get forgot => 'Esqueci minha senha';

  @override
  String get or => 'ou';

  @override
  String get back => 'Voltar';

  @override
  String get continueGoogle => 'Continuar com Google';

  @override
  String get continueApple => 'Continuar com Apple';

  @override
  String get garage => 'Acesse sua garagem rara';

  @override
  String get tagline => 'carros raros, vistos de verdade';

  @override
  String get intro =>
      'Registre avistamentos, descubra raridades e compartilhe máquinas que merecem ser lembradas.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get notifications => 'Notificações';

  @override
  String get readAll => 'Ler todas';

  @override
  String get noAlerts => 'Você ainda não tem notificações.';

  @override
  String get alertError => 'Não foi possível carregar notificações.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get nearby => 'Perto de você';

  @override
  String get yourMoment => 'Seu momento';

  @override
  String get emptyFeed => 'Nada por aqui ainda';

  @override
  String get emptyFeedInfo =>
      'Quando usuários publicarem carros, eles aparecerão aqui.';

  @override
  String get feedError => 'Não foi possível carregar o feed.';

  @override
  String get enterEmail => 'Informe seu e-mail.';

  @override
  String get invalidEmail => 'Use um e-mail válido.';

  @override
  String get shortPassword => 'A senha precisa ter pelo menos 8 caracteres.';

  @override
  String get mixedPassword => 'Use letras e números na senha.';

  @override
  String get invalidUsername =>
      'Use 3 a 24 caracteres: letras, números, ponto ou underline.';

  @override
  String get browserSignIn => 'Conclua o login no navegador.';

  @override
  String get browserSignup => 'Conclua o cadastro no navegador.';

  @override
  String get emailSent => 'Enviamos um e-mail de confirmação';

  @override
  String activateEmail(String email) {
    return 'Abra a caixa de entrada de $email e toque no link para ativar sua conta RareGister.';
  }

  @override
  String get recoverHelp =>
      'Informe o e-mail da sua conta para receber o link de recuperação.';

  @override
  String get recoverySent =>
      'Se o e-mail existir, enviaremos o link. Confira entrada, spam e promoções; o Gmail pode atrasar alguns minutos.';

  @override
  String get resetHelp =>
      'Digite uma nova senha para concluir a recuperação da conta.';

  @override
  String get passwordUpdated => 'Senha atualizada.';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString curtidas',
      one: '$countString curtida',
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
      other: 'Ver $countString comentários',
      one: 'Ver $countString comentário',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Central RareGister';

  @override
  String get hubInfo => 'Novidades, guia rápido e status do app.';

  @override
  String get eventInfo => 'Criar e descobrir encontros automotivos.';

  @override
  String get adsBoosts => 'Anúncios e turbinamentos';

  @override
  String get freeNow => 'Gratuito por enquanto.';

  @override
  String get adminInfo => 'Status, atalhos e moderação do app.';

  @override
  String get monthlyInfo => 'Carros mais curtidos agora e no mês passado.';

  @override
  String get darkOn => 'Modo escuro ativo.';

  @override
  String get lightOn => 'Modo claro ativo.';

  @override
  String get approxOnly => 'O app salva apenas pontos aproximados.';

  @override
  String get locationOff => 'Localização opcional desativada por padrão.';

  @override
  String get alertsOn =>
      'Alertas ligados para curtidas, comentários, seguidores e mensagens.';

  @override
  String get alertsOff => 'Alertas desligados neste aparelho.';

  @override
  String get deleteAccountInfo =>
      'Requer Edge Function ou backend seguro. Veja o README.';

  @override
  String get classicCar => 'Clássico';

  @override
  String get sportsCar => 'Esportivo';

  @override
  String get supercar => 'Supercarro';

  @override
  String get hypercar => 'Hipercarro';

  @override
  String get luxury => 'Luxo';

  @override
  String get modified => 'Modificado';

  @override
  String get prototype => 'Protótipo';

  @override
  String get other => 'Outro';

  @override
  String get common => 'Comum';

  @override
  String get uncommon => 'Incomum';

  @override
  String get rare => 'Raro';

  @override
  String get veryRare => 'Muito raro';

  @override
  String get legendary => 'Lendário';

  @override
  String get newLike => 'Nova curtida';

  @override
  String get newComment => 'Novo comentário';

  @override
  String get newFollower => 'Novo seguidor';

  @override
  String get newMessage => 'Nova mensagem';

  @override
  String likedPost(String actor) {
    return '$actor curtiu sua publicação.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor comentou na sua publicação.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor começou a seguir você.';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get category => 'Categoria';

  @override
  String get rarity => 'Raridade';

  @override
  String get description => 'Descrição';

  @override
  String get optionalYear => 'Ano opcional';

  @override
  String get city => 'Cidade';

  @override
  String get optionalCity => 'Cidade opcional';

  @override
  String get state => 'Estado';

  @override
  String get bio => 'Biografia';

  @override
  String get name => 'Nome';

  @override
  String get message => 'Mensagem';

  @override
  String get messages => 'Mensagens';

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'Seguindo';

  @override
  String get badges => 'Selos';

  @override
  String get posts => 'Publicações';

  @override
  String get post => 'Publicação';

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get remove => 'Remover';

  @override
  String get delete => 'Apagar';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reply => 'Responder';

  @override
  String get report => 'Denunciar';

  @override
  String get share => 'Compartilhar';

  @override
  String get send => 'Enviar';

  @override
  String get camera => 'Câmera';

  @override
  String get photo => 'Foto';

  @override
  String get photos => 'Fotos';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Arquivo';

  @override
  String get sightingDate => 'Data do avistamento';

  @override
  String get approxLocation => 'Localização aproximada';

  @override
  String get recover => 'Recuperar senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get savePassword => 'Salvar senha';

  @override
  String get sendLink => 'Enviar link';

  @override
  String get alreadyAccount => 'Já tenho conta';

  @override
  String get createProfile => 'Crie seu perfil';

  @override
  String get confirmEmail => 'Confirme seu e-mail';

  @override
  String get backLogin => 'Voltar para o login';

  @override
  String get editEmail => 'Corrigir e-mail';

  @override
  String get highlights => 'Destaques';

  @override
  String get monthlyHighlights => 'Destaques do mês';

  @override
  String get ads => 'Anúncios';

  @override
  String get adminPanel => 'Painel de admin';

  @override
  String get clearCache => 'Limpar cache de imagens';

  @override
  String get deviceAlerts => 'Notificações do aparelho';

  @override
  String get locationPrivacy => 'Privacidade de localização';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Usar idioma do aparelho';

  @override
  String get confirm => 'Confirmar';

  @override
  String get saveFailed => 'Não foi possível salvar.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Explorar';

  @override
  String get publish => 'Publicar';

  @override
  String get map => 'Mapa';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get saved => 'Publicações salvas';

  @override
  String get events => 'Eventos';

  @override
  String get darkMode => 'Tema escuro';

  @override
  String get terms => 'Termos de uso';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get logout => 'Sair da conta';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get signIn => 'Entrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get password => 'Senha';

  @override
  String get email => 'E-mail';

  @override
  String get username => 'Nome de usuário';

  @override
  String get displayName => 'Nome de exibição';

  @override
  String get forgot => 'Esqueci minha senha';

  @override
  String get or => 'ou';

  @override
  String get back => 'Voltar';

  @override
  String get continueGoogle => 'Continuar com Google';

  @override
  String get continueApple => 'Continuar com Apple';

  @override
  String get garage => 'Acesse sua garagem rara';

  @override
  String get tagline => 'carros raros, vistos de verdade';

  @override
  String get intro =>
      'Registre avistamentos, descubra raridades e compartilhe máquinas que merecem ser lembradas.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get notifications => 'Notificações';

  @override
  String get readAll => 'Ler todas';

  @override
  String get noAlerts => 'Você ainda não tem notificações.';

  @override
  String get alertError => 'Não foi possível carregar notificações.';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get nearby => 'Perto de si';

  @override
  String get yourMoment => 'O seu momento';

  @override
  String get emptyFeed => 'Ainda não há publicações';

  @override
  String get emptyFeedInfo =>
      'Quando os utilizadores publicarem carros, aparecerão aqui.';

  @override
  String get feedError => 'Não foi possível carregar o feed.';

  @override
  String get enterEmail => 'Indique o seu e-mail.';

  @override
  String get invalidEmail => 'Introduza um e-mail válido.';

  @override
  String get shortPassword =>
      'A palavra-passe deve ter pelo menos 8 caracteres.';

  @override
  String get mixedPassword => 'Use letras e números na palavra-passe.';

  @override
  String get invalidUsername =>
      'Use entre 3 e 24 caracteres: letras, números, ponto ou sublinhado.';

  @override
  String get browserSignIn => 'Conclua o início de sessão no navegador.';

  @override
  String get browserSignup => 'Conclua o registo no navegador.';

  @override
  String get emailSent => 'Enviámos um e-mail de confirmação';

  @override
  String activateEmail(String email) {
    return 'Abra a caixa de entrada de $email e siga a ligação para ativar a sua conta RareGister.';
  }

  @override
  String get recoverHelp =>
      'Indique o e-mail da sua conta para receber a ligação de recuperação.';

  @override
  String get recoverySent =>
      'Se o e-mail existir, enviaremos a ligação. Verifique a caixa de entrada, o spam e as promoções.';

  @override
  String get resetHelp =>
      'Introduza uma nova palavra-passe para recuperar a conta.';

  @override
  String get passwordUpdated => 'Palavra-passe atualizada.';

  @override
  String get hidePassword => 'Ocultar palavra-passe';

  @override
  String get showPassword => 'Mostrar palavra-passe';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gostos',
      one: '$countString gosto',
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
      other: 'Ver $countString comentários',
      one: 'Ver $countString comentário',
    );
    return '$_temp0';
  }

  @override
  String get hub => 'Central RareGister';

  @override
  String get hubInfo => 'Novidades, guia rápido e estado da aplicação.';

  @override
  String get eventInfo => 'Criar e descobrir encontros de automóveis.';

  @override
  String get adsBoosts => 'Anúncios e promoções';

  @override
  String get freeNow => 'Gratuito de momento.';

  @override
  String get adminInfo => 'Estado, atalhos e moderação da aplicação.';

  @override
  String get monthlyInfo => 'Carros com mais gostos neste mês e no anterior.';

  @override
  String get darkOn => 'Modo escuro ativo.';

  @override
  String get lightOn => 'Modo claro ativo.';

  @override
  String get approxOnly =>
      'A aplicação guarda apenas localizações aproximadas.';

  @override
  String get locationOff => 'Localização opcional desativada por predefinição.';

  @override
  String get alertsOn =>
      'Avisos ativos para gostos, comentários, seguidores e mensagens.';

  @override
  String get alertsOff => 'Avisos desativados neste dispositivo.';

  @override
  String get deleteAccountInfo =>
      'Requer uma Edge Function ou um servidor seguro. Consulte o README.';

  @override
  String get classicCar => 'Clássico';

  @override
  String get sportsCar => 'Desportivo';

  @override
  String get supercar => 'Supercarro';

  @override
  String get hypercar => 'Hipercarro';

  @override
  String get luxury => 'Luxo';

  @override
  String get modified => 'Modificado';

  @override
  String get prototype => 'Protótipo';

  @override
  String get other => 'Outro';

  @override
  String get common => 'Comum';

  @override
  String get uncommon => 'Invulgar';

  @override
  String get rare => 'Raro';

  @override
  String get veryRare => 'Muito raro';

  @override
  String get legendary => 'Lendário';

  @override
  String get newLike => 'Novo gosto';

  @override
  String get newComment => 'Novo comentário';

  @override
  String get newFollower => 'Novo seguidor';

  @override
  String get newMessage => 'Nova mensagem';

  @override
  String likedPost(String actor) {
    return '$actor gostou da sua publicação.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor comentou a sua publicação.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor começou a seguir-te.';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get category => 'Categoria';

  @override
  String get rarity => 'Raridade';

  @override
  String get description => 'Descrição';

  @override
  String get optionalYear => 'Ano (opcional)';

  @override
  String get city => 'Cidade';

  @override
  String get optionalCity => 'Cidade (opcional)';

  @override
  String get state => 'Estado ou região';

  @override
  String get bio => 'Biografia';

  @override
  String get name => 'Nome';

  @override
  String get message => 'Mensagem';

  @override
  String get messages => 'Mensagens';

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'A seguir';

  @override
  String get badges => 'Distintivos';

  @override
  String get posts => 'Publicações';

  @override
  String get post => 'Publicação';

  @override
  String get saveChanges => 'Guardar alterações';

  @override
  String get remove => 'Remover';

  @override
  String get delete => 'Apagar';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reply => 'Responder';

  @override
  String get report => 'Denunciar';

  @override
  String get share => 'Partilhar';

  @override
  String get send => 'Enviar';

  @override
  String get camera => 'Câmara';

  @override
  String get photo => 'Fotografia';

  @override
  String get photos => 'Fotografias';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Ficheiro';

  @override
  String get sightingDate => 'Data do avistamento';

  @override
  String get approxLocation => 'Localização aproximada';

  @override
  String get recover => 'Recuperar palavra-passe';

  @override
  String get newPassword => 'Nova palavra-passe';

  @override
  String get savePassword => 'Guardar palavra-passe';

  @override
  String get sendLink => 'Enviar ligação';

  @override
  String get alreadyAccount => 'Já tenho conta';

  @override
  String get createProfile => 'Crie o seu perfil';

  @override
  String get confirmEmail => 'Confirme o seu e-mail';

  @override
  String get backLogin => 'Voltar ao início de sessão';

  @override
  String get editEmail => 'Corrigir e-mail';

  @override
  String get highlights => 'Destaques';

  @override
  String get monthlyHighlights => 'Destaques do mês';

  @override
  String get ads => 'Anúncios';

  @override
  String get adminPanel => 'Painel de administração';

  @override
  String get clearCache => 'Limpar cache de imagens';

  @override
  String get deviceAlerts => 'Notificações do dispositivo';

  @override
  String get locationPrivacy => 'Privacidade da localização';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Usar idioma do dispositivo';

  @override
  String get confirm => 'Confirmar';

  @override
  String get saveFailed => 'Não foi possível guardar.';

  @override
  String get feed => 'Feed';

  @override
  String get explore => 'Explorar';

  @override
  String get publish => 'Publicar';

  @override
  String get map => 'Mapa';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Definições';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get saved => 'Publicações guardadas';

  @override
  String get events => 'Eventos';

  @override
  String get darkMode => 'Tema escuro';

  @override
  String get terms => 'Termos de utilização';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get logout => 'Terminar sessão';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get signIn => 'Iniciar sessão';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get password => 'Palavra-passe';

  @override
  String get email => 'E-mail';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get displayName => 'Nome de apresentação';

  @override
  String get forgot => 'Esqueci-me da palavra-passe';

  @override
  String get or => 'ou';

  @override
  String get back => 'Voltar';

  @override
  String get continueGoogle => 'Continuar com Google';

  @override
  String get continueApple => 'Continuar com Apple';

  @override
  String get garage => 'Entre na sua garagem de raridades';

  @override
  String get tagline => 'carros raros, avistados de verdade';

  @override
  String get intro =>
      'Registe avistamentos, descubra raridades e partilhe máquinas que merecem ser recordadas.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get notifications => 'Notificações';

  @override
  String get readAll => 'Marcar todas como lidas';

  @override
  String get noAlerts => 'Ainda não tem notificações.';

  @override
  String get alertError => 'Não foi possível carregar as notificações.';
}
