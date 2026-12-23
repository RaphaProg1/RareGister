// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get nearby => '내 주변';

  @override
  String get yourMoment => '내 모먼트';

  @override
  String get emptyFeed => '아직 게시물이 없습니다';

  @override
  String get emptyFeedInfo => '커뮤니티에서 공유한 차량이 여기에 표시됩니다.';

  @override
  String get feedError => '피드를 불러올 수 없습니다.';

  @override
  String get enterEmail => '이메일 주소를 입력하세요.';

  @override
  String get invalidEmail => '올바른 이메일 주소를 입력하세요.';

  @override
  String get shortPassword => '8자 이상 입력하세요.';

  @override
  String get mixedPassword => '비밀번호에 영문자와 숫자를 포함하세요.';

  @override
  String get invalidUsername => '영문자, 숫자, 마침표, 밑줄을 사용해 3~24자로 입력하세요.';

  @override
  String get browserSignIn => '브라우저에서 로그인을 완료하세요.';

  @override
  String get browserSignup => '브라우저에서 가입을 완료하세요.';

  @override
  String get emailSent => '확인 이메일을 보냈습니다';

  @override
  String activateEmail(String email) {
    return '$email로 보낸 이메일의 링크를 눌러 RareGister 계정을 활성화하세요.';
  }

  @override
  String get recoverHelp => '계정 이메일을 입력하면 복구 링크를 받을 수 있습니다.';

  @override
  String get recoverySent =>
      '계정이 있다면 링크를 보냅니다. 잠시 후 받은편지함, 스팸함 및 프로모션함을 확인하세요.';

  @override
  String get resetHelp => '새 비밀번호를 입력하여 계정 복구를 완료하세요.';

  @override
  String get passwordUpdated => '비밀번호가 변경되었습니다.';

  @override
  String get hidePassword => '비밀번호 숨기기';

  @override
  String get showPassword => '비밀번호 표시';

  @override
  String likeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '좋아요 $countString개';
  }

  @override
  String viewComments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '댓글 $countString개 보기';
  }

  @override
  String get hub => 'RareGister 센터';

  @override
  String get hubInfo => '새 소식, 간편 안내 및 앱 상태.';

  @override
  String get eventInfo => '자동차 모임을 만들고 찾아보세요.';

  @override
  String get adsBoosts => '광고 및 홍보';

  @override
  String get freeNow => '현재 무료입니다.';

  @override
  String get adminInfo => '앱 상태, 바로가기 및 관리.';

  @override
  String get monthlyInfo => '이번 달과 지난달의 인기 차량.';

  @override
  String get darkOn => '다크 모드 사용 중.';

  @override
  String get lightOn => '라이트 모드 사용 중.';

  @override
  String get approxOnly => '대략적인 위치만 저장합니다.';

  @override
  String get locationOff => '선택적 위치 정보는 기본적으로 꺼져 있습니다.';

  @override
  String get alertsOn => '좋아요, 댓글, 팔로우 및 메시지 알림이 켜져 있습니다.';

  @override
  String get alertsOff => '이 기기의 알림이 꺼져 있습니다.';

  @override
  String get deleteAccountInfo =>
      'Edge Function 또는 안전한 백엔드가 필요합니다. README를 참조하세요.';

  @override
  String get classicCar => '클래식카';

  @override
  String get sportsCar => '스포츠카';

  @override
  String get supercar => '슈퍼카';

  @override
  String get hypercar => '하이퍼카';

  @override
  String get luxury => '럭셔리카';

  @override
  String get modified => '튜닝카';

  @override
  String get prototype => '프로토타입';

  @override
  String get other => '기타';

  @override
  String get common => '흔함';

  @override
  String get uncommon => '흔치 않음';

  @override
  String get rare => '희귀';

  @override
  String get veryRare => '매우 희귀';

  @override
  String get legendary => '전설';

  @override
  String get newLike => '새 좋아요';

  @override
  String get newComment => '새 댓글';

  @override
  String get newFollower => '새 팔로워';

  @override
  String get newMessage => '새 메시지';

  @override
  String likedPost(String actor) {
    return '$actor님이 게시물을 좋아합니다.';
  }

  @override
  String commentedPost(String actor) {
    return '$actor님이 게시물에 댓글을 남겼습니다.';
  }

  @override
  String startedFollowing(String actor) {
    return '$actor님이 회원님을 팔로우합니다.';
  }

  @override
  String get make => '제조사';

  @override
  String get model => '모델';

  @override
  String get category => '카테고리';

  @override
  String get rarity => '희귀도';

  @override
  String get description => '설명';

  @override
  String get optionalYear => '연식(선택)';

  @override
  String get city => '도시';

  @override
  String get optionalCity => '도시(선택)';

  @override
  String get state => '주 또는 지역';

  @override
  String get bio => '소개';

  @override
  String get name => '이름';

  @override
  String get message => '메시지';

  @override
  String get messages => '메시지';

  @override
  String get followers => '팔로워';

  @override
  String get following => '팔로잉';

  @override
  String get badges => '배지';

  @override
  String get posts => '게시물';

  @override
  String get post => '게시물';

  @override
  String get saveChanges => '변경 사항 저장';

  @override
  String get remove => '제거';

  @override
  String get delete => '삭제';

  @override
  String get edit => '편집';

  @override
  String get cancel => '취소';

  @override
  String get reply => '답글';

  @override
  String get report => '신고';

  @override
  String get share => '공유';

  @override
  String get send => '보내기';

  @override
  String get camera => '카메라';

  @override
  String get photo => '사진';

  @override
  String get photos => '사진';

  @override
  String get video => '동영상';

  @override
  String get file => '파일';

  @override
  String get sightingDate => '목격 날짜';

  @override
  String get approxLocation => '대략적인 위치';

  @override
  String get recover => '비밀번호 재설정';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get savePassword => '비밀번호 저장';

  @override
  String get sendLink => '링크 보내기';

  @override
  String get alreadyAccount => '이미 계정이 있어요';

  @override
  String get createProfile => '프로필 만들기';

  @override
  String get confirmEmail => '이메일 확인';

  @override
  String get backLogin => '로그인으로 돌아가기';

  @override
  String get editEmail => '이메일 주소 수정';

  @override
  String get highlights => '하이라이트';

  @override
  String get monthlyHighlights => '이달의 하이라이트';

  @override
  String get ads => '광고';

  @override
  String get adminPanel => '관리 패널';

  @override
  String get clearCache => '이미지 캐시 지우기';

  @override
  String get deviceAlerts => '기기 알림';

  @override
  String get locationPrivacy => '위치 정보 보호';

  @override
  String get language => '언어';

  @override
  String get systemLanguage => '기기 언어 사용';

  @override
  String get confirm => '확인';

  @override
  String get saveFailed => '설정을 저장하지 못했습니다.';

  @override
  String get feed => '피드';

  @override
  String get explore => '탐색';

  @override
  String get publish => '게시';

  @override
  String get map => '지도';

  @override
  String get profile => '프로필';

  @override
  String get settings => '설정';

  @override
  String get editProfile => '프로필 수정';

  @override
  String get saved => '저장한 게시물';

  @override
  String get events => '이벤트';

  @override
  String get darkMode => '어두운 테마';

  @override
  String get terms => '이용약관';

  @override
  String get privacy => '개인정보 처리방침';

  @override
  String get logout => '로그아웃';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get signIn => '로그인';

  @override
  String get createAccount => '계정 만들기';

  @override
  String get password => '비밀번호';

  @override
  String get email => '이메일';

  @override
  String get username => '사용자 이름';

  @override
  String get displayName => '표시 이름';

  @override
  String get forgot => '비밀번호를 잊으셨나요?';

  @override
  String get or => '또는';

  @override
  String get back => '뒤로';

  @override
  String get continueGoogle => 'Google로 계속';

  @override
  String get continueApple => 'Apple로 계속';

  @override
  String get garage => '희귀 차량 차고에 로그인하세요';

  @override
  String get tagline => '희귀한 차, 실제 목격담';

  @override
  String get intro => '목격한 차를 기록하고 희귀한 차를 발견하며 기억에 남는 차를 공유하세요.';

  @override
  String get retry => '다시 시도';

  @override
  String get notifications => '알림';

  @override
  String get readAll => '모두 읽음으로 표시';

  @override
  String get noAlerts => '아직 알림이 없습니다.';

  @override
  String get alertError => '알림을 불러올 수 없습니다.';
}
