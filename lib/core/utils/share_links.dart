class ShareLinks {
  const ShareLinks._();

  static String postWeb(String postId) =>
      'https://raregister.netlify.app/posts/$postId';

  static String postDeepLink(String postId) => 'raregister:///posts/$postId';

  static String postText({required String title, required String postId}) {
    return 'Veja $title no RareGister\n\n${postWeb(postId)}';
  }
}
