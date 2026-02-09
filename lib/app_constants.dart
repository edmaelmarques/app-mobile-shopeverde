import 'package:remixicon/remixicon.dart';
import 'infrastructure/service/enums.dart';

abstract class AppConstants {
  AppConstants._();

  static const bool isDemo = false;

  // If this is true, it will fix the words that are not included in the translation from the General setting.
  static const bool autoTrn = false;

  // If you set this to false, AI integration will not work in the app. If true, the AI worked
  static const bool activeAi = true;
  // Upgrader
  static const bool showLater = true;
  static const bool showIgnore = false;

  static const SignUpType signUpType = SignUpType.email;
  static const bool isPhoneFirebase = false;

  /// api urls
  static const String baseUrl = String.fromEnvironment('BASE_URL');
  static const String webUrl = String.fromEnvironment('WEB_URL');
  static const String adminPageUrl = String.fromEnvironment('ADMIN_URL');
  static const String googleApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static const String firebaseWebKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  static const String geminiKey = String.fromEnvironment('GEMINI_KEY');
  static const String urlPrefix = String.fromEnvironment('URL_PREFIX');
  static const String routingBaseUrl = String.fromEnvironment('ROUTING_API');
  static const String routingKey = String.fromEnvironment('ROUTING_KEY');

  /// auth phone fields
  static const bool isNumberLengthAlwaysSame = true;
  static const String countryCodeISO = 'ST';
  static const bool showFlag = true;
  static const bool showArrowIcon = true;

  static const double radius = 12;

  /// social sign-in
  static const socialSignIn = [
    Remix.google_fill,
    Remix.facebook_fill,
    Remix.apple_fill,
  ];

  static const filterLayouts = [
    LayoutType.twoH,
    // LayoutType.three,
    LayoutType.twoV,
    LayoutType.one,
    // LayoutType.newUi,
  ];

  /// location
  static const double demoLatitude = 0.1864;
  static const double demoLongitude = 6.6131;
  static const double pinLoadingMin = 0.116666667;
  static const double pinLoadingMax = 0.611111111;

  ///refresh duration
  static const Duration timeRefresh = Duration(seconds: 30);

  ///image
  static const String darkBgChat = "assets/images/darkBg.jpeg";
  static const String lightBgChat = "assets/images/lightBg.jpeg";

  static const String newOrder = 'new_order';
  static const String newUserByReferral = 'new_user_by_referral';
  static const String statusChanged = 'status_changed';
  static const String newsPublish = 'news_publish';
  static const String addCashback = 'add_cashback';
  static const String shopApproved = 'shop_approved';
  static const String walletTopUp = 'wallet_top_up';

  static const List imageTypes = [
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.svg',
    '.jfif',
    '.gif',
  ];
  static const List<String> productTypes = [
    'private',
    'business',
  ];
  static const List<String> conditions = [
    'used',
    'new',
  ];
}
