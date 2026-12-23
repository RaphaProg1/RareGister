// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get nearby => '近くの車';

  @override
  String get yourMoment => 'あなたのモーメント';

  @override
  String get emptyFeed => '投稿はまだありません';

  @override
  String get emptyFeedInfo => 'コミュニティが投稿した車がここに表示されます。';

  @override
  String get feedError => 'フィードを読み込めませんでした。';

  @override
  String get enterEmail => 'メールアドレスを入力してください。';

  @override
  String get invalidEmail => '有効なメールアドレスを入力してください。';

  @override
  String get shortPassword => '8文字以上で入力してください。';

  @override
  String get mixedPassword => 'パスワードには英字と数字を含めてください。';

  @override
  String get invalidUsername => '半角英数字、ピリオド、アンダースコアを3〜24文字で入力してください。';

  @override
  String get browserSignIn => 'ブラウザでログインを完了してください。';

  @override
  String get browserSignup => 'ブラウザで登録を完了してください。';

  @override
  String get emailSent => '確認メールを送信しました';

  @override
  String activateEmail(String email) {
    return '$email に届いたメールのリンクから RareGister アカウントを有効にしてください。';
  }

  @override
  String get recoverHelp => 'アカウントのメールアドレスを入力すると再設定リンクが届きます。';

  @override
  String get recoverySent =>
      '該当するアカウントにリンクを送信します。数分後に受信箱や迷惑メール、プロモーションをご確認ください。';

  @override
  String get resetHelp => '新しいパスワードを入力してアカウントを復元してください。';

  @override
  String get passwordUpdated => 'パスワードを更新しました。';

  @override
  String get hidePassword => 'パスワードを隠す';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'いいね $countString件';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'コメント$countString件を見る';
  }

  @override
  String get hub => 'RareGister ハブ';

  @override
  String get hubInfo => '新着情報、使い方、アプリの状態。';

  @override
  String get eventInfo => '車の集まりを作成・検索。';

  @override
  String get adsBoosts => '広告とプロモーション';

  @override
  String get freeNow => '現在は無料です。';

  @override
  String get adminInfo => 'アプリの状態、ショートカット、モデレーション。';

  @override
  String get monthlyInfo => '今月と先月の人気車。';

  @override
  String get darkOn => 'ダークモードが有効です。';

  @override
  String get lightOn => 'ライトモードが有効です。';

  @override
  String get approxOnly => 'おおよその位置のみ保存します。';

  @override
  String get locationOff => '位置情報は初期状態で無効です。';

  @override
  String get alertsOn => 'いいね、コメント、フォロー、メッセージの通知が有効です。';

  @override
  String get alertsOff => 'この端末の通知は無効です。';

  @override
  String get deleteAccountInfo =>
      'Edge Function または安全なバックエンドが必要です。README を参照してください。';

  @override
  String get classicCar => 'クラシックカー';

  @override
  String get sportsCar => 'スポーツカー';

  @override
  String get supercar => 'スーパーカー';

  @override
  String get hypercar => 'ハイパーカー';

  @override
  String get luxury => '高級車';

  @override
  String get modified => 'カスタムカー';

  @override
  String get prototype => 'プロトタイプ';

  @override
  String get other => 'その他';

  @override
  String get common => '一般的';

  @override
  String get uncommon => 'やや珍しい';

  @override
  String get rare => '希少';

  @override
  String get veryRare => '非常に希少';

  @override
  String get legendary => '伝説級';

  @override
  String get newLike => '新しい「いいね」';

  @override
  String get newComment => '新しいコメント';

  @override
  String get newFollower => '新しいフォロワー';

  @override
  String get newMessage => '新しいメッセージ';

  @override
  String likedPost(String actor) {
    return '$actorさんが投稿に「いいね」しました。';
  }

  @override
  String commentedPost(String actor) {
    return '$actorさんが投稿にコメントしました。';
  }

  @override
  String startedFollowing(String actor) {
    return '$actorさんがフォローしました。';
  }

  @override
  String get make => 'メーカー';

  @override
  String get model => 'モデル';

  @override
  String get category => 'カテゴリー';

  @override
  String get rarity => '希少度';

  @override
  String get description => '説明';

  @override
  String get optionalYear => '年式（任意）';

  @override
  String get city => '都市';

  @override
  String get optionalCity => '都市（任意）';

  @override
  String get state => '州・地域';

  @override
  String get bio => '自己紹介';

  @override
  String get name => '名前';

  @override
  String get message => 'メッセージ';

  @override
  String get messages => 'メッセージ';

  @override
  String get followers => 'フォロワー';

  @override
  String get following => 'フォロー中';

  @override
  String get badges => 'バッジ';

  @override
  String get posts => '投稿';

  @override
  String get post => '投稿';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get remove => '削除';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get cancel => 'キャンセル';

  @override
  String get reply => '返信';

  @override
  String get report => '通報';

  @override
  String get share => '共有';

  @override
  String get send => '送信';

  @override
  String get camera => 'カメラ';

  @override
  String get photo => '写真';

  @override
  String get photos => '写真';

  @override
  String get video => '動画';

  @override
  String get file => 'ファイル';

  @override
  String get sightingDate => '目撃日';

  @override
  String get approxLocation => 'おおよその位置';

  @override
  String get recover => 'パスワードを再設定';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get savePassword => 'パスワードを保存';

  @override
  String get sendLink => 'リンクを送信';

  @override
  String get alreadyAccount => 'アカウントをお持ちの方';

  @override
  String get createProfile => 'プロフィールを作成';

  @override
  String get confirmEmail => 'メールアドレスを確認';

  @override
  String get backLogin => 'ログインに戻る';

  @override
  String get editEmail => 'アドレスを修正';

  @override
  String get highlights => '注目';

  @override
  String get monthlyHighlights => '今月の注目';

  @override
  String get ads => '広告';

  @override
  String get adminPanel => '管理パネル';

  @override
  String get clearCache => '画像キャッシュを消去';

  @override
  String get deviceAlerts => '端末の通知';

  @override
  String get locationPrivacy => '位置情報のプライバシー';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => '端末の言語を使用';

  @override
  String get confirm => '確定';

  @override
  String get saveFailed => '設定を保存できませんでした。';

  @override
  String get feed => 'フィード';

  @override
  String get explore => '見つける';

  @override
  String get publish => '投稿';

  @override
  String get map => '地図';

  @override
  String get profile => 'プロフィール';

  @override
  String get settings => '設定';

  @override
  String get editProfile => 'プロフィールを編集';

  @override
  String get saved => '保存した投稿';

  @override
  String get events => 'イベント';

  @override
  String get darkMode => 'ダークテーマ';

  @override
  String get terms => '利用規約';

  @override
  String get privacy => 'プライバシーポリシー';

  @override
  String get logout => 'ログアウト';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get signIn => 'ログイン';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get password => 'パスワード';

  @override
  String get email => 'メールアドレス';

  @override
  String get username => 'ユーザー名';

  @override
  String get displayName => '表示名';

  @override
  String get forgot => 'パスワードをお忘れですか？';

  @override
  String get or => 'または';

  @override
  String get back => '戻る';

  @override
  String get continueGoogle => 'Google で続行';

  @override
  String get continueApple => 'Apple で続行';

  @override
  String get garage => 'レアカーのガレージにログイン';

  @override
  String get tagline => '希少車との本当の出会い';

  @override
  String get intro => '目撃した車を記録し、希少車を見つけ、記憶に残る一台を共有しましょう。';

  @override
  String get retry => '再試行';

  @override
  String get notifications => '通知';

  @override
  String get readAll => 'すべて既読にする';

  @override
  String get noAlerts => '通知はまだありません。';

  @override
  String get alertError => '通知を読み込めませんでした。';
}
