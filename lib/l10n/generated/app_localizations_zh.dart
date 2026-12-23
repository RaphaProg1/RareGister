// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get nearby => '附近';

  @override
  String get yourMoment => '你的瞬间';

  @override
  String get emptyFeed => '暂无帖子';

  @override
  String get emptyFeedInfo => '社区分享的车辆将显示在这里。';

  @override
  String get feedError => '无法加载动态。';

  @override
  String get enterEmail => '请输入邮箱地址。';

  @override
  String get invalidEmail => '请输入有效的邮箱地址。';

  @override
  String get shortPassword => '请至少输入 8 个字符。';

  @override
  String get mixedPassword => '密码须包含字母和数字。';

  @override
  String get invalidUsername => '请输入 3 至 24 个字符：拉丁字母、数字、点或下划线。';

  @override
  String get browserSignIn => '请在浏览器中完成登录。';

  @override
  String get browserSignup => '请在浏览器中完成注册。';

  @override
  String get emailSent => '确认邮件已发送';

  @override
  String activateEmail(String email) {
    return '打开寄至 $email 的邮件，点击链接激活 RareGister 账号。';
  }

  @override
  String get recoverHelp => '输入账号邮箱以接收恢复链接。';

  @override
  String get recoverySent => '若账号存在，我们会发送链接。请稍后查看收件箱、垃圾邮件和推广邮件。';

  @override
  String get resetHelp => '输入新密码以完成账号恢复。';

  @override
  String get passwordUpdated => '密码已更新。';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get showPassword => '显示密码';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 个赞';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '查看 $countString 条评论';
  }

  @override
  String get hub => 'RareGister 中心';

  @override
  String get hubInfo => '新闻、快速指南和应用状态。';

  @override
  String get eventInfo => '创建和发现车友聚会。';

  @override
  String get adsBoosts => '广告与推广';

  @override
  String get freeNow => '目前免费。';

  @override
  String get adminInfo => '应用状态、快捷方式和审核。';

  @override
  String get monthlyInfo => '本月和上月最受欢迎的汽车。';

  @override
  String get darkOn => '深色模式已开启。';

  @override
  String get lightOn => '浅色模式已开启。';

  @override
  String get approxOnly => '仅保存大致位置。';

  @override
  String get locationOff => '可选位置默认关闭。';

  @override
  String get alertsOn => '已开启点赞、评论、关注和消息提醒。';

  @override
  String get alertsOff => '此设备的提醒已关闭。';

  @override
  String get deleteAccountInfo => '需要 Edge Function 或安全的后端。请参阅 README。';

  @override
  String get classicCar => '经典车';

  @override
  String get sportsCar => '跑车';

  @override
  String get supercar => '超级跑车';

  @override
  String get hypercar => '顶级超跑';

  @override
  String get luxury => '豪华车';

  @override
  String get modified => '改装车';

  @override
  String get prototype => '原型车';

  @override
  String get other => '其他';

  @override
  String get common => '常见';

  @override
  String get uncommon => '少见';

  @override
  String get rare => '稀有';

  @override
  String get veryRare => '非常稀有';

  @override
  String get legendary => '传奇';

  @override
  String get newLike => '新的点赞';

  @override
  String get newComment => '新评论';

  @override
  String get newFollower => '新粉丝';

  @override
  String get newMessage => '新消息';

  @override
  String likedPost(String actor) {
    return '$actor 赞了你的帖子。';
  }

  @override
  String commentedPost(String actor) {
    return '$actor 评论了你的帖子。';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor 关注了你。';
  }

  @override
  String get make => '品牌';

  @override
  String get model => '车型';

  @override
  String get category => '类别';

  @override
  String get rarity => '稀有度';

  @override
  String get description => '描述';

  @override
  String get optionalYear => '年份（选填）';

  @override
  String get city => '城市';

  @override
  String get optionalCity => '城市（选填）';

  @override
  String get state => '州或地区';

  @override
  String get bio => '简介';

  @override
  String get name => '名称';

  @override
  String get message => '消息';

  @override
  String get messages => '消息';

  @override
  String get followers => '粉丝';

  @override
  String get following => '正在关注';

  @override
  String get badges => '徽章';

  @override
  String get posts => '帖子';

  @override
  String get post => '帖子';

  @override
  String get saveChanges => '保存更改';

  @override
  String get remove => '移除';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get cancel => '取消';

  @override
  String get reply => '回复';

  @override
  String get report => '举报';

  @override
  String get share => '分享';

  @override
  String get send => '发送';

  @override
  String get camera => '相机';

  @override
  String get photo => '照片';

  @override
  String get photos => '照片';

  @override
  String get video => '视频';

  @override
  String get file => '文件';

  @override
  String get sightingDate => '发现日期';

  @override
  String get approxLocation => '大致位置';

  @override
  String get recover => '重置密码';

  @override
  String get newPassword => '新密码';

  @override
  String get savePassword => '保存密码';

  @override
  String get sendLink => '发送链接';

  @override
  String get alreadyAccount => '我已有账号';

  @override
  String get createProfile => '创建个人资料';

  @override
  String get confirmEmail => '确认邮箱';

  @override
  String get backLogin => '返回登录';

  @override
  String get editEmail => '修改邮箱';

  @override
  String get highlights => '精选';

  @override
  String get monthlyHighlights => '本月精选';

  @override
  String get ads => '广告';

  @override
  String get adminPanel => '管理面板';

  @override
  String get clearCache => '清除图片缓存';

  @override
  String get deviceAlerts => '设备通知';

  @override
  String get locationPrivacy => '位置隐私';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '使用设备语言';

  @override
  String get confirm => '确认';

  @override
  String get saveFailed => '无法保存偏好设置。';

  @override
  String get feed => '动态';

  @override
  String get explore => '发现';

  @override
  String get publish => '发布';

  @override
  String get map => '地图';

  @override
  String get profile => '个人资料';

  @override
  String get settings => '设置';

  @override
  String get editProfile => '编辑个人资料';

  @override
  String get saved => '收藏的帖子';

  @override
  String get events => '活动';

  @override
  String get darkMode => '深色主题';

  @override
  String get terms => '使用条款';

  @override
  String get privacy => '隐私政策';

  @override
  String get logout => '退出登录';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get signIn => '登录';

  @override
  String get createAccount => '创建账号';

  @override
  String get password => '密码';

  @override
  String get email => '电子邮箱';

  @override
  String get username => '用户名';

  @override
  String get displayName => '显示名称';

  @override
  String get forgot => '忘记密码？';

  @override
  String get or => '或';

  @override
  String get back => '返回';

  @override
  String get continueGoogle => '使用 Google 继续';

  @override
  String get continueApple => '使用 Apple 继续';

  @override
  String get garage => '登录你的珍稀车库';

  @override
  String get tagline => '珍稀好车，真实偶遇';

  @override
  String get intro => '记录偶遇，发现珍稀车型，分享值得铭记的好车。';

  @override
  String get retry => '重试';

  @override
  String get notifications => '通知';

  @override
  String get readAll => '全部标为已读';

  @override
  String get noAlerts => '暂无通知。';

  @override
  String get alertError => '无法加载通知。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get nearby => '附近';

  @override
  String get yourMoment => '你的瞬间';

  @override
  String get emptyFeed => '暂无帖子';

  @override
  String get emptyFeedInfo => '社区分享的车辆将显示在这里。';

  @override
  String get feedError => '无法加载动态。';

  @override
  String get enterEmail => '请输入邮箱地址。';

  @override
  String get invalidEmail => '请输入有效的邮箱地址。';

  @override
  String get shortPassword => '请至少输入 8 个字符。';

  @override
  String get mixedPassword => '密码须包含字母和数字。';

  @override
  String get invalidUsername => '请输入 3 至 24 个字符：拉丁字母、数字、点或下划线。';

  @override
  String get browserSignIn => '请在浏览器中完成登录。';

  @override
  String get browserSignup => '请在浏览器中完成注册。';

  @override
  String get emailSent => '确认邮件已发送';

  @override
  String activateEmail(String email) {
    return '打开寄至 $email 的邮件，点击链接激活 RareGister 账号。';
  }

  @override
  String get recoverHelp => '输入账号邮箱以接收恢复链接。';

  @override
  String get recoverySent => '若账号存在，我们会发送链接。请稍后查看收件箱、垃圾邮件和推广邮件。';

  @override
  String get resetHelp => '输入新密码以完成账号恢复。';

  @override
  String get passwordUpdated => '密码已更新。';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get showPassword => '显示密码';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 个赞';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '查看 $countString 条评论';
  }

  @override
  String get hub => 'RareGister 中心';

  @override
  String get hubInfo => '新闻、快速指南和应用状态。';

  @override
  String get eventInfo => '创建和发现车友聚会。';

  @override
  String get adsBoosts => '广告与推广';

  @override
  String get freeNow => '目前免费。';

  @override
  String get adminInfo => '应用状态、快捷方式和审核。';

  @override
  String get monthlyInfo => '本月和上月最受欢迎的汽车。';

  @override
  String get darkOn => '深色模式已开启。';

  @override
  String get lightOn => '浅色模式已开启。';

  @override
  String get approxOnly => '仅保存大致位置。';

  @override
  String get locationOff => '可选位置默认关闭。';

  @override
  String get alertsOn => '已开启点赞、评论、关注和消息提醒。';

  @override
  String get alertsOff => '此设备的提醒已关闭。';

  @override
  String get deleteAccountInfo => '需要 Edge Function 或安全的后端。请参阅 README。';

  @override
  String get classicCar => '经典车';

  @override
  String get sportsCar => '跑车';

  @override
  String get supercar => '超级跑车';

  @override
  String get hypercar => '顶级超跑';

  @override
  String get luxury => '豪华车';

  @override
  String get modified => '改装车';

  @override
  String get prototype => '原型车';

  @override
  String get other => '其他';

  @override
  String get common => '常见';

  @override
  String get uncommon => '少见';

  @override
  String get rare => '稀有';

  @override
  String get veryRare => '非常稀有';

  @override
  String get legendary => '传奇';

  @override
  String get newLike => '新的点赞';

  @override
  String get newComment => '新评论';

  @override
  String get newFollower => '新粉丝';

  @override
  String get newMessage => '新消息';

  @override
  String likedPost(String actor) {
    return '$actor 赞了你的帖子。';
  }

  @override
  String commentedPost(String actor) {
    return '$actor 评论了你的帖子。';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor 关注了你。';
  }

  @override
  String get make => '品牌';

  @override
  String get model => '车型';

  @override
  String get category => '类别';

  @override
  String get rarity => '稀有度';

  @override
  String get description => '描述';

  @override
  String get optionalYear => '年份（选填）';

  @override
  String get city => '城市';

  @override
  String get optionalCity => '城市（选填）';

  @override
  String get state => '州或地区';

  @override
  String get bio => '简介';

  @override
  String get name => '名称';

  @override
  String get message => '消息';

  @override
  String get messages => '消息';

  @override
  String get followers => '粉丝';

  @override
  String get following => '正在关注';

  @override
  String get badges => '徽章';

  @override
  String get posts => '帖子';

  @override
  String get post => '帖子';

  @override
  String get saveChanges => '保存更改';

  @override
  String get remove => '移除';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get cancel => '取消';

  @override
  String get reply => '回复';

  @override
  String get report => '举报';

  @override
  String get share => '分享';

  @override
  String get send => '发送';

  @override
  String get camera => '相机';

  @override
  String get photo => '照片';

  @override
  String get photos => '照片';

  @override
  String get video => '视频';

  @override
  String get file => '文件';

  @override
  String get sightingDate => '发现日期';

  @override
  String get approxLocation => '大致位置';

  @override
  String get recover => '重置密码';

  @override
  String get newPassword => '新密码';

  @override
  String get savePassword => '保存密码';

  @override
  String get sendLink => '发送链接';

  @override
  String get alreadyAccount => '我已有账号';

  @override
  String get createProfile => '创建个人资料';

  @override
  String get confirmEmail => '确认邮箱';

  @override
  String get backLogin => '返回登录';

  @override
  String get editEmail => '修改邮箱';

  @override
  String get highlights => '精选';

  @override
  String get monthlyHighlights => '本月精选';

  @override
  String get ads => '广告';

  @override
  String get adminPanel => '管理面板';

  @override
  String get clearCache => '清除图片缓存';

  @override
  String get deviceAlerts => '设备通知';

  @override
  String get locationPrivacy => '位置隐私';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '使用设备语言';

  @override
  String get confirm => '确认';

  @override
  String get saveFailed => '无法保存偏好设置。';

  @override
  String get feed => '动态';

  @override
  String get explore => '发现';

  @override
  String get publish => '发布';

  @override
  String get map => '地图';

  @override
  String get profile => '个人资料';

  @override
  String get settings => '设置';

  @override
  String get editProfile => '编辑个人资料';

  @override
  String get saved => '收藏的帖子';

  @override
  String get events => '活动';

  @override
  String get darkMode => '深色主题';

  @override
  String get terms => '使用条款';

  @override
  String get privacy => '隐私政策';

  @override
  String get logout => '退出登录';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get signIn => '登录';

  @override
  String get createAccount => '创建账号';

  @override
  String get password => '密码';

  @override
  String get email => '电子邮箱';

  @override
  String get username => '用户名';

  @override
  String get displayName => '显示名称';

  @override
  String get forgot => '忘记密码？';

  @override
  String get or => '或';

  @override
  String get back => '返回';

  @override
  String get continueGoogle => '使用 Google 继续';

  @override
  String get continueApple => '使用 Apple 继续';

  @override
  String get garage => '登录你的珍稀车库';

  @override
  String get tagline => '珍稀好车，真实偶遇';

  @override
  String get intro => '记录偶遇，发现珍稀车型，分享值得铭记的好车。';

  @override
  String get retry => '重试';

  @override
  String get notifications => '通知';

  @override
  String get readAll => '全部标为已读';

  @override
  String get noAlerts => '暂无通知。';

  @override
  String get alertError => '无法加载通知。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get nearby => '附近';

  @override
  String get yourMoment => '你的動態';

  @override
  String get emptyFeed => '目前沒有貼文';

  @override
  String get emptyFeedInfo => '社群分享的車輛將顯示在這裡。';

  @override
  String get feedError => '無法載入動態。';

  @override
  String get enterEmail => '請輸入電子郵件地址。';

  @override
  String get invalidEmail => '請輸入有效的電子郵件地址。';

  @override
  String get shortPassword => '請至少輸入 8 個字元。';

  @override
  String get mixedPassword => '密碼須包含字母和數字。';

  @override
  String get invalidUsername => '請輸入 3 至 24 個字元：拉丁字母、數字、句點或底線。';

  @override
  String get browserSignIn => '請在瀏覽器中完成登入。';

  @override
  String get browserSignup => '請在瀏覽器中完成註冊。';

  @override
  String get emailSent => '確認郵件已寄出';

  @override
  String activateEmail(String email) {
    return '開啟寄至 $email 的郵件，點選連結啟用 RareGister 帳號。';
  }

  @override
  String get recoverHelp => '輸入帳號電子郵件以接收復原連結。';

  @override
  String get recoverySent => '若帳號存在，我們會寄出連結。請稍後查看收件匣、垃圾郵件和促銷郵件。';

  @override
  String get resetHelp => '輸入新密碼以完成帳號復原。';

  @override
  String get passwordUpdated => '密碼已更新。';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get showPassword => '顯示密碼';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 個讚';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '查看 $countString 則留言';
  }

  @override
  String get hub => 'RareGister 中心';

  @override
  String get hubInfo => '最新消息、快速指南和應用程式狀態。';

  @override
  String get eventInfo => '建立及探索車友聚會。';

  @override
  String get adsBoosts => '廣告與推廣';

  @override
  String get freeNow => '目前免費。';

  @override
  String get adminInfo => '應用程式狀態、捷徑與審核。';

  @override
  String get monthlyInfo => '本月與上月最受歡迎的車。';

  @override
  String get darkOn => '深色模式已開啟。';

  @override
  String get lightOn => '淺色模式已開啟。';

  @override
  String get approxOnly => '僅儲存大約位置。';

  @override
  String get locationOff => '選用位置預設為關閉。';

  @override
  String get alertsOn => '已開啟按讚、留言、追蹤和訊息提醒。';

  @override
  String get alertsOff => '此裝置的提醒已關閉。';

  @override
  String get deleteAccountInfo => '需要 Edge Function 或安全的後端。請參閱 README。';

  @override
  String get classicCar => '經典車';

  @override
  String get sportsCar => '跑車';

  @override
  String get supercar => '超級跑車';

  @override
  String get hypercar => '頂級超跑';

  @override
  String get luxury => '豪華車';

  @override
  String get modified => '改裝車';

  @override
  String get prototype => '原型車';

  @override
  String get other => '其他';

  @override
  String get common => '常見';

  @override
  String get uncommon => '少見';

  @override
  String get rare => '稀有';

  @override
  String get veryRare => '非常稀有';

  @override
  String get legendary => '傳奇';

  @override
  String get newLike => '新的讚';

  @override
  String get newComment => '新留言';

  @override
  String get newFollower => '新粉絲';

  @override
  String get newMessage => '新訊息';

  @override
  String likedPost(String actor) {
    return '$actor 對你的貼文按了讚。';
  }

  @override
  String commentedPost(String actor) {
    return '$actor 在你的貼文下留言。';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor 開始追蹤你了。';
  }

  @override
  String get make => '廠牌';

  @override
  String get model => '車型';

  @override
  String get category => '類別';

  @override
  String get rarity => '稀有度';

  @override
  String get description => '描述';

  @override
  String get optionalYear => '年份（選填）';

  @override
  String get city => '城市';

  @override
  String get optionalCity => '城市（選填）';

  @override
  String get state => '州或地區';

  @override
  String get bio => '簡介';

  @override
  String get name => '名稱';

  @override
  String get message => '訊息';

  @override
  String get messages => '訊息';

  @override
  String get followers => '粉絲';

  @override
  String get following => '追蹤中';

  @override
  String get badges => '徽章';

  @override
  String get posts => '貼文';

  @override
  String get post => '貼文';

  @override
  String get saveChanges => '儲存變更';

  @override
  String get remove => '移除';

  @override
  String get delete => '刪除';

  @override
  String get edit => '編輯';

  @override
  String get cancel => '取消';

  @override
  String get reply => '回覆';

  @override
  String get report => '檢舉';

  @override
  String get share => '分享';

  @override
  String get send => '傳送';

  @override
  String get camera => '相機';

  @override
  String get photo => '相片';

  @override
  String get photos => '相片';

  @override
  String get video => '影片';

  @override
  String get file => '檔案';

  @override
  String get sightingDate => '目擊日期';

  @override
  String get approxLocation => '大約位置';

  @override
  String get recover => '重設密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get savePassword => '儲存密碼';

  @override
  String get sendLink => '傳送連結';

  @override
  String get alreadyAccount => '我已有帳號';

  @override
  String get createProfile => '建立個人檔案';

  @override
  String get confirmEmail => '確認電子郵件';

  @override
  String get backLogin => '返回登入';

  @override
  String get editEmail => '修改電子郵件';

  @override
  String get highlights => '精選';

  @override
  String get monthlyHighlights => '本月精選';

  @override
  String get ads => '廣告';

  @override
  String get adminPanel => '管理面板';

  @override
  String get clearCache => '清除圖片快取';

  @override
  String get deviceAlerts => '裝置通知';

  @override
  String get locationPrivacy => '位置隱私';

  @override
  String get language => '語言';

  @override
  String get systemLanguage => '使用裝置語言';

  @override
  String get confirm => '確認';

  @override
  String get saveFailed => '無法儲存偏好設定。';

  @override
  String get feed => '動態';

  @override
  String get explore => '探索';

  @override
  String get publish => '發佈';

  @override
  String get map => '地圖';

  @override
  String get profile => '個人檔案';

  @override
  String get settings => '設定';

  @override
  String get editProfile => '編輯個人檔案';

  @override
  String get saved => '收藏的貼文';

  @override
  String get events => '活動';

  @override
  String get darkMode => '深色主題';

  @override
  String get terms => '使用條款';

  @override
  String get privacy => '隱私權政策';

  @override
  String get logout => '登出';

  @override
  String get deleteAccount => '刪除帳號';

  @override
  String get signIn => '登入';

  @override
  String get createAccount => '建立帳號';

  @override
  String get password => '密碼';

  @override
  String get email => '電子郵件';

  @override
  String get username => '使用者名稱';

  @override
  String get displayName => '顯示名稱';

  @override
  String get forgot => '忘記密碼？';

  @override
  String get or => '或';

  @override
  String get back => '返回';

  @override
  String get continueGoogle => '使用 Google 繼續';

  @override
  String get continueApple => '使用 Apple 繼續';

  @override
  String get garage => '登入你的珍稀車庫';

  @override
  String get tagline => '珍稀好車，真實巧遇';

  @override
  String get intro => '記錄巧遇，發現珍稀車款，分享值得回味的好車。';

  @override
  String get retry => '再試一次';

  @override
  String get notifications => '通知';

  @override
  String get readAll => '全部標為已讀';

  @override
  String get noAlerts => '目前沒有通知。';

  @override
  String get alertError => '無法載入通知。';
}
