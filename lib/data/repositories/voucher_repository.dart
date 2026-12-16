import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/voucher_model.dart';

class VoucherRepository {
  final http.Client httpClient;

  VoucherRepository({http.Client? client}) : httpClient = client ?? http.Client();

  // 1. Mock JSON Data for immediate offline testing & demo
  List<VoucherModel> getMockVouchers() {
    return [
      VoucherModel(
        id: '1',
        code: 'TTFS50K',
        title: 'Miễn phí vận chuyển đơn từ 0Đ',
        discountText: 'Giảm 50K Phí Vận Chuyển',
        minSpend: 0,
        expiryDate: '23:59 31/12/2026',
        category: AppConstants.categoryFreeship,
        isHot: true,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
      VoucherModel(
        id: '2',
        code: 'TTLIVESALE99',
        title: 'Voucher độc quyền phiên Live hoàng hôn',
        discountText: 'Giảm 50% tối đa 100K',
        minSpend: 150000,
        expiryDate: '18:00 hôm nay',
        category: AppConstants.categoryLive,
        isHot: true,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
      VoucherModel(
        id: '3',
        code: 'TTDEEP200',
        title: 'Siêu sale điện tử & gia dụng thông minh',
        discountText: 'Giảm 200K đơn từ 500K',
        minSpend: 500000,
        expiryDate: '23:59 ngày mai',
        category: AppConstants.categoryDeepDiscount,
        isHot: true,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
      VoucherModel(
        id: '4',
        code: 'TTSHOPBRAND30',
        title: 'Mã ưu đãi độc quyền từ TikTok Mall Official',
        discountText: 'Giảm 30% đơn từ 200K',
        minSpend: 200000,
        expiryDate: '31/12/2026',
        category: AppConstants.categoryShop,
        isHot: false,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
      VoucherModel(
        id: '5',
        code: 'TTFREESHIP15',
        title: 'Freeship Xtra toàn quốc',
        discountText: 'Giảm 15K Phí Vận Chuyển',
        minSpend: 0,
        expiryDate: '01/01/2027',
        category: AppConstants.categoryFreeship,
        isHot: false,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
      VoucherModel(
        id: '6',
        code: 'TTLIVEMEDIC20',
        title: 'Voucher Sức khỏe & Sắc đẹp phiên Live',
        discountText: 'Giảm 40K đơn từ 100K',
        minSpend: 100000,
        expiryDate: '22:00 hôm nay',
        category: AppConstants.categoryLive,
        isHot: false,
        affiliateUrl: 'https://shop.tiktok.com',
      ),
    ];
  }

  // 2. REST API Fetch Method (Ready to connect with Backend/Bot)
  Future<List<VoucherModel>> fetchVouchersFromApi({String? customUrl}) async {
    final url = customUrl ?? '${AppConstants.defaultApiBaseUrl}${AppConstants.vouchersEndpoint}';
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        List<dynamic> dataList = [];
        if (decoded is List) {
          dataList = decoded;
        } else if (decoded is Map && decoded['data'] is List) {
          dataList = decoded['data'];
        }
        return dataList.map((item) => VoucherModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load vouchers from server: Status ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  // 3. Local Storage Operations using SharedPreferences for Saved Vouchers
  Future<List<VoucherModel>> getSavedVouchers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(AppConstants.savedVouchersKey);
    if (jsonString == null) return [];
    try {
      final List<dynamic> decoded = json.decode(jsonString);
      return decoded.map((item) => VoucherModel.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveVoucherLocally(VoucherModel voucher) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedVouchers();
    if (!saved.any((v) => v.id == voucher.id)) {
      saved.add(voucher);
      final encoded = json.encode(saved.map((v) => v.toJson()).toList());
      await prefs.setString(AppConstants.savedVouchersKey, encoded);
    }
  }

  Future<void> removeSavedVoucher(String voucherId) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedVouchers();
    saved.removeWhere((v) => v.id == voucherId);
    final encoded = json.encode(saved.map((v) => v.toJson()).toList());
    await prefs.setString(AppConstants.savedVouchersKey, encoded);
  }

  Future<bool> isVoucherSaved(String voucherId) async {
    final saved = await getSavedVouchers();
    return saved.any((v) => v.id == voucherId);
  }
}
