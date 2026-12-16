class AppConstants {
  static const String appName = 'TikTok Voucher Hunter';
  
  // API Endpoint template for future Bot/Backend integration
  // To connect with your backend bot, just change this URL or update in repository.
  static const String defaultApiBaseUrl = 'https://api.tiktokvoucherhunter.com/v1';
  static const String vouchersEndpoint = '/vouchers';

  // Shared Preferences Keys
  static const String savedVouchersKey = 'saved_vouchers_list';

  // Categories
  static const String categoryAll = 'Tất cả';
  static const String categoryFreeship = 'Freeship';
  static const String categoryLive = 'Voucher Live';
  static const String categoryDeepDiscount = 'Giảm sâu';
  static const String categoryShop = 'Mã Shop';

  static const List<String> categories = [
    categoryAll,
    categoryFreeship,
    categoryLive,
    categoryDeepDiscount,
    categoryShop,
  ];
}
