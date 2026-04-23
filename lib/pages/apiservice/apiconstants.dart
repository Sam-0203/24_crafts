class ApiConstants {
  static const String baseUrl = "http://13.234.48.153/api";
  // static const String baseUrl = "http://15.207.115.2/api";

  // static const String baseUrl = "http://192.168.1.6:8005/api";
  // static const String baseUrl = "http://13.233.62.50/api/";

  //Artists
  static const String aLogin = '/core/login/';
  static const String sendOTP = '/core/send-otp/';
  static const String verifyOTP = '/core/verify-otp/';
  static const String create_artist = '/artists/register_Profile/';
  static const String get_profile_artist = '/artists/profile_me/';
  static const String upadate_profile = '/artists/update_artist/';
  static const String get_album = '/artists/albums/';
  static const String add_album = '/artists/albums/add/';
  static const String get_video = '/artists/videos/';
  static const String add_videos = '/artists/videos/add/';
  static const String get_org_post_list = '/artists/post_list/';
  static const String org_post_detailed = '/artists/post_detailed/';
  static const String artist_connect_org = '/artists/connect/';
  static const String artist_notification = '/artists/notifications/';
  static const String applied_count = "/artists/count/";
  static const String album_delete = "/artists/albums/remove/";
  static const String delete_video = "/artists/videos/remove/";
  static const String logout = '/artists/logout/';
  static const String deleteArtistAcount = '/artists/delete-account/';

  //Organization
  static const String create_acc_org = '/organizations/create_account/';
  static const String login_org = '/core/login/';
  static const String register_org = '/organizations/register_profile/';
  static const String get_org_profile = '/organizations/profile_me/';
  static const String update_org_profile = '/organizations/update/';
  static const String artist_list = '/organizations/list_artist/';
  static const String create_post = '/organizations/posts/create/';
  static const String like_unlike_profile = '/organizations/like_unlike/';
  static const String liked_list = '/organizations/liked_artists/';
  static const String artist_detiled_profie =
      '/organizations/view_artist_profile/';
  static const String org_artist_getalbum = '/organizations/albums/';
  static const String org_artist_getvideos = '/organizations/videos/';
  static const String org_message_to_artist = '/organizations/send_message/';
  static const String org_notification = '/organizations/notifications/';
  static const String org_logout = '/organizations/logout/';
  static const String deleteOrgAcount = '/organizations/delete-account/';

  //categories
  static const String intrest_category = '/core/interests/';
  static const String languages = '/core/languages/';
  static const String platforms_category = '/core/platforms/';
  static const String about_us = '/core/aboutus/';
  static const String privacy_policy = '/core/privacy/';
  static const String terms_conditions = '/core/terms_conditions/';
}
