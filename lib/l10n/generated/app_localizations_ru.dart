// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get nearby => 'Рядом';

  @override
  String get yourMoment => 'Ваш момент';

  @override
  String get emptyFeed => 'Публикаций пока нет';

  @override
  String get emptyFeedInfo =>
      'Здесь появятся автомобили участников сообщества.';

  @override
  String get feedError => 'Не удалось загрузить ленту.';

  @override
  String get enterEmail => 'Введите адрес электронной почты.';

  @override
  String get invalidEmail => 'Введите действительный адрес почты.';

  @override
  String get shortPassword => 'Используйте не менее 8 символов.';

  @override
  String get mixedPassword => 'Используйте буквы и цифры в пароле.';

  @override
  String get invalidUsername =>
      'Используйте 3–24 символа: латинские буквы, цифры, точки или подчёркивания.';

  @override
  String get browserSignIn => 'Завершите вход в браузере.';

  @override
  String get browserSignup => 'Завершите регистрацию в браузере.';

  @override
  String get emailSent => 'Письмо для подтверждения отправлено';

  @override
  String activateEmail(String email) {
    return 'Откройте письмо на $email и перейдите по ссылке для активации аккаунта RareGister.';
  }

  @override
  String get recoverHelp =>
      'Введите адрес почты для получения ссылки восстановления.';

  @override
  String get recoverySent =>
      'Если аккаунт существует, мы отправим ссылку. Через несколько минут проверьте входящие, спам и рассылки.';

  @override
  String get resetHelp => 'Введите новый пароль для восстановления аккаунта.';

  @override
  String get passwordUpdated => 'Пароль обновлён.';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString отметки',
      many: '$countString отметок',
      few: '$countString отметки',
      one: '$countString отметка',
    );
    return '$_temp0';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Комментарии: $countString';
  }

  @override
  String get hub => 'Центр RareGister';

  @override
  String get hubInfo => 'Новости, краткое руководство и статус приложения.';

  @override
  String get eventInfo => 'Создавайте и находите автовстречи.';

  @override
  String get adsBoosts => 'Объявления и продвижение';

  @override
  String get freeNow => 'Пока бесплатно.';

  @override
  String get adminInfo => 'Статус, быстрый доступ и модерация.';

  @override
  String get monthlyInfo => 'Самые популярные авто этого и прошлого месяца.';

  @override
  String get darkOn => 'Включена тёмная тема.';

  @override
  String get lightOn => 'Включена светлая тема.';

  @override
  String get approxOnly => 'Сохраняется только примерное местоположение.';

  @override
  String get locationOff => 'По умолчанию геолокация отключена.';

  @override
  String get alertsOn =>
      'Включены уведомления об отметках, комментариях, подписках и сообщениях.';

  @override
  String get alertsOff => 'Уведомления на этом устройстве отключены.';

  @override
  String get deleteAccountInfo =>
      'Требуется Edge Function или защищённый сервер. См. README.';

  @override
  String get classicCar => 'Классика';

  @override
  String get sportsCar => 'Спорткар';

  @override
  String get supercar => 'Суперкар';

  @override
  String get hypercar => 'Гиперкар';

  @override
  String get luxury => 'Люкс';

  @override
  String get modified => 'Тюнинг';

  @override
  String get prototype => 'Прототип';

  @override
  String get other => 'Другое';

  @override
  String get common => 'Обычный';

  @override
  String get uncommon => 'Необычный';

  @override
  String get rare => 'Редкий';

  @override
  String get veryRare => 'Очень редкий';

  @override
  String get legendary => 'Легендарный';

  @override
  String get newLike => 'Новая отметка «Нравится»';

  @override
  String get newComment => 'Новый комментарий';

  @override
  String get newFollower => 'Новый подписчик';

  @override
  String get newMessage => 'Новое сообщение';

  @override
  String likedPost(String actor) {
    return '$actor нравится ваша публикация.';
  }

  @override
  String commentedPost(String actor) {
    return 'Комментарий от $actor к вашей публикации.';
  }

  @override
  String startedFollowing(String actor) {
    return 'Теперь $actor подписан на вас.';
  }

  @override
  String get make => 'Марка';

  @override
  String get model => 'Модель';

  @override
  String get category => 'Категория';

  @override
  String get rarity => 'Редкость';

  @override
  String get description => 'Описание';

  @override
  String get optionalYear => 'Год (необязательно)';

  @override
  String get city => 'Город';

  @override
  String get optionalCity => 'Город (необязательно)';

  @override
  String get state => 'Регион';

  @override
  String get bio => 'О себе';

  @override
  String get name => 'Имя';

  @override
  String get message => 'Сообщение';

  @override
  String get messages => 'Сообщения';

  @override
  String get followers => 'Подписчики';

  @override
  String get following => 'Подписки';

  @override
  String get badges => 'Значки';

  @override
  String get posts => 'Публикации';

  @override
  String get post => 'Публикация';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get remove => 'Убрать';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get cancel => 'Отмена';

  @override
  String get reply => 'Ответить';

  @override
  String get report => 'Пожаловаться';

  @override
  String get share => 'Поделиться';

  @override
  String get send => 'Отправить';

  @override
  String get camera => 'Камера';

  @override
  String get photo => 'Фото';

  @override
  String get photos => 'Фото';

  @override
  String get video => 'Видео';

  @override
  String get file => 'Файл';

  @override
  String get sightingDate => 'Дата наблюдения';

  @override
  String get approxLocation => 'Примерное местоположение';

  @override
  String get recover => 'Сбросить пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get savePassword => 'Сохранить пароль';

  @override
  String get sendLink => 'Отправить ссылку';

  @override
  String get alreadyAccount => 'У меня уже есть аккаунт';

  @override
  String get createProfile => 'Создайте профиль';

  @override
  String get confirmEmail => 'Подтвердите почту';

  @override
  String get backLogin => 'Вернуться ко входу';

  @override
  String get editEmail => 'Исправить адрес';

  @override
  String get highlights => 'Лучшее';

  @override
  String get monthlyHighlights => 'Лучшее за месяц';

  @override
  String get ads => 'Объявления';

  @override
  String get adminPanel => 'Панель управления';

  @override
  String get clearCache => 'Очистить кеш изображений';

  @override
  String get deviceAlerts => 'Уведомления устройства';

  @override
  String get locationPrivacy => 'Конфиденциальность геопозиции';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Использовать язык устройства';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get saveFailed => 'Не удалось сохранить настройку.';

  @override
  String get feed => 'Лента';

  @override
  String get explore => 'Поиск';

  @override
  String get publish => 'Создать';

  @override
  String get map => 'Карта';

  @override
  String get profile => 'Профиль';

  @override
  String get settings => 'Настройки';

  @override
  String get editProfile => 'Изменить профиль';

  @override
  String get saved => 'Сохранённые публикации';

  @override
  String get events => 'События';

  @override
  String get darkMode => 'Тёмная тема';

  @override
  String get terms => 'Условия использования';

  @override
  String get privacy => 'Политика конфиденциальности';

  @override
  String get logout => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get signIn => 'Войти';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get password => 'Пароль';

  @override
  String get email => 'Электронная почта';

  @override
  String get username => 'Имя пользователя';

  @override
  String get displayName => 'Отображаемое имя';

  @override
  String get forgot => 'Забыли пароль?';

  @override
  String get or => 'или';

  @override
  String get back => 'Назад';

  @override
  String get continueGoogle => 'Продолжить с Google';

  @override
  String get continueApple => 'Продолжить с Apple';

  @override
  String get garage => 'Войдите в свой гараж редких авто';

  @override
  String get tagline => 'Редкие авто, реальные встречи';

  @override
  String get intro =>
      'Отмечайте встречи, находите редкие авто и делитесь самыми запоминающимися.';

  @override
  String get retry => 'Повторить';

  @override
  String get notifications => 'Уведомления';

  @override
  String get readAll => 'Отметить все как прочитанные';

  @override
  String get noAlerts => 'Уведомлений пока нет.';

  @override
  String get alertError => 'Не удалось загрузить уведомления.';
}
